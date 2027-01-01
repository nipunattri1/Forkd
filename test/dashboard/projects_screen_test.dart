import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/features/projects/application/use_cases/fetch_projects.dart';
import 'package:forkd/features/projects/domain/entities/project_entity.dart';
import 'package:forkd/features/projects/domain/repositories/project_repository.dart';
import 'package:forkd/features/projects/domain/value_objects/project_tab.dart';
import 'package:forkd/features/projects/presentation/bloc/projects_bloc.dart';
import 'package:forkd/features/projects/presentation/screens/projects_screen.dart';
import 'package:material_ui/material_ui.dart';

class _FakeProjectRepository implements ProjectRepository {
  _FakeProjectRepository(this.items);

  final List<ProjectEntity> items;

  @override
  Future<List<ProjectEntity>> fetch(ProjectTab tab) async => items;

  @override
  Future<int> count(ProjectTab tab) async => items.length;
}

void main() {
  testWidgets('renders the tab strip, name filter and project rows', (
    tester,
  ) async {
    final bloc = ProjectsBloc(
      FetchProjects(
        _FakeProjectRepository([
          ProjectEntity(
            path: 'acme/payments-api',
            name: 'payments-api',
            namespace: 'acme',
            description: 'Ledger, refunds and payouts service.',
            visibility: 'private',
            stars: 12,
            forks: 4,
            openIssues: 9,
            updatedAt: DateTime.now(),
          ),
        ]),
      ),
    )..add(const ProjectsEvent.started());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: ForkdTheme.dark,
        home: BlocProvider.value(value: bloc, child: const ProjectsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Projects'), findsOneWidget);
    expect(find.textContaining('Starred'), findsOneWidget);
    expect(find.textContaining('Yours'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Filter by name'), findsOneWidget);
    expect(find.text('payments-api'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filters projects by name and clears the query', (tester) async {
    final bloc = ProjectsBloc(
      FetchProjects(
        _FakeProjectRepository([
          ProjectEntity(
            path: 'acme/payments-api',
            name: 'payments-api',
            namespace: 'acme',
            description: 'Ledger, refunds and payouts service.',
            visibility: 'private',
            stars: 12,
            forks: 4,
            openIssues: 9,
            updatedAt: DateTime.now(),
          ),
          ProjectEntity(
            path: 'acme/web-checkout',
            name: 'web-checkout',
            namespace: 'acme',
            description: 'Storefront checkout.',
            visibility: 'public',
            stars: 3,
            forks: 1,
            openIssues: 2,
            updatedAt: DateTime.now(),
          ),
        ]),
      ),
    )..add(const ProjectsEvent.started());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: ForkdTheme.dark,
        home: BlocProvider.value(value: bloc, child: const ProjectsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('payments-api'), findsOneWidget);
    expect(find.text('web-checkout'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'checkout');
    await tester.pump();
    expect(find.text('payments-api'), findsNothing);
    expect(find.text('web-checkout'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();
    expect(find.text('payments-api'), findsOneWidget);
    expect(find.text('web-checkout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
