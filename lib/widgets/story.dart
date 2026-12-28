import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:mitech/theme.dart';
import 'package:mitech/widgets/thumbnail.dart';
import 'package:share_plus/share_plus.dart';

class StoryAction {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const StoryAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = AppColors.darkGreen,
  });

  StoryAction.share(String text)
      : this(
          label: 'Compartilhar',
          icon: Icons.share,
          onPressed: () => SharePlus.instance.share(ShareParams(text: text)),
        );
}

/// Uma notícia da lista. As ações aparecem como botões embaixo do título e
/// também ao arrastar a notícia para a direita.
class Story extends StatelessWidget {
  final String title;
  final String? details;
  final String? imageUrl;
  final VoidCallback onTap;
  final List<StoryAction> actions;

  /// Notícia de abertura, com a foto grande em cima.
  final bool isLead;

  const Story({
    super.key,
    required this.title,
    required this.onTap,
    this.details,
    this.imageUrl,
    this.actions = const [],
    this.isLead = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isLead)
              Thumbnail(imageUrl, width: double.infinity, height: 210),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, actions.isEmpty ? 16 : 4),
              child: isLead ? _text(context) : _textAndImage(context),
            ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final action in actions)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: action.color,
                        ),
                        onPressed: action.onPressed,
                        icon: Icon(action.icon, size: 24),
                        label: Text(action.label),
                      ),
                  ],
                ),
              ),
            const Divider(),
          ],
        ),
      ),
    );

    if (actions.isEmpty) return content;

    return Slidable(
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.7,
        children: [
          for (final action in actions)
            SlidableAction(
              backgroundColor: action == actions.first
                  ? action.color
                  : AppColors.paleGreen,
              foregroundColor:
                  action == actions.first ? Colors.white : AppColors.darkGreen,
              icon: action.icon,
              label: action.label,
              padding: EdgeInsets.zero,
              onPressed: (_) => action.onPressed(),
            ),
        ],
      ),
      child: content,
    );
  }

  Widget _text(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: isLead ? texts.headlineMedium : texts.titleLarge),
        if (details?.isNotEmpty ?? false) ...[
          const SizedBox(height: 6),
          Text(details!, style: texts.bodySmall),
        ],
      ],
    );
  }

  Widget _textAndImage(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _text(context)),
        const SizedBox(width: 14),
        Thumbnail(imageUrl, width: 96, height: 96),
      ],
    );
  }
}
