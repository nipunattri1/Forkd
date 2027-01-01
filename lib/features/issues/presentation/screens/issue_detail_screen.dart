import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/core/widgets/forkd_scaffold.dart';
import 'package:forkd/features/dashboard/presentation/mappers/merge_request_presenter.dart';
import 'package:forkd/features/dashboard/presentation/mappers/todo_presenter.dart';
import 'package:forkd/features/dashboard/presentation/widgets/dashboard_states.dart';
import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:forkd/features/issues/presentation/bloc/issue_detail_bloc.dart';
import 'package:forkd/features/issues/presentation/mappers/issue_presenter.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class IssueDetailScreen extends StatelessWidget {
  const IssueDetailScreen({
    required this.projectId,
    required this.iid,
    super.key,
  });

  final int projectId;
  final int iid;

  Future<void> _reload(BuildContext context) async {
    context.read<IssueDetailBloc>().add(
      IssueDetailEvent.refreshed(projectId: projectId, iid: iid),
    );
    await context.read<IssueDetailBloc>().stream.firstWhere(
      (s) => s.map(
        loading: (_) => false,
        error: (_) => true,
        data: (d) => !d.isRefreshing,
      ),
    );
  }

  Future<void> _copyLink(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Issue link copied')));
  }

  Future<void> _openInBrowser(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    final opened =
        uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text("Couldn't open the issue in GitLab")),
      );
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      return switch (error.response?.statusCode) {
        401 => 'Your GitLab session expired. Sign in again to view this issue.',
        403 =>
          'Your GitLab account cannot read this issue. Check your token scopes '
              'and project membership.',
        404 =>
          'This issue may have been deleted, moved, or is not visible to your '
              'account.',
        _ => 'Check your connection and try again.',
      };
    }
    return 'Check your connection and try again.';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IssueDetailBloc, IssueDetailState>(
      builder: (context, state) {
        final issue = state.maybeMap(
          data: (d) => d.issue,
          orElse: () => null,
        );
        final webUrl = issue?.webUrl;
        return ForkdScaffold(
          appabar: AppBar(
            title: Text(
              issue?.reference ?? 'Issue',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              if (webUrl != null && webUrl.isNotEmpty) ...[
                IconButton(
                  tooltip: 'Copy link',
                  onPressed: () => _copyLink(context, webUrl),
                  icon: const Icon(Symbols.link),
                ),
                IconButton(
                  tooltip: 'Open in GitLab',
                  onPressed: () => _openInBrowser(context, webUrl),
                  icon: const Icon(Symbols.open_in_new),
                ),
              ],
            ],
          ),
          body: state.map(
            loading: (_) => const _IssueDetailSkeleton(),
            error: (e) => DashboardPlaceholder(
              child: DashboardErrorView(
                title: "Couldn't load this issue",
                message: _errorMessage(e.err),
                color: Theme.of(context).colorScheme.error,
                onRetry: () => context.read<IssueDetailBloc>().add(
                  IssueDetailEvent.started(projectId: projectId, iid: iid),
                ),
              ),
            ),
            data: (d) => RefreshIndicator(
              onRefresh: () => _reload(context),
              child: _IssueBody(issue: d.issue),
            ),
          ),
        );
      },
    );
  }
}

class _IssueBody extends StatelessWidget {
  const _IssueBody({required this.issue});

