import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mitech/controllers/news_filter.dart';
import 'package:mitech/models/news_item.dart';
import 'package:xml/xml.dart';

class FeedController {
  /// Sites consultados. Cada um publica também assuntos que não interessam ao
  /// público do app; quem separa é o [NewsFilter].
  static final Map<String, Uri> feeds = {
    'Fato ou Fake, do g1':
        Uri.parse('https://pox.globo.com/rss/g1/fato-ou-fake/'),
    'Boatos.org': Uri.parse('https://www.boatos.org/tecnologia/feed'),
    'Tecnoblog': Uri.parse('https://tecnoblog.net/responde/feed/'),
    'TechTudo': Uri.parse('https://pox.globo.com/rss/techtudo/'),
    'g1': Uri.parse('https://pox.globo.com/rss/g1/tecnologia/'),
    'Canaltech': Uri.parse('https://canaltech.com.br/rss/seguranca/'),
    'Olhar Digital': Uri.parse('https://olhardigital.com.br/seguranca/feed/'),
  };

  static final Uri tipUri =
      Uri.parse('https://cartilha.cert.br/rss/cartilha-rss.xml');

  static const Duration _timeout = Duration(seconds: 20);
  static const Duration _maxAge = Duration(days: 180);

  /// Notícias de todos os sites, das mais novas para as mais antigas. Um site
  /// fora do ar não impede os outros de aparecer; só lança exceção se nenhum
  /// deles responder.
  Future<List<NewsItem>> loadNews() async {
    final client = http.Client();

    try {
      final results = await Future.wait(
        feeds.entries.map((feed) => _loadFeed(client, feed.key, feed.value)),
      );
      final loaded = results.nonNulls;

      if (loaded.isEmpty) {
        throw Exception('Nenhum site respondeu');
      }

      final oldest = DateTime.now().subtract(_maxAge);
      final links = <String?>{};
      final undated = DateTime(0);

      return loaded
          .expand((items) => items)
          .where((item) => item.date?.isAfter(oldest) ?? true)
          .where((item) => item.link == null || links.add(item.link))
          .toList()
        ..sort((a, b) => (b.date ?? undated).compareTo(a.date ?? undated));
    } finally {
      client.close();
    }
  }

  Future<List<NewsItem>?> _loadFeed(
    http.Client client,
    String source,
    Uri uri,
  ) async {
    try {
      final response = await client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        return null;
      }
      return parseRss(_decode(response), source);
    } catch (_) {
      return null;
    }
  }

  /// Dica do dia da Cartilha de Segurança do CERT.br, ou `null` se não der para
  /// buscar. O arquivo tem anos de dicas e passa de 3 MB, então a leitura para
  /// na primeira, que é a de hoje.
  Future<String?> loadTip() async {
    final client = http.Client();

    try {
      final response =
          await client.send(http.Request('GET', tipUri)).timeout(_timeout);
      if (response.statusCode != 200) return null;

      var source = '';
      await for (final part in response.stream
          .transform(const Utf8Decoder(allowMalformed: true))
          .timeout(_timeout)) {
        source += part;
        if (source.contains('</item>')) break;
      }
      return parseTip(source);
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  static String? parseTip(String source) {
    final html = RegExp(r'<item>.*?<!\[CDATA\[.*?<p>(.*?)</p>', dotAll: true)
        .firstMatch(source)
        ?.group(1);
    if (html == null) return null;

    final text = html
        .replaceAll(RegExp('<[^>]+>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return text.isEmpty ? null : text;
  }

  /// Nem todo site informa a codificação no cabeçalho HTTP; nesse caso vale a
  /// que está declarada no próprio XML.
  String _decode(http.Response response) {
    final contentType = response.headers['content-type'] ?? '';
    if (contentType.toLowerCase().contains('charset=')) {
      return response.body;
    }

    final bytes = response.bodyBytes;
    final prolog = latin1.decode(bytes.take(200).toList());
    final declared = RegExp('encoding=["\']([^"\']+)["\']').firstMatch(prolog);
    final encoding = Encoding.getByName(declared?.group(1)) ?? utf8;

    return encoding.decode(bytes);
  }

  /// Lê o RSS e devolve só as notícias que combinam com o app.
  static List<NewsItem> parseRss(String source, String sourceName) {
    final news = <NewsItem>[];

    for (final item in XmlDocument.parse(source).findAllElements('item')) {
      final title = _text(item, 'title');
      final topic = title == null ? null : NewsFilter.topicOf(title);
      if (title == null || topic == null) continue;

      news.add(NewsItem(
        title: title,
        source: sourceName,
        topic: topic,
        date: parseDate(_text(item, 'pubDate')),
        imageUrl: _imageUrl(item),
        link: _text(item, 'link'),
      ));
    }
    return news;
  }

  static String? _text(XmlElement parent, String name) {
    final text = parent.getElement(name)?.innerText.trim();
    return text == null || text.isEmpty ? null : text;
  }

  /// Datas de RSS, como `Mon, 28 Dec 2026 15:20:00 -0300`.
  static DateTime? parseDate(String? text) {
    const months = 'JanFebMarAprMayJunJulAugSepOctNovDec';
    final match = RegExp(
      r'(\d{1,2}) ([A-Z][a-z]{2}) (\d{4}) (\d{2}):(\d{2})(?::\d{2})? ?([+-]\d{4})?',
    ).firstMatch(text ?? '');
    if (match == null) return null;

    final month = months.indexOf(match[2]!) ~/ 3 + 1;
    final offset = int.parse(match[6] ?? '0');
    final offsetMinutes = offset ~/ 100 * 60 + offset.remainder(100);

    return DateTime.utc(
      int.parse(match[3]!),
      month,
      int.parse(match[1]!),
      int.parse(match[4]!),
      int.parse(match[5]!) - offsetMinutes,
    ).toLocal();
  }

  /// Alguns sites mandam a imagem em `enclosure`; outros, só dentro do HTML da
  /// descrição ou do texto completo.
  static String? _imageUrl(XmlElement item) {
    final enclosure = item.getElement('enclosure');
    final url = enclosure?.getAttribute('url');
    final type = enclosure?.getAttribute('type') ?? 'image/';

    if (url != null && url.isNotEmpty && type.startsWith('image/')) {
      return url;
    }

    for (final tag in ['description', 'content:encoded']) {
      final img = RegExp(
        '<img[^>]+src=["\'](https?://[^"\']+)["\']',
        caseSensitive: false,
      ).firstMatch(_text(item, tag) ?? '');
      if (img != null) return img[1]!.replaceAll('&amp;', '&');
    }
    return null;
  }
}
