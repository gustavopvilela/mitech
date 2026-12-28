import 'package:flutter/material.dart';
import 'package:mitech/controllers/feed_controller.dart';
import 'package:mitech/controllers/saved_news.dart';
import 'package:mitech/models/news_item.dart';
import 'package:mitech/theme.dart';
import 'package:mitech/widgets/app_snack_bar.dart';
import 'package:mitech/widgets/crow.dart';
import 'package:mitech/widgets/message.dart';
import 'package:mitech/widgets/open_link.dart';
import 'package:mitech/widgets/story.dart';

class Feed extends StatefulWidget {
  const Feed({super.key});

  @override
  State<Feed> createState() => _FeedState();
}

class _FeedState extends State<Feed> {
  // `null` mostra todos os assuntos
  static const Map<String, Topic?> tabs = {
    'Tudo': null,
    'Golpes': Topic.golpes,
    'Boatos': Topic.boatos,
    'Dicas': Topic.dicas,
  };

  final SavedNews saved = SavedNews.instance;

  List<NewsItem> news = [];
  String? tip;
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadNews();
    loadTip();
    // Se falhar, os botões só não mostram o que já estava salvo; a tela de
    // salvos é que avisa do erro.
    saved.load().catchError((_) {});
  }

  Future<void> loadTip() async {
    final result = await FeedController().loadTip();
    if (!mounted || result == null) return;
    setState(() => tip = result);
  }

  Future<void> loadNews() async {
    List<NewsItem>? result;

    try {
      result = await FeedController().loadNews();
    } catch (_) {
      // result continua null: o erro é mostrado abaixo
    }

    // O usuário pode ter saído da tela enquanto as notícias carregavam
    if (!mounted) return;

    setState(() {
      // Se a atualização falhar, mantém as notícias que já estavam na tela
      news = result ?? news;
      hasError = result == null;
      isLoading = false;
    });

    if (result == null && news.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        appSnackBar('Não foi possível atualizar as notícias.'),
      );
    }
  }

  void retry() {
    setState(() => isLoading = true);
    loadNews();
    if (tip == null) loadTip();
  }

  Future<void> toggleSaved(NewsItem item) async {
    final messenger = ScaffoldMessenger.of(context);
    final existing = saved.find(item);
    String message;

    try {
      if (existing == null) {
        await saved.save(item);
        message = 'Notícia salva. Ela está na aba Salvos.';
      } else {
        await saved.remove(existing);
        message = 'Notícia retirada dos salvos.';
      }
    } catch (_) {
      message = existing == null
          ? 'Não foi possível salvar a notícia.'
          : 'Não foi possível retirar a notícia.';
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(appSnackBar(message));
  }

  Widget story(NewsItem item, {required bool isLead}) {
    final isSaved = saved.find(item) != null;
    final date = item.date;

    return Story(
      title: item.title,
      details: date == null
          ? item.source
          : '${item.source}, ${describeDate(date, DateTime.now())}',
      imageUrl: item.imageUrl,
      isLead: isLead,
      onTap: () => openLink(context, item.link),
      actions: [
        StoryAction(
          label: isSaved ? 'Salva' : 'Salvar',
          icon: isSaved ? Icons.bookmark : Icons.bookmark_outline,
          onPressed: () => toggleSaved(item),
        ),
        StoryAction.share(item.link ?? item.title),
      ],
    );
  }

  Widget page(Topic? topic) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (news.isEmpty) {
      return Message(
        hasError
            ? 'Não foi possível carregar as notícias. '
                'Verifique sua conexão com a internet.'
            : 'Nenhuma notícia por enquanto.',
        onPressed: retry,
      );
    }

    final items =
        news.where((item) => topic == null || item.topic == topic).toList();
    if (items.isEmpty) {
      return const Message('Nenhuma notícia sobre este assunto por enquanto.');
    }

    final header = topic == null ? tip : null;
    return ListenableBuilder(
      listenable: saved,
      builder: (context, child) => RefreshIndicator(
        onRefresh: loadNews,
        child: ListView.builder(
          key: PageStorageKey(topic),
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: items.length + (header == null ? 0 : 1),
          itemBuilder: (context, index) {
            if (header != null && index == 0) return TipOfTheDay(header);
            final i = index - (header == null ? 0 : 1);
            return story(
              items[i],
              isLead: i == 0 && items[i].imageUrl != null,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Com a letra do aparelho aumentada, as abas não cabem lado a lado
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 12;

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 16,
          title: const Row(
            children: [
              Crow(size: 38, color: Colors.white),
              SizedBox(width: 12),
              Flexible(child: Text('M.I. Tech')),
            ],
          ),
          bottom: TabBar(
            isScrollable: largeText,
            tabAlignment: largeText ? TabAlignment.start : TabAlignment.fill,
            labelPadding: EdgeInsets.symmetric(horizontal: largeText ? 16 : 4),
            indicatorWeight: 4,
            tabs: [for (final label in tabs.keys) Tab(text: label)],
          ),
        ),
        body: TabBarView(
          // Arrastar para o lado já abre as opções da notícia
          physics: const NeverScrollableScrollPhysics(),
          children: [for (final topic in tabs.values) page(topic)],
        ),
      ),
    );
  }
}

/// `hoje`, `ontem` ou a data por extenso.
String describeDate(DateTime date, DateTime now) {
  const months = [
    'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho',
    'agosto', 'setembro', 'outubro', 'novembro', 'dezembro', //
  ];
  final days = DateTime.utc(now.year, now.month, now.day)
      .difference(DateTime.utc(date.year, date.month, date.day))
      .inDays;

  if (days == 0) return 'hoje';
  if (days == 1) return 'ontem';

  final day = date.day == 1 ? '1º' : '${date.day}';
  final year = date.year == now.year ? '' : ' de ${date.year}';
  return '$day de ${months[date.month - 1]}$year';
}

class TipOfTheDay extends StatelessWidget {
  final String text;

  const TipOfTheDay(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Material(
      color: AppColors.paleGreen,
      child: InkWell(
        onTap: () => openLink(context, 'https://cartilha.cert.br/'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dica de hoje', style: texts.titleLarge),
              const SizedBox(height: 6),
              Text(text, style: texts.bodyMedium),
              const SizedBox(height: 6),
              Text(
                'Da Cartilha de Segurança para Internet, do CERT.br',
                style: texts.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
