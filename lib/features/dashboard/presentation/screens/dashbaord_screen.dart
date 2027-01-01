import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/widgets/forkd_scaffold.dart';
import 'package:forkd/dependency_injection.dart';
import 'package:forkd/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:forkd/features/auth/presentation/screens/you_screen.dart';
import 'package:forkd/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:forkd/features/dashboard/presentation/bloc/merge_requests_bloc.dart';
import 'package:forkd/features/dashboard/presentation/screens/home_screen.dart';
import 'package:forkd/features/issues/presentation/bloc/issues_bloc.dart';
import 'package:forkd/features/pipelines/presentation/bloc/pipelines_bloc.dart';
import 'package:forkd/features/projects/presentation/bloc/projects_bloc.dart';
import 'package:forkd/features/projects/presentation/screens/projects_screen.dart';
import 'package:forkd/features/todos/presentation/bloc/todos_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeScreen(),
      const ProjectsScreen(),
      const _ComingSoon('Explore'),
      const YouScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      bloc: di<AuthBloc>(),
      buildWhen: (previous, current) =>
          current.maybeMap(data: (_) => true, orElse: () => false),
      builder: (context, state) {
        final activeAccountKey = state.maybeMap(
          data: (data) => data.activeAccount?.tokenHash,
          orElse: () => null,
        );
        return KeyedSubtree(
          key: ValueKey(activeAccountKey),
          child: MultiBlocProvider(
            providers: [
              BlocProvider<DashboardBloc>(create: (context) => di()),
              BlocProvider<MergeRequestsBloc>(
                create: (context) =>
                    di()..add(const MergeRequestsEvent.started()),
              ),
              BlocProvider<IssuesBloc>(
                create: (context) =>
                    di()..add(const IssuesEvent.started()),
              ),
              BlocProvider<TodosBloc>(
                create: (context) => di()..add(const TodosEvent.started()),
              ),
              BlocProvider<ProjectsBloc>(
                create: (context) => di()..add(const ProjectsEvent.started()),
              ),
              BlocProvider<PipelinesBloc>(
                create: (context) => di()..add(const PipelinesEvent.started()),
              ),
            ],
            child: ForkdScaffold(
              bottomNavigationbar: _BottomBar(
                currentIndex: _currentIndex,
                onTap: (i) => setState(() => _currentIndex = i),
              ),
              body: IndexedStack(index: _currentIndex, children: _screens),
            ),
          ),
        );
      },
    );
  }
}

/// Centered content shown for the non-dashboard bottom-nav destinations.
class _ComingSoon extends StatelessWidget {
  const _ComingSoon(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ForkdScaffold(
      appabar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title is coming soon',
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Symbols.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Symbols.folder),
            label: 'Projects',
          ),
          BottomNavigationBarItem(icon: Icon(Symbols.search), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Symbols.person), label: 'You'),
        ],
      ),
    );
  }
}
