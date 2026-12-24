// settings_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_material_color_picker/flutter_material_color_picker.dart';
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:openhiit/core/providers/theme_provider/theme_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:settings_ui/settings_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _showColorPicker(BuildContext context, Color currentColor) {
    Color pickedColor = currentColor;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Accent color'),
          content: MaterialColorPicker(
            allowShades: false,
            selectedColor: pickedColor,
            onMainColorChange: (swatch) {
              setState(() => pickedColor = swatch!);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                context.read<ThemeProvider>().setSeedColor(pickedColor);
                Navigator.of(context).pop();
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final seedColor = context.watch<ThemeProvider>().seedColor;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      // settings_ui 4 reads its colors from package:material_ui, which can't see
      // this app's package:flutter/material.dart theme, so pass it through.
      // Remove once the app itself uses MaterialApp from material_ui.
      body: material_ui.Theme(
        data: material_ui.ThemeData(
          colorScheme: material_ui.ColorScheme.fromSeed(
            seedColor: seedColor,
            brightness: brightness,
          ),
        ),
        child: SettingsList(
          brightness: brightness,
          sections: [
            SettingsSection(
              title: const Text('Appearance'),
              tiles: [
                SettingsTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: const Text('Theme'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _themeModeLabel(
                            context.watch<ThemeProvider>().themeMode),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onPressed: (context) => _showThemePicker(context),
                ),
                CustomSettingsTile(
                  // Transparent Material so the tap ripple shows above the card.
                  child: Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      leading: const Icon(Icons.palette_outlined),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      title: const Text('Accent color'),
                      subtitle: const Text('Sets the app theme color'),
                      trailing: CircleColor(
                        color: seedColor,
                        circleSize: 32,
                      ),
                      onTap: () => _showColorPicker(context, seedColor),
                    ),
                  ),
                ),
              ],
            ),
            SettingsSection(
              title: const Text('About'),
              tiles: [
                SettingsTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.open_in_new),
                  onPressed: (context) async {
                    final Uri url =
                        Uri.parse('https://a-mabe.github.io/OpenHIIT/');
                    if (!await launchUrl(url)) {
                      throw Exception('Could not launch $url');
                    }
                  },
                ),
                SettingsTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Version'),
                  trailing: FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) => Text(
                      snapshot.hasData
                          ? '${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                          : '—',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _themeModeLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
        ThemeMode.system => 'System',
      };

  void _showThemePicker(BuildContext context) {
    final current = context.read<ThemeProvider>().themeMode;

    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Theme'),
        children: [
          RadioGroup<ThemeMode>(
            groupValue: current,
            onChanged: (ThemeMode? value) {
              if (value != null) {
                context.read<ThemeProvider>().setThemeMode(value);
                Navigator.of(context).pop();
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: ThemeMode.values.map((mode) {
                return RadioListTile<ThemeMode>(
                  title: Text(_themeModeLabel(mode)),
                  value: mode,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
