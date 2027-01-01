import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/core/widgets/forkd_scaffold.dart';
import 'package:forkd/dependency_injection.dart';
import 'package:forkd/features/auth/domain/entities/account_entity.dart';
import 'package:forkd/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:forkd/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:forkd/features/dashboard/presentation/bloc/merge_requests_bloc.dart';
import 'package:forkd/features/dashboard/presentation/mappers/todo_presenter.dart';
import 'package:forkd/features/dashboard/presentation/widgets/dashboard_chrome.dart';
import 'package:forkd/features/issues/presentation/bloc/issues_bloc.dart';
import 'package:forkd/features/issues/presentation/widgets/issues_feed.dart';
import 'package:forkd/features/issues/presentation/widgets/issues_filters.dart';
import 'package:forkd/features/merge_requests/presentation/widgets/merge_request_feed.dart';
import 'package:forkd/features/merge_requests/presentation/widgets/merge_request_filters.dart';
import 'package:forkd/features/pipelines/presentation/widgets/pipeline_feed.dart';
import 'package:forkd/features/todos/presentation/bloc/todos_bloc.dart';
import 'package:forkd/features/todos/presentation/widgets/todo_feed.dart';
import 'package:forkd/features/todos/presentation/widgets/todo_filters.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class _HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _HomeAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Home'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: Gap.l),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Search',
                onPressed: () {},
                icon: const Icon(Symbols.search),
              ),
              const _NotificationsButton(),
              const _AccountAvatar(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bell with an unread dot while the To-Do feed has pending items.
class _NotificationsButton extends StatelessWidget {
  const _NotificationsButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodosBloc, TodosState>(
      builder: (context, state) => IconButton(
        tooltip: 'Notifications',
        onPressed: () {},
        icon: Badge(
          smallSize: 8,
          backgroundColor: Theme.of(context).colorScheme.tertiary,
          isLabelVisible: state.maybeMap(
            data: (d) => d.items.isNotEmpty,
            orElse: () => false,
          ),
          child: const Icon(Symbols.notifications),
        ),
      ),
    );
  }
}

class _AccountAvatar extends StatelessWidget {
  const _AccountAvatar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<AuthBloc, AuthState>(
      bloc: di<AuthBloc>(),
      builder: (context, state) {
        final account = state.maybeMap(
          data: (d) => d.activeAccount,
          orElse: () => null,
        );
        final label = switch (account) {
          GitlabAccountEntity(:final name) => initialsFor(name),
          GithubAccountEntity(:final login) => initialsFor(login),
          GiteeAccountEntity(:final login) => initialsFor(login),
          null => '',
        };
        return Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Text(
            label,
            style: theme.textTheme.labelSmall!.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        );
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final section = state.map(selected: (s) => s.section);
        return ForkdScaffold(
          appabar: const _HomeAppBar(),
          body: Column(
            children: [
              const SizedBox(height: Gap.s),
              _DashboardTabStrip(section: section),
              const SizedBox(height: Gap.s),
              if (section == DashboardSection.todo)
                const TodoFilters()
              else if (section == DashboardSection.mergeRequests)
                const MergeRequestFilters()
              else if (section == DashboardSection.issues)
                const IssuesFilters()
              else if (section == DashboardSection.pipelines)
                const DashboardFilterBar(
                  filterLabel: 'Your pipelines · All statuses',
                  sortLabel: 'Newest first',
                ),
              const Divider(),
              Expanded(
                child: switch (section) {
                  DashboardSection.todo => const TodoFeed(),
                  DashboardSection.mergeRequests => const MergeRequestFeed(),
                  DashboardSection.issues => const IssuesFeed(),
                  DashboardSection.pipelines => const PipelineFeed(),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardTabStrip extends StatelessWidget {
  const _DashboardTabStrip({required this.section});

  final DashboardSection section;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodosBloc, TodosState>(
      builder: (context, todoState) =>
          BlocBuilder<MergeRequestsBloc, MergeRequestsState>(
            builder: (context, mrState) =>
                BlocBuilder<IssuesBloc, IssuesState>(
                  builder: (context, issueState) => DashboardTabs(
                    selectedIndex: section.index,
                    onChanged: (i) => context.read<DashboardBloc>().add(
                      DashboardEvent.sectionChanged(DashboardSection.values[i]),
                    ),
                    tabs: [
                      DashboardTab(
                        'To-Do',
                        count: todoState.maybeMap(
                          data: (d) => '${d.items.length}',
                          orElse: () => null,
                        ),
                      ),
                      DashboardTab(
                        'MR',
                        count: mrState.maybeMap(
                          data: (d) => '${d.items.length}',
                          orElse: () => null,
                        ),
                      ),
                      DashboardTab(
                        'Issues',
                        count: issueState.maybeMap(
                          data: (d) => '${d.items.length}',
                          orElse: () => null,
                        ),
                      ),
                      const DashboardTab('Pipelines'),
                    ],
                  ),
                ),
          ),
    );
  }
}