  final IssueEntity issue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 840;
        final horizontal = wide ? 32.0 : Gap.l;
        final main = _MainColumn(issue: issue);
        final meta = _MetaRail(issue: issue);

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(horizontal, Gap.s, horizontal, 40),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: main),
                          const SizedBox(width: Gap.l),
                          SizedBox(width: 320, child: meta),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [main, const SizedBox(height: Gap.l), meta],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MainColumn extends StatelessWidget {
  const _MainColumn({required this.issue});

  final IssueEntity issue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final opened = issue.state == IssueState.opened;
    final description = issue.description.trim();
    final taskProgress = issueTaskProgress(
      issue.taskCompletedCount,
      issue.taskCount,
    );
    final meta = theme.textTheme.bodySmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _StatusBadge(
              label: issue.state.label,
              icon: opened
                  ? Symbols.radio_button_unchecked
                  : Symbols.check_circle,
              color: opened ? ForkdColors.mint : ForkdColors.orchid,
            ),
            _NeutralBadge(label: issue.kind.label),
            if (issue.confidential)
              _StatusBadge(
                label: 'Confidential',
                icon: Symbols.lock,
                color: scheme.tertiary,
              ),
          ],
        ),
        const SizedBox(height: Gap.s),
        SelectableText(
          issue.title,
          style: theme.textTheme.titleLarge!.copyWith(
            fontSize: 24,
            height: 1.25,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Symbols.schedule, size: 15, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Updated ${relativeTime(issue.updatedAt)}',
                style: meta,
              ),
            ),
          ],
        ),
        if (issue.labels.isNotEmpty) ...[
          const SizedBox(height: Gap.s),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final label in issue.labels) _LabelTag(label)],
          ),
        ],
        const SizedBox(height: Gap.l),
        const Divider(),
        const SizedBox(height: Gap.l),
        const _SectionHeading(icon: Symbols.notes, label: 'Description'),
        const SizedBox(height: Gap.s),
        SelectableText(
          description.isEmpty ? 'No description provided.' : description,
          style: theme.textTheme.bodyLarge!.copyWith(
            height: 1.55,
            color: description.isEmpty ? scheme.onSurfaceVariant : null,
          ),
        ),
        if (taskProgress != null) ...[
          const SizedBox(height: Gap.l),
          _TaskProgress(
            label: taskProgress,
            completed: issue.taskCompletedCount,
            total: issue.taskCount,
          ),
        ],
      ],
    );
  }
}

class _MetaRail extends StatelessWidget {
  const _MetaRail({required this.issue});

  final IssueEntity issue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final assignees = issue.assignees
        .where((user) => user.displayName.isNotEmpty)
        .toList();
    final milestone = issue.milestone;
    final milestoneText = milestone == null
        ? '—'
        : [
            milestone.title ?? 'Milestone',
            if (milestone.dueDate != null)
              'due ${issueDateLabel(milestone.dueDate)}',
          ].join(' · ');
    final url = issue.webUrl;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(Gap.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _RailHeading(icon: Symbols.group, label: 'People'),
          const SizedBox(height: Gap.s),
          if (issue.author case final author?)
            _PersonRow(label: 'Author', user: author),
          if (issue.author != null && assignees.isNotEmpty)
            const SizedBox(height: 10),
          if (assignees.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Assignees',
              style: theme.textTheme.labelSmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final user in assignees) _PersonChip(user: user),
              ],
            ),
          ] else ...[
            const SizedBox(height: 2),
            Text(
              'Assignees',
              style: theme.textTheme.labelSmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Unassigned',
              style: theme.textTheme.bodySmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: Gap.l),
          const Divider(),
          const SizedBox(height: Gap.l),
          const _RailHeading(icon: Symbols.flag, label: 'Planning'),
          const SizedBox(height: Gap.s),
          _MetaRow(
            icon: Symbols.flag,
            label: 'Milestone',
            value: milestoneText,
          ),
          _MetaRow(
            icon: Symbols.event,
            label: 'Start date',
            value: issueDateLabel(issue.startDate),
          ),
          _MetaRow(
            icon: Symbols.event_upcoming,
            label: 'Due date',
            value: issueDateLabel(issue.dueDate),
          ),
          const SizedBox(height: Gap.l),
          const Divider(),
          const SizedBox(height: Gap.l),
          const _RailHeading(icon: Symbols.history, label: 'Activity'),
          const SizedBox(height: Gap.s),
          _MetaRow(
            icon: Symbols.today,
            label: 'Created',
            value: issueDateLabel(issue.createdAt),
          ),
          _MetaRow(
            icon: Symbols.update,
            label: 'Updated',
            value: issueDateLabel(issue.updatedAt),
          ),
          const SizedBox(height: Gap.s),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _CountPill(
                icon: Symbols.thumb_up,
                value: '${issue.upvotes}',
                semanticLabel: 'Upvotes',
              ),
              _CountPill(
                icon: Symbols.thumb_down,
                value: '${issue.downvotes}',
                semanticLabel: 'Downvotes',
              ),
              _CountPill(
                icon: Symbols.chat_bubble,
                value: '${issue.userNotesCount}',
                semanticLabel: 'Comments',
              ),
            ],
          ),
          if (url != null && url.isNotEmpty) ...[
            const SizedBox(height: Gap.l),
            const Divider(),
            const SizedBox(height: Gap.s),
            SelectableText(
              url,
              style: theme.textTheme.bodySmall!.copyWith(
                color: scheme.primary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(label, style: theme.textTheme.titleMedium),
      ],
    );
  }
}

