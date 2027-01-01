import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/widgets/filter_tool_bar.dart';
import 'package:forkd/features/dashboard/domain/value_objects/merge_request_filter.dart';
import 'package:forkd/features/dashboard/presentation/bloc/merge_requests_bloc.dart';
import 'package:material_ui/material_ui.dart';

class MergeRequestFilters extends StatelessWidget {
  const MergeRequestFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MergeRequestsBloc, MergeRequestsState>(
      builder: (context, state) {
        final bloc = context.read<MergeRequestsBloc>();
        final scopes = state.maybeMap(
          data: (d) => d.scopes,
          orElse: () => <MrScope>{},
        );
        final statuses = state.maybeMap(
          data: (d) => d.statuses,
          orElse: () => <MrStatus>{},
        );
        final sort = state.maybeMap(
          data: (d) => d.sort,
          orElse: () => MrSort.updated,
        );
        return FilterToolbar(
          groups: const {
            'Scope': ['Assigned to you', 'Review requested', 'Created by you'],
            'Status': ['Open', 'Merged', 'Closed'],
          },
          selected: {
            for (final scope in scopes) scope.label,
            for (final status in statuses) status.label,
          },
          onChanged: (values) => bloc.add(
            MergeRequestsEvent.filtersChanged(
              scopes: MrScope.values
                  .where((s) => values.contains(s.label))
                  .toSet(),
              statuses: MrStatus.values
                  .where((s) => s != MrStatus.all && values.contains(s.label))
                  .toSet(),
            ),
          ),
          sortOptions: [for (final option in MrSort.values) option.label],
          sort: sort.label,
          onSort: (value) => bloc.add(
            MergeRequestsEvent.sortChanged(
              MrSort.values.firstWhere((option) => option.label == value),
            ),
          ),
        );
      },
    );
  }
}
