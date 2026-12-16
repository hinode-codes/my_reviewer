import 'package:material_ui/material_ui.dart';
import 'package:settings_ui/settings_ui.dart';

class SettingsPaneItem {
  const SettingsPaneItem({
    required this.id,
    required this.icon,
    required this.title,
    required this.description,
    required this.sectionsBuilder,
  });

  final String id;
  final IconData icon;
  final String title;
  final String description;
  final List<AbstractSettingsSection> Function() sectionsBuilder;
}

class SettingsPaneGroup {
  const SettingsPaneGroup({
    required this.title,
    required this.items,
    this.extraTiles = const [],
  });

  final String title;
  final List<SettingsPaneItem> items;
  final List<AbstractSettingsTile> extraTiles;
}

class SettingsSplitScaffold extends StatefulWidget {
  const SettingsSplitScaffold({
    super.key,
    required this.title,
    required this.groups,
    required this.initialPaneId,
  });

  final String title;
  final List<SettingsPaneGroup> groups;
  final String initialPaneId;

  @override
  State<SettingsSplitScaffold> createState() => _SettingsSplitScaffoldState();
}

class _SettingsSplitScaffoldState extends State<SettingsSplitScaffold> {
  static const double _splitBreakpoint = 760;

  late String _selectedId = widget.initialPaneId;

  SettingsPaneItem get _activeItem {
    for (final group in widget.groups) {
      for (final item in group.items) {
        if (item.id == _selectedId) return item;
      }
    }
    return widget.groups.first.items.first;
  }

  void _selectItem(
    BuildContext context,
    SettingsPaneItem item, {
    required bool isSplit,
  }) {
    if (isSplit) {
      if (_selectedId == item.id) return;
      setState(() => _selectedId = item.id);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(item.title)),
          body: SettingsList(sections: item.sectionsBuilder()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSplit = constraints.maxWidth >= _splitBreakpoint;
        final active = _activeItem;

        final navList = SettingsList(
          sections: [
            for (final group in widget.groups)
              SettingsSection(
                title: Text(group.title),
                tiles: [
                  for (final item in group.items)
                    SettingsTile.navigation(
                      leading: Icon(item.icon),
                      title: Text(item.title),
                      description: Text(item.description),
                      trailing: isSplit && item.id == active.id
                          ? Icon(
                              Icons.chevron_right_rounded,
                              color: primaryColor,
                            )
                          : null,
                      onPressed: (ctx) =>
                          _selectItem(ctx, item, isSplit: isSplit),
                    ),
                  ...group.extraTiles,
                ],
              ),
          ],
        );

        if (!isSplit) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.title)),
            body: navList,
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(widget.title)),
          body: Row(
            children: [
              SizedBox(width: 320, child: navList),
              const VerticalDivider(width: 1),
              Expanded(
                child: SettingsList(
                  key: ValueKey(active.id),
                  sections: active.sectionsBuilder(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
