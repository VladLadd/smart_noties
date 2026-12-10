import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_noties/providers/appearance_provider.dart';
import 'package:smart_noties/providers/locale_provider.dart';
import 'package:smart_noties/screens/appearance_screen.dart';
import 'package:smart_noties/theme/app_theme.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Theme choice survives a restart independently of glass settings',
      () async {
    final provider = AppearanceProvider();
    await provider.ready;
    await Future.wait([
      provider.setThemeMode(ThemeMode.dark),
      provider.setMode(GlassMode.simple),
      provider.setThemeMode(ThemeMode.light),
    ]);
    provider.dispose();
    final restored = AppearanceProvider();
    await restored.ready;
    expect(restored.themeMode, ThemeMode.light);
    expect(restored.mode, GlassMode.simple);
    restored.dispose();
  });

  test('Changing effects during loading does not discard the saved theme',
      () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppearanceProvider.themePreferenceKey, 'dark');
    final pending = Completer<SharedPreferences>();
    final provider = AppearanceProvider(preferences: () => pending.future);
    final saved = provider.setMode(GlassMode.simple);
    pending.complete(prefs);
    await provider.ready;
    await saved;
    expect(provider.themeMode, ThemeMode.dark);
    expect(provider.mode, GlassMode.simple);
    provider.dispose();
  });

  test('A delayed load cannot replace a theme just selected by the user',
      () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppearanceProvider.themePreferenceKey, 'dark');
    await prefs.setString(AppearanceProvider.preferenceKey, 'frosted');
    final pending = Completer<SharedPreferences>();
    final provider = AppearanceProvider(preferences: () => pending.future);
    final saved = provider.setThemeMode(ThemeMode.light);
    pending.complete(prefs);
    await provider.ready;
    await saved;
    expect(provider.themeMode, ThemeMode.light);
    expect(provider.mode, GlassMode.frosted);
    provider.dispose();
  });

  testWidgets(
      'Profile appearance changes immediately and system mode follows the device',
      (tester) async {
    final appearance = AppearanceProvider();
    await appearance.ready;
    addTearDown(appearance.dispose);
    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.dark;
    addTearDown(
        tester.binding.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: appearance),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ],
        child: Consumer<AppearanceProvider>(
            builder: (context, provider, _) => MaterialApp(
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: provider.themeMode,
                themeAnimationDuration: Duration.zero,
                home: const AppearanceScreen()))));
    await tester.pumpAndSettle();
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(AppearanceScreen))).brightness;
    Future<void> choose(String key) async {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }

    expect(brightness(), Brightness.dark);
    await choose('theme-light');
    expect(brightness(), Brightness.light);
    expect(appearance.themeMode, ThemeMode.light);
    await choose('theme-dark');
    expect(brightness(), Brightness.dark);
    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.light;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
    await choose('theme-system');
    expect(brightness(), Brightness.light);
    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
    expect(tester.takeException(), isNull);
  });
}
