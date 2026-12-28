import 'package:flutter/foundation.dart';
import 'package:mitech/controllers/bookmarked_posts_controller.dart';
import 'package:mitech/models/bookmarked_posts_model.dart';
import 'package:mitech/models/news_item.dart';

/// Notícias salvas no aparelho. A tela de notícias e a de salvos usam a mesma
/// lista, então salvar em uma aparece na outra.
class SavedNews extends ChangeNotifier {
  SavedNews._();

  static final SavedNews instance = SavedNews._();

  final BookmarkedPostsController _controller = BookmarkedPostsController();

  List<BookmarkedPostsModel> items = [];

  Future<void> load() async {
    items = await _controller.getAllList();
    notifyListeners();
  }

  /// A notícia já salva, ou `null`.
  BookmarkedPostsModel? find(NewsItem news) {
    for (final item in items) {
      final same =
          news.link == null ? item.title == news.title : item.link == news.link;
      if (same) return item;
    }
    return null;
  }

  Future<void> save(NewsItem news) async {
    if (find(news) != null) return;
    await restore(
      BookmarkedPostsModel(
        null,
        news.title,
        news.source,
        news.imageUrl,
        news.link,
      ),
    );
  }

  /// Grava de volta uma notícia removida, no mesmo lugar da lista.
  Future<void> restore(BookmarkedPostsModel item) async {
    await _controller.insert(item);
    await load();
  }

  Future<void> remove(BookmarkedPostsModel item) async {
    await _controller.delete(item.id!);
    await load();
  }
}
