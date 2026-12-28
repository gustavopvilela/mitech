/// Assuntos que interessam ao público do app; o resto não é mostrado.
enum Topic { golpes, boatos, dicas }

class NewsItem {
  final String title;
  final String source;
  final Topic topic;
  final DateTime? date;
  final String? imageUrl;
  final String? link;

  const NewsItem({
    required this.title,
    required this.source,
    required this.topic,
    this.date,
    this.imageUrl,
    this.link,
  });
}
