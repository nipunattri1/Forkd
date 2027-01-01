import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Filter button, sort menu and removable chips.
/// [groups] maps a heading to its options. Option names must be unique.
class FilterToolbar extends StatelessWidget {
  const FilterToolbar({
    required this.groups,
    required this.selected,
    required this.onChanged,
    required this.sortOptions,
    required this.sort,
    required this.onSort,
    this.onFilterTap,
    super.key,
  });

  final Map<String, List<String>> groups;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final List<String> sortOptions;
  final String sort;
  final ValueChanged<String> onSort;

  /// Replaces the built-in filter sheet when provided.
  final VoidCallback? onFilterTap;

  void _openSheet(BuildContext context) {
    var draft = {...selected};
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StatefulBuilder(
        builder: (sheet, setSheet) {
          void update(Set<String> next) {
            setSheet(() => draft = next);
            onChanged(next);
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final group in groups.entries) ...[
                    Text(
                      group.key,
                      style: Theme.of(sheet).textTheme.titleSmall,
                    ),
                    for (final option in group.value)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(option),
                        value: draft.contains(option),
                        onChanged: (on) => update(
                          on == true
                              ? {...draft, option}
                              : ({...draft}..remove(option)),
                        ),
                      ),
                    const SizedBox(height: Gap.s),
                  ],
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => update({}),
                        child: const Text('Clear all'),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () => Navigator.pop(sheet),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.s),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: onFilterTap ?? () => _openSheet(context),
                icon: Badge(
                  isLabelVisible: selected.isNotEmpty,
                  label: Text('${selected.length}'),
                  child: const Icon(Symbols.filter_list, size: 20),
                ),
                label: const Text('Filter'),
              ),
              const Spacer(),
              PopupMenuButton<String>(
                tooltip: 'Sort',
                initialValue: sort,
                onSelected: onSort,
                itemBuilder: (_) => [
                  for (final option in sortOptions)
                    PopupMenuItem(value: option, child: Text(option)),
                ],
                child: Padding(
                  padding: const EdgeInsets.all(Gap.s),
                  child: Row(
                    children: [
                      const Icon(Symbols.swap_vert, size: 20),
                      const SizedBox(width: 6),
                      Text(sort, style: text.labelLarge),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (selected.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.s),
            child: Wrap(
              spacing: Gap.s,
              children: [
                for (final option in selected)
                  InputChip(
                    label: Text(option),
                    onDeleted: () => onChanged({...selected}..remove(option)),
                  ),
                TextButton(
                  onPressed: () => onChanged({}),
                  child: const Text('Clear all'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