class _RailHeading extends StatelessWidget {
  const _RailHeading({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(label, style: theme.textTheme.titleSmall),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.label, required this.user});

  final String label;
  final IssueUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        _Avatar(name: user.displayName),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                user.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PersonChip extends StatelessWidget {
  const _PersonChip({required this.user});

  final IssueUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Avatar(name: user.displayName, size: 22),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              user.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, this.size = 30});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Text(
        initialsFor(name),
        style: TextStyle(
          color: scheme.onPrimaryContainer,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.icon,
    required this.value,
    required this.semanticLabel,
  });

  final IconData icon;
  final String value;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label: semanticLabel,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: scheme.onSurfaceVariant),
            const SizedBox(width: 5),
            Text(value, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurface),
          const SizedBox(width: 5),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _NeutralBadge extends StatelessWidget {
  const _NeutralBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: theme.textTheme.labelMedium),
    );
  }
}

class _LabelTag extends StatelessWidget {
  const _LabelTag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Symbols.sell,
            size: 12,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 5),
          Text(label, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _TaskProgress extends StatelessWidget {
  const _TaskProgress({
    required this.label,
    required this.completed,
    required this.total,
  });

  final String label;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final value = total <= 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Symbols.checklist, size: 17, color: scheme.onSurfaceVariant),
            const SizedBox(width: 7),
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            Text(
              '${(value * 100).round()}%',
              style: theme.textTheme.labelMedium!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 6,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}

class _IssueDetailSkeleton extends StatefulWidget {
  const _IssueDetailSkeleton();

  @override
  State<_IssueDetailSkeleton> createState() => _IssueDetailSkeletonState();
}

class _IssueDetailSkeletonState extends State<_IssueDetailSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
    upperBound: 0.85,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.65;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final opacity = MediaQuery.disableAnimationsOf(context)
            ? 0.65
            : _controller.value;
        return Opacity(
          opacity: opacity,
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.l),
            children: [
              const Wrap(
                spacing: 8,
                children: [
                  _SkeletonBox(width: 70, height: 24),
                  _SkeletonBox(width: 58, height: 24),
                ],
              ),
              const SizedBox(height: Gap.s),
              const _SkeletonBox(height: 26),
              const SizedBox(height: 8),
              const _SkeletonBox(width: 230, height: 26),
              const SizedBox(height: 14),
              const _SkeletonBox(width: 140, height: 12),
              const SizedBox(height: Gap.l),
              Divider(color: scheme.outlineVariant),
              const SizedBox(height: Gap.l),
              const _SkeletonBox(width: 110, height: 18),
              const SizedBox(height: Gap.s),
              const _SkeletonBox(height: 13),
              const SizedBox(height: 8),
              const _SkeletonBox(height: 13),
              const SizedBox(height: 8),
              const _SkeletonBox(width: 240, height: 13),
              const SizedBox(height: Gap.l),
              const _SkeletonBox(height: 180, radius: 12),
            ],
          ),
        );
      },
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.height,
    this.width = double.infinity,
    this.radius = 6,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
