import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/features/dashboard/presentation/bloc/merge_requests_bloc.dart';
import 'package:forkd/features/dashboard/presentation/widgets/dashboard_states.dart';
import 'package:forkd/features/merge_requests/presentation/widgets/merge_request_tile.dart';
import 'package:material_ui/material_ui.dart';

class MergeRequestFeed extends StatelessWidget {
  const MergeRequestFeed({super.key});

  /// Refreshes the merge request list and waits for the reload to settle.
  Future<void> _reload(BuildContext context) async {
    context.read<MergeRequestsBloc>().add(const MergeRequestsEvent.refreshed());
    await context.read<MergeRequestsBloc>().stream.firstWhere(
      (s) => s.map(
        loading: (_) => false,
        error: (_) => true,
        data: (d) => !d.isRefreshing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MergeRequestsBloc, MergeRequestsState>(
      builder: (context, state) => state.map(
        loading: (_) =>
            const DashboardPlaceholder(child: CircularProgressIndicator()),
        error: (e) => RefreshIndicator(
          onRefresh: () => _reload(context),
          child: DashboardPlaceholder(
            child: DashboardErrorView(
              title: 'Failed to load merge requests',
              message: e.err.toString(),
              color: Theme.of(context).colorScheme.error,
              onRetry: () => context.read<MergeRequestsBloc>().add(
                const MergeRequestsEvent.started(),
              ),
            ),
          ),
        ),
        data: (d) {
          final items = state.visibleItems;
          return RefreshIndicator(
            onRefresh: () => _reload(context),
            child: items.isEmpty
                ? const DashboardPlaceholder(child: Text('No merge requests'))
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: items.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, i) =>
                        MergeRequestTile(item: items[i]),
                  ),
          );
        },
      ),
    );
  }
}
