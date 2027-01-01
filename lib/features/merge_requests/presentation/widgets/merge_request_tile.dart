import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/features/dashboard/domain/entities/merge_request_entity.dart';
import 'package:forkd/features/dashboard/presentation/mappers/todo_presenter.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class MergeRequestTile extends StatelessWidget {
  const MergeRequestTile({required this.item, this.onTap, super.key});

  final MergeRequestEntity item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final meta = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );

    final (
      pipelineIcon,
      pipelineLabel,
      pipelineColor,
    ) = switch (item.pipeline) {
      PipelineStatus.success => (
        Symbols.check_circle,
        'Passed',
        ForkdColors.mint,
      ),
      PipelineStatus.running => (
        Symbols.progress_activity,
        'Running',
        ForkdColors.orchid,
      ),
      PipelineStatus.failed => (Symbols.cancel, 'Failed', ForkdColors.coral),
      PipelineStatus.manual => (
        Symbols.play_circle,
        'Manual',
        scheme.outlineVariant,
      ),
    };

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${item.projectPath} !${item.iid}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: meta,
                  ),
                ),
                const SizedBox(width: Gap.s),
                Text(todoTimeLabel(item.updatedAt), style: meta),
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
            const SizedBox(height: 4),
            Text(
              '${item.sourceBranch} → ${item.targetBranch}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: meta,
            ),
            if (item.labels.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final l in item.labels) _Label(l)],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                // The tint carries the color, so the icon stays readable.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: pipelineColor.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(pipelineIcon, size: 14, color: scheme.onSurface),
                      const SizedBox(width: 4),
                      Text(pipelineLabel, style: theme.textTheme.labelSmall),
                    ],
                  ),
                ),
                const Spacer(),
                Icon(
                  Symbols.chat_bubble,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                  semanticLabel: 'Comments',
                ),
                const SizedBox(width: 4),
                Text('${item.comments}', style: meta),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.label);

  final MrLabelEntity label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (label.tone) {
      LabelTone.danger => ForkdColors.coral,
      LabelTone.info => ForkdColors.orchid,
      LabelTone.warning => const Color(0xFFF2C66D),
      LabelTone.success => ForkdColors.mint,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 4, backgroundColor: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label.value == null
                  ? label.name
                  : '${label.name}::${label.value}',
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }
}
