import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';
import 'package:material_ui/material_ui.dart';

typedef TodoFilterSelection = ({
  TodoTargetType? targetType,
  TodoAction? action,
});

/// Opens the To-Do filter picker. Resolves to null when dismissed without
/// applying.
Future<TodoFilterSelection?> showTodoFilterSheet(
  BuildContext context, {
  TodoTargetType? targetType,
  TodoAction? action,
}) => showModalBottomSheet<TodoFilterSelection>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => TodoFilterSheet(targetType: targetType, action: action),
);

enum _FilterTab { type, action }

class TodoFilterSheet extends StatefulWidget {
  const TodoFilterSheet({this.targetType, this.action, super.key});

  final TodoTargetType? targetType;
  final TodoAction? action;

  @override
  State<TodoFilterSheet> createState() => _TodoFilterSheetState();
}

class _TodoFilterSheetState extends State<TodoFilterSheet>
    with SingleTickerProviderStateMixin {
  static const _actionGroups = <String, List<TodoAction>>{
    'For you': [
      TodoAction.assigned,
      TodoAction.reviewRequested,
      TodoAction.mentioned,
      TodoAction.approvalRequired,
      TodoAction.addedApprover,
      TodoAction.directlyAddressed,
      TodoAction.memberAccessRequested,
      TodoAction.okrCheckinRequested,
      TodoAction.duoWorkflowInputRequired,
      TodoAction.marked,
    ],
    'Reviews': [
      TodoAction.reviewSubmitted,
      TodoAction.reviewApproved,
      TodoAction.reviewChangesRequested,
    ],
    'System & access': [
      TodoAction.pipelineFailed,
      TodoAction.unmergeable,
      TodoAction.sshKeyExpired,
      TodoAction.sshKeyExpiringSoon,
      TodoAction.transferFailed,
      TodoAction.mergeTrainRemoved,
      TodoAction.duoProAccessGranted,
      TodoAction.duoEnterpriseAccessGranted,
      TodoAction.duoCoreAccessGranted,
      TodoAction.orbitAccessGranted,
    ],
  };

  late TodoTargetType? _draftType = widget.targetType;
  late TodoAction? _draftAction = widget.action;
  late final TabController _tabController = TabController(
    length: _FilterTab.values.length,
    vsync: this,
  );
  _FilterTab _tab = _FilterTab.type;

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _draftType = null;
      _draftAction = null;
    });
  }

  void _apply() {
    Navigator.pop<TodoFilterSelection>(context, (
      targetType: _draftType,
      action: _draftAction,
    ));
  }

  Widget _tabLabel(String label, {required bool hasValue}) {
    return Badge(
      isLabelVisible: hasValue,
      smallSize: 6,
      backgroundColor: Theme.of(context).colorScheme.tertiary,
      child: Text(label),
    );
  }

  Widget _choiceChip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      showCheckmark: false,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  Widget _typeChips() {
    return Wrap(
      spacing: Gap.s,
      runSpacing: 8,
      children: [
        for (final type in TodoTargetType.values)
          if (type.apiName != null)
            _choiceChip(
              type.label,
              _draftType == type,
              () =>
                  setState(() => _draftType = _draftType == type ? null : type),
            ),
      ],
    );
  }

  Widget _actionChips() {
    final theme = Theme.of(context);
    final heading = theme.textTheme.titleSmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, group) in _actionGroups.entries.indexed) ...[
          if (i > 0) const SizedBox(height: Gap.s),
          Text(group.key, style: heading),
          const SizedBox(height: 8),
          Wrap(
            spacing: Gap.s,
            runSpacing: 8,
            children: [
              for (final action in group.value)
                _choiceChip(
                  action.filterLabel,
                  _draftAction == action,
                  () => setState(
                    () => _draftAction = _draftAction == action ? null : action,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filter to-dos',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  TextButton(onPressed: _reset, child: const Text('Reset')),
                ],
              ),
              TabBar(
                controller: _tabController,
                onTap: (index) =>
                    setState(() => _tab = _FilterTab.values[index]),
                tabs: [
                  Tab(child: _tabLabel('Type', hasValue: _draftType != null)),
                  Tab(
                    child: _tabLabel('Action', hasValue: _draftAction != null),
                  ),
                ],
              ),
              const SizedBox(height: Gap.s),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: Gap.s),
                  child: _tab == _FilterTab.type
                      ? _typeChips()
                      : _actionChips(),
                ),
              ),
              const SizedBox(height: Gap.s),
              FilledButton(onPressed: _apply, child: const Text('Apply')),
            ],
          ),
        ),
      ),
    );
  }
}
