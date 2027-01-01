import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/features/issues/application/use_cases/fetch_issue.dart';
import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:forkd/features/issues/domain/repositories/issue_repository.dart';
import 'package:forkd/features/issues/presentation/bloc/issue_detail_bloc.dart';
import 'package:forkd/features/issues/presentation/screens/issue_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

class _Repository implements IssueRepository {
  _Repository({this.error});

  final Exception? error;

  @override
  Future<List<IssueEntity>> fetch() async => const [];

  @override
  Future<IssueEntity> fetchIssue({
    required int projectId,
    required int iid,
  }) async {
    if (error != null) throw error!;
    return IssueEntity(
      id: 84,
      iid: 14,
      projectPath: 'acme/app',
      title: 'Rounding in ledger totals',
      description: 'Rows drift by one cent.',
      labels: const ['bug'],
      author: const IssueUser(username: 'priya', name: 'Priya Nair'),
      assignees: const [IssueUser(username: 'sam', name: 'Sam Lee')],
      milestone: IssueMilestone(
        title: 'v1.0',
        dueDate: DateTime(2026, 11, 20),
      ),
      updatedAt: DateTime.utc(2026, 10, 17),
      createdAt: DateTime.utc(2026, 10, 15),
      taskCount: 4,
      taskCompletedCount: 2,
      webUrl: 'https://gitlab.example.com/acme/app/-/issues/14',
    );
  }
}

Future<void> _pump(WidgetTester tester, IssueRepository repository) async {
  final bloc = IssueDetailBloc(FetchIssue(repository));
  addTearDown(bloc.close);
  await tester.pumpWidget(
    BlocProvider.value(
      value: bloc
        ..add(const IssueDetailEvent.started(projectId: 4, iid: 14)),
      child: MaterialApp(
        theme: ForkdTheme.dark,
        home: const IssueDetailScreen(projectId: 4, iid: 14),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders issue details and actions', (tester) async {
    await _pump(tester, _Repository());

    expect(find.text('acme/app#14'), findsOneWidget);
    expect(find.text('Rounding in ledger totals'), findsOneWidget);
    expect(find.text('Rows drift by one cent.'), findsOneWidget);
    expect(find.text('2 of 4 tasks completed'), findsOneWidget);
    expect(find.text('Priya Nair'), findsOneWidget);
    expect(find.text('Sam Lee'), findsOneWidget);
    expect(find.text('bug'), findsOneWidget);
    expect(find.text('v1.0 · due 2026-11-20'), findsOneWidget);
    expect(find.byTooltip('Copy link'), findsOneWidget);
    expect(find.byTooltip('Open in GitLab'), findsOneWidget);
  });

  testWidgets('renders the two-column layout on wide screens', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _pump(tester, _Repository());

    expect(find.text('Rounding in ledger totals'), findsOneWidget);
    expect(find.text('People'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('explains a 403 without exposing the raw exception', (
    tester,
  ) async {
    final options = RequestOptions(path: '/projects/4/issues/14');
    await _pump(
      tester,
      _Repository(
        error: DioException(
          requestOptions: options,
          response: Response(requestOptions: options, statusCode: 403),
        ),
      ),
    );

    expect(find.text("Couldn't load this issue"), findsOneWidget);
    expect(
      find.textContaining('cannot read this issue'),
      findsOneWidget,
    );
    expect(find.textContaining('DioException'), findsNothing);
  });
}
