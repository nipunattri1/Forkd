import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/features/dashboard/presentation/mappers/merge_request_presenter.dart';
import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class IssueTile extends StatelessWidget {
  const IssueTile({required this.item, this.onTap, super.key});

  final IssueEntity item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final meta = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final opened = item.state == IssueState.opened;
    final taskProgress = item.taskCount > 0
        ? '${item.taskCompletedCount}/${item.taskCount}'
        : null;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  opened ? Symbols.radio_button_unchecked : Symbols.check_circle,
                  size: 16,
                  color: opened ? ForkdColors.mint : ForkdColors.orchid,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.reference,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: meta,
                  ),
                ),
                const SizedBox(width: Gap.s),
                Text(relativeTime(item.updatedAt), style: meta),
              ],
            ),
            const SizedBox(height: 4),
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
            const SizedBox(height: 6),
            Row(
              children: [
                _Pill(
                  label: item.state.label,
                  color: opened ? ForkdColors.mint : ForkdColors.orchid,
                ),
                const SizedBox(width: 6),
                _Pill(label: item.kind.label, color: scheme.outlineVariant),
                if (item.confidential) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Symbols.lock,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                    semanticLabel: 'Confidential',
                  ),
                ],
                const Spacer(),
                if (taskProgress != null) ...[
                  Icon(
                    Symbols.checklist,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                    semanticLabel: 'Tasks',
                  ),
                  const SizedBox(width: 4),
                  Text(taskProgress, style: meta),
                  const SizedBox(width: Gap.s),
                ],
                Icon(
                  Symbols.chat_bubble,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                  semanticLabel: 'Comments',
                ),
                const SizedBox(width: 4),
                Text('${item.userNotesCount}', style: meta),
              ],
            ),
            if (item.labels.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final label in item.labels) _LabelChip(label)],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall,
      ),
    );
  }
}
