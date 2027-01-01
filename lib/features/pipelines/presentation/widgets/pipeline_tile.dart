import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/features/dashboard/domain/entities/merge_request_entity.dart';
import 'package:forkd/features/pipelines/domain/entities/pipeline_entity.dart';
import 'package:forkd/features/pipelines/presentation/mappers/pipeline_presenter.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One pipeline row: overall status, commit title, project, branch and the
/// per-stage run.
class PipelineTile extends StatelessWidget {
  const PipelineTile({required this.item, this.onTap, super.key});

  final PipelineEntity item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;

    final meta = text.bodySmall!.copyWith(color: scheme.onSurfaceVariant);
    final reference = text.bodySmall!.copyWith(color: scheme.onSurfaceVariant);
    final title = text.titleMedium!.copyWith(fontWeight: FontWeight.w500);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              pipelineIcon(item.status),
              size: 20,
              color: pipelineColor(item.status, scheme),
            ),
            const SizedBox(width: Gap.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: title,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('#${item.id}', style: reference),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          item.projectPath,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: meta,
                        ),
                      ),
                    ],
                  ),
                  if (item.ref.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.ref,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: meta,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(child: _StageStrip(stages: item.stages)),
                      const SizedBox(width: Gap.s),
                      Text(
                        pipelineTimeLabel(item.duration, item.updatedAt),
                        style: meta,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stage icons joined by 2px connectors, in run order.
class _StageStrip extends StatelessWidget {
  const _StageStrip({required this.stages});

  final List<PipelineStageEntity> stages;

  @override
  Widget build(BuildContext context) {
    if (stages.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final connector = scheme.outline;

    return Row(
      children: [
        for (var i = 0; i < stages.length; i++) ...[
          if (i > 0) ...[
            const SizedBox(width: 2),
            Container(width: 8, height: 2, color: connector),
            const SizedBox(width: 2),
          ],
          Icon(
            pipelineIcon(stages[i].status),
            size: 14,
            color: pipelineColor(stages[i].status, scheme),
          ),
        ],
      ],
    );
  }
}

IconData pipelineIcon(PipelineStatus status) => switch (status) {
  PipelineStatus.success => Symbols.check_circle,
  PipelineStatus.running => Symbols.progress_activity,
  PipelineStatus.failed => Symbols.cancel,
  PipelineStatus.manual => Symbols.play_circle,
};

Color pipelineColor(PipelineStatus status, ColorScheme scheme) =>
    switch (status) {
      PipelineStatus.success => ForkdColors.mint,
      PipelineStatus.running => ForkdColors.orchid,
      PipelineStatus.failed => ForkdColors.coral,
      PipelineStatus.manual => scheme.outlineVariant,
    };
