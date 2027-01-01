import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/features/dashboard/presentation/widgets/dashboard_states.dart';
import 'package:forkd/features/pipelines/presentation/bloc/pipelines_bloc.dart';
import 'package:forkd/features/pipelines/presentation/widgets/pipeline_tile.dart';
import 'package:material_ui/material_ui.dart';

class PipelineFeed extends StatelessWidget {
  const PipelineFeed({super.key});

  /// Refreshes the pipeline list and waits for the reload to settle.
  Future<void> _reload(BuildContext context) async {
    context.read<PipelinesBloc>().add(const PipelinesEvent.refreshed());
    await context.read<PipelinesBloc>().stream.firstWhere(
      (s) => s.map(
        loading: (_) => false,
        error: (_) => true,
        data: (d) => !d.isRefreshing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PipelinesBloc, PipelinesState>(
      builder: (context, state) => state.map(
        loading: (_) =>
            const DashboardPlaceholder(child: CircularProgressIndicator()),
        error: (e) => RefreshIndicator(
          onRefresh: () => _reload(context),
          child: DashboardPlaceholder(
            child: DashboardErrorView(
              title: 'Failed to load pipelines',
              message: e.err.toString(),
              color: Theme.of(context).colorScheme.error,
              onRetry: () => context.read<PipelinesBloc>().add(
                const PipelinesEvent.started(),
              ),
            ),
          ),
        ),
        data: (d) => RefreshIndicator(
          onRefresh: () => _reload(context),
          child: d.items.isEmpty
              ? const DashboardPlaceholder(child: Text('No pipelines'))
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: d.items.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, i) => PipelineTile(item: d.items[i]),
                ),
        ),
      ),
    );
  }
}
