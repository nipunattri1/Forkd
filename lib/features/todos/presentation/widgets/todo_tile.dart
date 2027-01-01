import 'dart:async';

import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/core/utils/utils.dart';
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
    final (icon, accent) = switch (item.targetType) {
      TodoTargetType.issue ||
      TodoTargetType.workItem => (Symbols.bug_report, ForkdColors.mint),
      TodoTargetType.mergeRequest => (Symbols.merge, ForkdColors.orchid),
      TodoTargetType.epic => (Symbols.workspaces, ForkdColors.orchid),
      TodoTargetType.commit => (Symbols.commit, ForkdColors.mint),
      TodoTargetType.design => (Symbols.design_services, ForkdColors.mint),
      TodoTargetType.alert => (
        Symbols.notification_important,
        ForkdColors.coral,
      ),
      TodoTargetType.vulnerability => (Symbols.security, ForkdColors.coral),
      TodoTargetType.complianceViolation => (Symbols.gavel, ForkdColors.coral),
      TodoTargetType.namespace => (Symbols.folder, ForkdColors.mint),
      TodoTargetType.project => (Symbols.folder_copy, ForkdColors.mint),
      TodoTargetType.key => (Symbols.key, ForkdColors.mint),
      TodoTargetType.wikiPage => (Symbols.description, ForkdColors.mint),
      TodoTargetType.user => (Symbols.person, ForkdColors.mint),
      TodoTargetType.workflow => (Symbols.smart_toy, ForkdColors.orchid),
      TodoTargetType.other => (Symbols.adjust, ForkdColors.mint),
    };

    final url = item.targetUrl == null ? null : Uri.tryParse(item.targetUrl!);
    return InkWell(
      onTap: url == null ? null : () => unawaited(launchUri(url)),
      child: Padding(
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
                icon,
                size: 20,
                color: scheme.onSurface,
                semanticLabel: item.targetType.label,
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
      ),
    );
  }
}
