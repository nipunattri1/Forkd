import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/features/dashboard/presentation/mappers/todo_presenter.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';
import 'package:forkd/features/todos/presentation/widgets/liquid_swipe.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A To-Do row: type icon, title, reference, time and a mark-done button.
/// Swiping left also marks it done.
class TodoTile extends StatelessWidget {
  const TodoTile({required this.item, this.onMarkDone, super.key});

  final TodoEntity item;
  final VoidCallback? onMarkDone;

  @override
  Widget build(BuildContext context) {
    final onDone = onMarkDone;
    if (onDone == null) return _content(context, null);

    return LiquidSwipe(
      // Stops animation state carrying over to another item.
      key: ValueKey(item),
      color: ForkdColors.mint,
      icon: Symbols.check,
      onComplete: onDone,
      builder: _content,
    );
  }

  Widget _content(BuildContext context, VoidCallback? complete) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final meta = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final isMergeRequest = item.targetType == TodoTargetType.mergeRequest;
    final accent = isMergeRequest ? ForkdColors.orchid : ForkdColors.mint;

    return Padding(
      // Less on the right, since the button brings its own padding.
      padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.s, Gap.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isMergeRequest ? Symbols.merge : Symbols.adjust,
              size: 20,
              color: scheme.onSurface,
              semanticLabel: isMergeRequest ? 'Merge request' : 'To-do item',
            ),
          ),
          const SizedBox(width: Gap.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge!.copyWith(
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.reference} · ${todoTimeLabel(item.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: meta,
                ),
              ],
            ),
          ),
          if (complete != null)
            IconButton(
              tooltip: 'Mark as done',
              onPressed: complete,
              icon: Icon(
                Symbols.check,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
