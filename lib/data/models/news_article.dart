/// A gaming news article shown on the Home dashboard.
class NewsArticle {
  NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.source,
    required this.publishedAt,
    required this.category,
    this.imageUrl = '',
    this.url = '',
    this.readTimeMin = 3,
  });

  final String id;
  final String title;
  final String summary;
  final String source;
  final DateTime publishedAt;
  final String category;
  final String imageUrl;
  final String url;
  final int readTimeMin;

  factory NewsArticle.fromMap(Map<String, dynamic> m, {String? id}) =>
      NewsArticle(
        id: id ?? (m['id'] as String?) ?? '',
        title: (m['title'] as String?) ?? '',
        summary: (m['summary'] as String?) ?? '',
        source: (m['source'] as String?) ?? 'NEXORA News',
        publishedAt: (m['publishedAt'] is int)
            ? DateTime.fromMillisecondsSinceEpoch(m['publishedAt'] as int)
            : DateTime.now(),
        category: (m['category'] as String?) ?? 'Esports',
        imageUrl: (m['imageUrl'] as String?) ?? '',
        url: (m['url'] as String?) ?? '',
        readTimeMin: (m['readTimeMin'] as num?)?.toInt() ?? 3,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'summary': summary,
        'source': source,
        'publishedAt': publishedAt.millisecondsSinceEpoch,
        'category': category,
        'imageUrl': imageUrl,
        'url': url,
        'readTimeMin': readTimeMin,
      };
}
