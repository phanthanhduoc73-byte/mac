class SearchResult {
  final List<BookLite>? result;
  final int numPages;
  final int perPage;
  final int total;

  SearchResult({
    this.result = const [],
    this.numPages = 0,
    this.perPage = 0,
    this.total = 0,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      result: json['result'] != null
          ? (json['result'] as List).map((i) => BookLite.fromJson(i)).toList()
          : [],
      numPages: json['num_pages'] ?? 0,
      perPage: json['per_page'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}

class BookLite {
  final int id;
  final String? mediaId;
  final String? englishTitle;
  final String? japaneseTitle;
  final String? thumbnail;
  final int numPages;
  final int numFavorites;
  final List<int>? tagIds;
  final bool blacklisted;

  BookLite({
    required this.id,
    this.mediaId,
    this.englishTitle,
    this.japaneseTitle,
    this.thumbnail,
    this.numPages = 0,
    this.numFavorites = 0,
    this.tagIds = const [],
    this.blacklisted = false,
  });

  factory BookLite.fromJson(Map<String, dynamic> json) {
    return BookLite(
      id: json['id'],
      mediaId: json['media_id']?.toString(),
      englishTitle: json['english_title']?.toString(),
      japaneseTitle: json['japanese_title']?.toString(),
      thumbnail: json['thumbnail']?.toString(),
      numPages: json['num_pages'] ?? 0,
      numFavorites: json['num_favorites'] ?? 0,
      tagIds: json['tag_ids'] != null ? List<int>.from(json['tag_ids']) : [],
      blacklisted: json['blacklisted'] ?? false,
    );
  }
}

class Book {
  final int id;
  final String mediaId;
  final Title? title;
  final ImagePath? cover;
  final ImagePath? thumbnail;
  final List<PageInfo>? pages;
  final List<Tag>? tags;
  final int numPages;
  final int numFavorites;
  final String? scanlator;
  final int uploadDate;

  Book({
    required this.id,
    required this.mediaId,
    this.title,
    this.cover,
    this.thumbnail,
    this.pages = const [],
    this.tags = const [],
    this.numPages = 0,
    this.numFavorites = 0,
    this.scanlator,
    this.uploadDate = 0,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      mediaId: json['media_id']?.toString() ?? '',
      title: json['title'] != null ? Title.fromJson(json['title']) : null,
      cover: json['cover'] != null ? ImagePath.fromJson(json['cover']) : null,
      thumbnail: json['thumbnail'] != null ? ImagePath.fromJson(json['thumbnail']) : null,
      pages: json['pages'] != null
          ? (json['pages'] as List).map((i) => PageInfo.fromJson(i)).toList()
          : [],
      tags: json['tags'] != null
          ? (json['tags'] as List).map((i) => Tag.fromJson(i)).toList()
          : [],
      numPages: json['num_pages'] ?? 0,
      numFavorites: json['num_favorites'] ?? 0,
      scanlator: json['scanlator']?.toString(),
      uploadDate: json['upload_date'] ?? 0,
    );
  }
}

class ImagePath {
  final String? path;
  final int width;
  final int height;

  ImagePath({
    this.path,
    this.width = 0,
    this.height = 0,
  });

  factory ImagePath.fromJson(Map<String, dynamic> json) {
    return ImagePath(
      path: json['path']?.toString(),
      width: json['width'] ?? 0,
      height: json['height'] ?? 0,
    );
  }
}

class PageInfo {
  final int number;
  final String? path;
  final int width;
  final int height;
  final String? thumbnail;
  final int thumbnailWidth;
  final int thumbnailHeight;

  PageInfo({
    required this.number,
    this.path,
    this.width = 0,
    this.height = 0,
    this.thumbnail,
    this.thumbnailWidth = 0,
    this.thumbnailHeight = 0,
  });

  factory PageInfo.fromJson(Map<String, dynamic> json) {
    return PageInfo(
      number: json['number'] ?? 0,
      path: json['path']?.toString(),
      width: json['width'] ?? 0,
      height: json['height'] ?? 0,
      thumbnail: json['thumbnail']?.toString(),
      thumbnailWidth: json['thumbnail_width'] ?? 0,
      thumbnailHeight: json['thumbnail_height'] ?? 0,
    );
  }
}

class Title {
  final String? english;
  final String? japanese;
  final String? pretty;

  Title({
    this.english,
    this.japanese,
    this.pretty,
  });

  factory Title.fromJson(Map<String, dynamic> json) {
    return Title(
      english: json['english']?.toString(),
      japanese: json['japanese']?.toString(),
      pretty: json['pretty']?.toString(),
    );
  }
}

class Tag {
  final int id;
  final String? type;
  final String? name;
  final String? url;
  final int count;

  Tag({
    required this.id,
    this.type,
    this.name,
    this.url,
    this.count = 0,
  });

  factory Tag.fromJson(Map<String, dynamic> json) {
    return Tag(
      id: json['id'],
      type: json['type']?.toString(),
      name: json['name']?.toString(),
      url: json['url']?.toString(),
      count: json['count'] ?? 0,
    );
  }
}

class RelatedResult {
  final List<Book>? result;

  RelatedResult({
    this.result = const [],
  });

  factory RelatedResult.fromJson(Map<String, dynamic> json) {
    return RelatedResult(
      result: json['result'] != null
          ? (json['result'] as List).map((i) => Book.fromJson(i)).toList()
          : [],
    );
  }
}
