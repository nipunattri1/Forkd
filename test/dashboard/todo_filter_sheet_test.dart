import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';
import 'package:forkd/features/todos/presentation/widgets/todo_filter_sheet.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _openSheet(
  WidgetTester tester,
  void Function(TodoFilterSelection?) onResult, {
  TodoTargetType? targetType,
  TodoAction? action,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: ForkdTheme.dark,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => onResult(
              await showTodoFilterSheet(
                context,
                targetType: targetType,
                action: action,
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('picks one type and one grouped action', (tester) async {
    TodoFilterSelection? result;
    await _openSheet(tester, (r) => result = r);

    expect(find.text('Filter to-dos'), findsOneWidget);
    expect(find.byType(Tab), findsNWidgets(2));
    expect(find.byType(ChoiceChip), findsNWidgets(15)); // 15 types

    await tester.tap(find.text('Issue'));
    await tester.pump();
    await tester.tap(find.text('Merge request'));
    await tester.pump();

    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    expect(find.text('For you'), findsOneWidget);
    expect(find.text('Reviews'), findsOneWidget);
    expect(find.text('System & access'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(23)); // 23 actions

    await tester.tap(find.text('Review requested'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(result, (
      targetType: TodoTargetType.mergeRequest,
      action: TodoAction.reviewRequested,
    ));
  });

  testWidgets('reset clears draft and dismiss discards changes', (
    tester,
  ) async {
    final results = <TodoFilterSelection?>[];
    await _openSheet(
      tester,
      results.add,
      targetType: TodoTargetType.issue,
      action: TodoAction.mentioned,
    );

    await tester.tap(find.text('Reset'));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(results.last, (targetType: null, action: null));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Issue'));
    await tester.pump();
    await tester.tapAt(const Offset(10, 10)); // barrier dismiss
    await tester.pumpAndSettle();
    expect(results.length, 2);
    expect(results.last, isNull);
  });
}
