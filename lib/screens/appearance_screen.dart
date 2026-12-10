import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/appearance_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/glass/app_glass_surface.dart';

class AppearanceEntryTile extends StatelessWidget {
  const AppearanceEntryTile({super.key});
  @override
  Widget build(BuildContext context) => Card(
      margin: EdgeInsets.zero,
      child: ListTile(
          leading: const Icon(Icons.blur_on),
          title: Text(context.strings.appearanceTitle),
          subtitle: Text(context.strings.appearanceHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const AppearanceScreen()))));
}

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final appearance = context.watch<AppearanceProvider?>();
    return Scaffold(
        appBar: AppBar(title: Text(strings.appearanceTitle)),
        body: Stack(children: [
          const Positioned.fill(child: AppGlassBackdrop()),
          ListView(padding: const EdgeInsets.all(20), children: [
            Text(strings.appearanceDescription),
            const SizedBox(height: 20),
            Text(strings.appearanceThemeTitle,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
                child: Column(children: [
              for (final mode in [
                ThemeMode.system,
                ThemeMode.light,
                ThemeMode.dark
              ])
                Semantics(
                    checked:
                        (appearance?.themeMode ?? ThemeMode.system) == mode,
                    inMutuallyExclusiveGroup: true,
                    child: ListTile(
                      key: ValueKey('theme-${mode.name}'),
                      selected:
                          (appearance?.themeMode ?? ThemeMode.system) == mode,
                      leading: Icon(switch (mode) {
                        ThemeMode.system => Icons.brightness_auto,
                        ThemeMode.light => Icons.light_mode_outlined,
                        ThemeMode.dark => Icons.dark_mode_outlined
                      }),
                      title: Text(switch (mode) {
                        ThemeMode.system => strings.appearanceThemeSystem,
                        ThemeMode.light => strings.appearanceThemeLight,
                        ThemeMode.dark => strings.appearanceThemeDark
                      }),
                      subtitle: mode == ThemeMode.system
                          ? Text(strings.appearanceThemeSystemHint)
                          : null,
                      trailing:
                          (appearance?.themeMode ?? ThemeMode.system) == mode
                              ? const Icon(Icons.check)
                              : null,
                      onTap: appearance == null
                          ? null
                          : () async {
                              final saved = await appearance.setThemeMode(mode);
                              if (!saved && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(context.readStrings
                                            .appearanceSaveFailed)));
                              }
                            },
                    )),
            ])),
            const SizedBox(height: 20),
            Text(strings.appearanceEffectsTitle,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
                child: Column(children: [
              for (final mode in GlassMode.values)
                ListTile(
                    leading: Icon(appearance?.mode == mode
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off),
                    title: Text(switch (mode) {
                      GlassMode.automatic => strings.appearanceAuto,
                      GlassMode.frosted => strings.appearanceFrosted,
                      GlassMode.simple => strings.appearanceSimple
                    }),
                    subtitle: Text(switch (mode) {
                      GlassMode.automatic => strings.appearanceAutoHint,
                      GlassMode.frosted => strings.appearanceFrostedHint,
                      GlassMode.simple => strings.appearanceSimpleHint
                    }),
                    selected: (appearance?.mode ?? GlassMode.automatic) == mode,
                    onTap: appearance == null
                        ? null
                        : () async {
                            final saved = await appearance.setMode(mode);
                            if (!saved && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(context
                                          .readStrings.appearanceSaveFailed)));
                            }
                          }),
            ])),
            if (MediaQuery.highContrastOf(context)) ...[
              const SizedBox(height: 12),
              Text(strings.appearanceContrastHint)
            ],
          ]),
        ]));
  }
}
