import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class DashboardTab {
  const DashboardTab(this.label, {this.count});

  final String label;
  final String? count;
}

// Replaces the DashboardTabs class in dashboard_chrome.dart.
// Needs the imports for material_ui and forkd_theme.dart (Gap).
class DashboardTabs extends StatelessWidget {
  const DashboardTabs({
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  });

  final List<DashboardTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Gap.l),
        child: Row(
          spacing: Gap.s,
          children: [
            for (final (i, tab) in tabs.indexed)
              ChoiceChip(
                showCheckmark: false,
                label: Text.rich(
                  TextSpan(
                    text: tab.label,
                    children: [
                      if (tab.count != null)
                        TextSpan(
                          text: '  ${tab.count}',
                          style: const TextStyle(fontWeight: FontWeight.w400),
                        ),
                    ],
                  ),
                ),
                selected: i == selectedIndex,
                onSelected: (_) => onChanged(i),
              ),
          ],
        ),
      ),
    );
  }
}

// Replaces the DashboardFilterBar class in dashboard_chrome.dart.
// Needs material_ui, material_symbols_icons and forkd_theme.dart (Gap).
class DashboardFilterBar extends StatelessWidget {
  const DashboardFilterBar({
    required this.filterLabel,
    required this.sortLabel,
    this.onFilterTap,
    this.onSortTap,
    super.key,
  });

  final String filterLabel;
  final String sortLabel;
  final VoidCallback? onFilterTap;
  final VoidCallback? onSortTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Material rather than a colored Container, so tap ripples stay visible.
    return Material(
      color: scheme.surfaceContainerLow,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: _BarAction(
                  icon: Symbols.filter_list,
                  label: filterLabel,
                  style: theme.textTheme.labelMedium!,
                  onTap: onFilterTap,
                ),
              ),
            ),
            _BarAction(
              icon: Symbols.swap_vert,
              label: sortLabel,
              style: theme.textTheme.bodySmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              onTap: onSortTap,
            ),
          ],
        ),
      ),
    );
  }
}

/// Icon and label. Shows a chevron only when it can be tapped.
class _BarAction extends StatelessWidget {
  const _BarAction({
    required this.icon,
    required this.label,
    required this.style,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final TextStyle style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.s),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: style.color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(Symbols.keyboard_arrow_down, size: 16, color: style.color),
            ],
          ],
        ),
      ),
    );
  }
}
