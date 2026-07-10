import 'package:flutter/foundation.dart';
import '../data/api/models.dart';
import '../data/api/nhentai_client.dart';

class MangaProvider extends ChangeNotifier {
  List<BookLite> homeState = [];
  List<BookLite> popularState = [];
  List<BookLite> searchState = [];
  
  bool isSearching = false;
  bool isLoadingMoreHome = false;
  bool isLoadingMoreSearch = false;
  bool isRefreshing = false;
  String? errorState;

  int homePage = 1;
  int searchPage = 1;
  String currentSearchQuery = '';

  MangaProvider() {
    loadHome();
  }

  Future<void> refresh() async {
    isRefreshing = true;
    notifyListeners();
    homePage = 1;
    errorState = null;
    try {
      popularState = await NHentaiClient.getPopular();
      final result = await NHentaiClient.getHomepage(page: homePage);
      homeState = result.result ?? [];
      homePage++;
    } catch (e) {
      errorState = e.toString();
    } finally {
      isRefreshing = false;
      isLoadingMoreHome = false;
      notifyListeners();
    }
  }

  Future<void> loadHome() async {
    if (isLoadingMoreHome) return;
    isLoadingMoreHome = true;
    notifyListeners();
    errorState = null;
    try {
      if (homePage == 1) {
        popularState = await NHentaiClient.getPopular();
      }
      final result = await NHentaiClient.getHomepage(page: homePage);
      if (homePage == 1) {
        homeState = result.result ?? [];
      } else {
        homeState.addAll(result.result ?? []);
      }
      homePage++;
    } catch (e) {
      errorState = e.toString();
    } finally {
      isLoadingMoreHome = false;
      notifyListeners();
    }
  }

  void loadMoreHome() {
    if (isLoadingMoreHome) return;
    loadHome();
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    if (RegExp(r'^\d+$').hasMatch(trimmed)) {
      isSearching = true;
      notifyListeners();
      try {
        final book = await NHentaiClient.getBook(int.parse(trimmed));
        final bookLite = BookLite(
          id: book.id,
          mediaId: book.mediaId,
          englishTitle: book.title?.english,
          japaneseTitle: book.title?.japanese,
          thumbnail: book.thumbnail?.path,
          numPages: book.numPages,
          numFavorites: book.numFavorites,
          tagIds: book.tags?.map((e) => e.id).toList(),
          blacklisted: false,
        );
        searchState = [bookLite];
      } catch (e) {
        searchState = [];
      } finally {
        isSearching = false;
        notifyListeners();
      }
      return;
    }

    currentSearchQuery = trimmed;
    searchPage = 1;
    isSearching = true;
    notifyListeners();
    
    try {
      final result = await NHentaiClient.search(trimmed, page: searchPage);
      searchState = result.result ?? [];
      searchPage++;
    } catch (e) {
      searchState = [];
    } finally {
      isSearching = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreSearch() async {
    if (currentSearchQuery.isEmpty || isLoadingMoreSearch || RegExp(r'^\d+$').hasMatch(currentSearchQuery)) {
      return;
    }
    isLoadingMoreSearch = true;
    notifyListeners();
    try {
      final result = await NHentaiClient.search(currentSearchQuery, page: searchPage);
      searchState.addAll(result.result ?? []);
      searchPage++;
    } catch (e) {
      // ignore
    } finally {
      isLoadingMoreSearch = false;
      notifyListeners();
    }
  }
}
