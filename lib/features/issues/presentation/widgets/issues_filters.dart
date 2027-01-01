import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/widgets/filter_tool_bar.dart';
import 'package:forkd/features/issues/domain/value_objects/issue_filter.dart';
import 'package:forkd/features/issues/presentation/bloc/issues_bloc.dart';
import 'package:material_ui/material_ui.dart';

class IssuesFilters extends StatelessWidget {
  const IssuesFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IssuesBloc, IssuesState>(
      builder: (context, state) {
        final bloc = context.read<IssuesBloc>();
        final scopes = state.maybeMap(
          data: (d) => d.scopes,
          orElse: () => <IssueScope>{},
        );
        final statuses = state.maybeMap(
          data: (d) => d.statuses,
          orElse: () => <IssueStatus>{},
        );
        final sort = state.maybeMap(
          data: (d) => d.sort,
          orElse: () => IssueSort.updated,
        );
        return FilterToolbar(
          groups: {
            'Scope': [for (final scope in IssueScope.values) scope.label],
            'Status': [for (final status in IssueStatus.values) status.label],
          },
          selected: {
            for (final scope in scopes) scope.label,
            for (final status in statuses) status.label,
          },
          onChanged: (values) => bloc.add(
            IssuesEvent.filtersChanged(
              scopes: IssueScope.values
                  .where((scope) => values.contains(scope.label))
                  .toSet(),
              statuses: IssueStatus.values
                  .where((status) => values.contains(status.label))
                  .toSet(),
            ),
          ),
          sortOptions: [for (final option in IssueSort.values) option.label],
          sort: sort.label,
          onSort: (value) => bloc.add(
            IssuesEvent.sortChanged(
              IssueSort.values.firstWhere((option) => option.label == value),
            ),
          ),
        );
      },
    );
  }
}
