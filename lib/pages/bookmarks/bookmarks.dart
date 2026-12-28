import 'package:flutter/material.dart';
import 'package:mitech/controllers/saved_news.dart';
import 'package:mitech/models/bookmarked_posts_model.dart';
import 'package:mitech/theme.dart';
import 'package:mitech/widgets/app_snack_bar.dart';
import 'package:mitech/widgets/message.dart';
import 'package:mitech/widgets/open_link.dart';
import 'package:mitech/widgets/story.dart';

class Bookmarks extends StatefulWidget {
  const Bookmarks({super.key});

  @override
  State<Bookmarks> createState() => _BookmarksState();
}

class _BookmarksState extends State<Bookmarks> {
  final SavedNews _saved = SavedNews.instance;

  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var failed = false;

    try {
      await _saved.load();
    } catch (_) {
      failed = true;
    }

    if (!mounted) return;

    setState(() {
      _hasError = failed;
      _isLoading = false;
    });
  }

  Future<void> _remove(BookmarkedPostsModel item) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      await _saved.remove(item);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          appSnackBar(
            'Notícia removida.',
            onUndo: () => _restore(messenger, item),
          ),
        );
    } catch (_) {
      messenger.showSnackBar(
        appSnackBar('Não foi possível remover a notícia.'),
      );
    }
  }

  Future<void> _restore(
    ScaffoldMessengerState messenger,
    BookmarkedPostsModel item,
  ) async {
    try {
      await _saved.restore(item);
    } catch (_) {
      messenger.showSnackBar(
        appSnackBar('Não foi possível recuperar a notícia.'),
      );
    }
  }

  Widget _story(BookmarkedPostsModel item) {
    return Story(
      key: ValueKey(item.id),
      title: item.title ?? '',
      details: item.subtitle,
      imageUrl: item.imageUrl,
      onTap: () => openLink(context, item.link),
      actions: [
        StoryAction(
          label: 'Remover',
          icon: Icons.delete_outline,
          color: AppColors.red,
          onPressed: () => _remove(item),
        ),
        StoryAction.share(item.link ?? item.title ?? ''),
      ],
    );
  }

  Widget _body() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hasError) {
      return Message(
        'Não foi possível abrir as notícias salvas.',
        onPressed: _load,
      );
    }
    return ListenableBuilder(
      listenable: _saved,
      builder: (context, child) {
        final items = _saved.items;

        if (items.isEmpty) {
          return const Message(
            'Você ainda não salvou nenhuma notícia. Toque em Salvar, embaixo '
            'de uma notícia, para guardá-la aqui.',
          );
        }
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) => _story(items[index]),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notícias salvas')),
      body: _body(),
    );
  }
}
