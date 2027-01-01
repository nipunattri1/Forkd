import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/features/dashboard/presentation/widgets/dashboard_states.dart';
import 'package:forkd/features/issues/presentation/bloc/issues_bloc.dart';
import 'package:forkd/features/issues/presentation/widgets/issue_tile.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class IssuesFeed extends StatelessWidget {
  const IssuesFeed({super.key});

  /// Refreshes the issue list and waits for the reload to settle.
  Future<void> _reload(BuildContext context) async {
    context.read<IssuesBloc>().add(const IssuesEvent.refreshed());
    await context.read<IssuesBloc>().stream.firstWhere(
      (s) => s.map(
        loading: (_) => false,
        error: (_) => true,
        data: (d) => !d.isRefreshing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IssuesBloc, IssuesState>(
      builder: (context, state) => state.map(
        loading: (_) =>
            const DashboardPlaceholder(child: CircularProgressIndicator()),
        error: (e) => RefreshIndicator(
          onRefresh: () => _reload(context),
          child: DashboardPlaceholder(
            child: DashboardErrorView(
              title: 'Failed to load issues',
              message: e.err.toString(),
              color: Theme.of(context).colorScheme.error,
              onRetry: () =>
                  context.read<IssuesBloc>().add(const IssuesEvent.started()),
            ),
          ),
        ),
        data: (d) {
          final items = state.visibleItems;
          return RefreshIndicator(
            onRefresh: () => _reload(context),
            child: items.isEmpty
                ? const DashboardPlaceholder(child: Text('No issues'))
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: items.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, i) => IssueTile(
                      item: items[i],
                      onTap: items[i].projectId == null
                          ? null
                          : () => context.push(
                              '/issues/${items[i].projectId}/${items[i].iid}',
                            ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}
