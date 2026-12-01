import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:settings_ui/settings_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = t.settings.main;

    return Scaffold(
      appBar: AppBar(title: Text(s.title)),
      body: SettingsList(sections: [
        ]
      ),
    );
  }
}
