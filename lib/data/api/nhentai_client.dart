import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

class NHentaiClient {
  static const String baseUrl = 'https://nhentai.net/api/v2/';
  static const String userAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
  static const String referer = 'https://nhentai.net/';

  static final List<int> _imgServers = [1, 2, 3];
  static final List<int> _thumbServers = [1, 2, 3, 4];

  static int _pickServer(List<int> servers, String mediaId) {
    if (mediaId.isEmpty) return servers[0];
    int hash = 0;
    for (int i = 0; i < mediaId.length; i++) {
      hash += mediaId.codeUnitAt(i);
    }
    return servers[hash % servers.length];
  }

  static String? fullImageUrl(String? path, String mediaId) {
    if (path == null) return null;
    final srv = _pickServer(_imgServers, mediaId);
    return 'https://i$srv.nhentai.net/$path';
  }

  static String? fullThumbUrl(String? path, String mediaId) {
    if (path == null) return null;
    final srv = _pickServer(_thumbServers, mediaId);
    return 'https://t$srv.nhentai.net/$path';
  }

  static String galleryThumbUrl(String mediaId) {
    final srv = _pickServer(_thumbServers, mediaId);
    return 'https://t$srv.nhentai.net/galleries/$mediaId/thumb.webp';
  }

  static Map<String, String> get _headers => {
        'User-Agent': userAgent,
        'Referer': referer,
        'Accept': 'application/json',
      };

  static Future<SearchResult> getHomepage({int page = 1, int perPage = 25}) async {
    final uri = Uri.parse('${baseUrl}galleries?page=$page&per_page=$perPage');
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      return SearchResult.fromJson(json.decode(response.body));
    }
    throw Exception('Failed to load homepage');
  }

  static Future<List<BookLite>> getPopular() async {
    final uri = Uri.parse('${baseUrl}galleries/popular');
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      final List list = json.decode(response.body);
      return list.map((i) => BookLite.fromJson(i)).toList();
    }
    throw Exception('Failed to load popular');
  }

  static Future<Book> getRandom() async {
    final uri = Uri.parse('${baseUrl}galleries/random');
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      return Book.fromJson(json.decode(response.body));
    }
    throw Exception('Failed to load random');
  }

  static Future<Book> getBook(int id) async {
    final uri = Uri.parse('${baseUrl}galleries/$id');
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      return Book.fromJson(json.decode(response.body));
    }
    throw Exception('Failed to load book details');
  }

  static Future<RelatedResult> getRelated(int id) async {
    final uri = Uri.parse('${baseUrl}galleries/$id/related');
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      return RelatedResult.fromJson(json.decode(response.body));
    }
    throw Exception('Failed to load related books');
  }

  static Future<SearchResult> search(String query, {int page = 1, String sort = 'recent'}) async {
    final uri = Uri.parse('${baseUrl}search?query=$query&page=$page&sort=$sort');
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      return SearchResult.fromJson(json.decode(response.body));
    }
    throw Exception('Failed to search');
  }
}
