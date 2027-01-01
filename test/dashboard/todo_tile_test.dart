import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';
import 'package:forkd/features/todos/presentation/widgets/todo_tile.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: ForkdTheme.dark,
    home: Scaffold(body: SizedBox(width: 390, child: child)),
  );

  testWidgets('renders a user to-do row', (tester) async {
    await tester.pumpWidget(
      wrap(
        TodoTile(
          item: TodoEntity(
            id: 1,
            action: TodoAction.reviewRequested,
            targetType: TodoTargetType.mergeRequest,
            title: 'Replace deprecated Stripe SDK calls',
            projectPath: 'acme/web-checkout',
            iid: 1207,
            createdAt: DateTime.now(),
            authorName: 'Priya Nair',
          ),
        ),
      ),
    );

    expect(find.text('Replace deprecated Stripe SDK calls'), findsOneWidget);
    expect(find.textContaining('acme/web-checkout · !1207'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders a system to-do row without an author', (tester) async {
    await tester.pumpWidget(
      wrap(
        TodoTile(
          item: TodoEntity(
            id: 2,
            action: TodoAction.pipelineFailed,
            targetType: TodoTargetType.mergeRequest,
            title: 'Draft: Bump terraform aws provider to 5.x',
            projectPath: 'platform/infra-modules',
            iid: 96,
            createdAt: DateTime.now(),
          ),
        ),
      ),
    );

    expect(find.textContaining('platform/infra-modules · !96'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders a namespace todo without an iid', (tester) async {
    await tester.pumpWidget(
      wrap(
        TodoTile(
          item: TodoEntity(
            id: 3,
            action: TodoAction.mentioned,
            targetType: TodoTargetType.namespace,
            title: 'acme',
            projectPath: 'acme',
            iid: null,
            createdAt: DateTime.now(),
            authorName: 'Priya Nair',
          ),
        ),
      ),
    );

    expect(find.text('acme'), findsOneWidget);
    expect(find.textContaining('acme · '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
