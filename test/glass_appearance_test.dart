import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_noties/providers/appearance_provider.dart';
import 'package:smart_noties/providers/auth_provider.dart';
import 'package:smart_noties/providers/locale_provider.dart';
import 'package:smart_noties/providers/notes_provider.dart';
import 'package:smart_noties/models/note_model.dart';
import 'package:smart_noties/screens/notes_grid_screen.dart';
import 'package:smart_noties/widgets/glass/app_glass_toolbar.dart';
import 'package:smart_noties/theme/app_theme.dart';
import 'package:smart_noties/widgets/glass/app_glass_surface.dart';
import 'package:smart_noties/widgets/glass/app_glass_button.dart';
import 'package:smart_noties/widgets/glass/app_glass_segmented_control.dart';

class _PreviewNotes extends NotesProvider {
  @override
  List<Note> get notes => List.generate(
      12,
      (index) => Note(
          id: '$index',
          title: 'Note $index',
          body: 'Preview text',
          color: index.isEven ? Colors.white : Colors.black));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('A delayed preference load cannot overwrite a choice made by the user',
      () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppearanceProvider.preferenceKey, 'frosted');
    final pending = Completer<SharedPreferences>();
    final provider = AppearanceProvider(preferences: () => pending.future);
    final saved = provider.setMode(GlassMode.simple);
    pending.complete(prefs);
    await provider.ready;
    expect(await saved, isTrue);
    expect(provider.mode, GlassMode.simple);
    expect(prefs.getString(AppearanceProvider.preferenceKey), 'simple');
    provider.dispose();
    final restored = AppearanceProvider();
    await restored.ready;
    expect(restored.mode, GlassMode.simple);
    restored.dispose();
  });

  test('Fast appearance changes are persisted in the order they were selected',
      () async {
    final provider = AppearanceProvider();
    await provider.ready;
    await Future.wait([
      provider.setMode(GlassMode.simple),
      provider.setMode(GlassMode.frosted),
      provider.setMode(GlassMode.automatic)
    ]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppearanceProvider.preferenceKey), 'automatic');
    provider.dispose();
  });

  test('Unavailable storage does not prevent changing appearance', () async {
    final provider = AppearanceProvider(
        preferences: () async => throw StateError('unavailable'));
    await provider.ready;
    expect(await provider.setMode(GlassMode.simple), isFalse);
    expect(provider.mode, GlassMode.simple);
    provider.dispose();
  });

  testWidgets('Simple appearance and high contrast remove backdrop filters',
      (tester) async {
    final provider = AppearanceProvider();
    await provider.ready;
    addTearDown(provider.dispose);
    Future<void> render({bool contrast = false}) =>
        tester.pumpWidget(ChangeNotifierProvider.value(
            value: provider,
            child: MaterialApp(
                theme: AppTheme.dark,
                home: MediaQuery(
                    data: MediaQueryData(highContrast: contrast),
                    child: const Scaffold(
                        body: AppGlassSurface(child: Text('Content')))))));
    await render();
    expect(find.byType(BackdropFilter), findsOneWidget);
    await provider.setMode(GlassMode.simple);
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);
    await provider.setMode(GlassMode.frosted);
    await render(contrast: true);
    expect(find.byType(BackdropFilter), findsNothing);
    await render();
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets(
      'Glass actions remain keyboard accessible and respect disabled state',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
            body: AppGlassButton(
                onPressed: () => calls++, child: const Text('Save')))));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(calls, 1);
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: AppGlassButton(child: Text('Save')))));
    await tester.tap(find.text('Save'));
    expect(calls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Long filter labels scroll on narrow screens with large text',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var selected = 0;
    var reduced = false;
    late StateSetter update;
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark,
        home: StatefulBuilder(builder: (context, setState) {
          update = setState;
          return MediaQuery(
              data: MediaQueryData(
                  textScaler: const TextScaler.linear(1.7),
                  disableAnimations: reduced),
              child: Scaffold(
                  body: AppGlassSegmentedControl<int>(
                      value: selected,
                      options: const {
                        0: 'Все',
                        1: 'Входящие',
                        2: 'Созданные',
                        3: 'Вишлисты',
                        4: 'Архив'
                      },
                      onChanged: (value) => setState(() => selected = value))));
        })));
    await tester.ensureVisible(find.text('Архив'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Архив'));
    await tester.pumpAndSettle();
    expect(selected, 4);
    update(() => reduced = true);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Все'));
    await tester.tap(find.text('Все'));
    await tester.pumpAndSettle();
    expect(selected, 0);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'Floating controls do not cover the last note and hide with the keyboard',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var keyboard = false;
    late StateSetter update;
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider<NotesProvider>(create: (_) => _PreviewNotes()),
        ],
        child: MaterialApp(
            theme: AppTheme.dark,
            home: StatefulBuilder(builder: (context, setState) {
              update = setState;
              return MediaQuery(
                  data: MediaQueryData(
                      size: const Size(320, 700),
                      viewInsets: EdgeInsets.only(bottom: keyboard ? 250 : 0)),
                  child: const NotesGridScreen());
            }))));
    await tester.pumpAndSettle();
    final lightTitle = tester.element(find.text('Note 0'));
    final darkTitle = tester.element(find.text('Note 1'));
    expect(DefaultTextStyle.of(lightTitle).style.color, Colors.black);
    expect(DefaultTextStyle.of(darkTitle).style.color, Colors.white);
    await tester.tap(find.byIcon(Icons.view_list));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.text('Note 11')).dy,
        lessThan(tester.getTopLeft(find.byType(AppGlassToolbar)).dy));
    update(() => keyboard = true);
    await tester.pumpAndSettle();
    expect(find.byType(AppGlassToolbar), findsNothing);
    update(() => keyboard = false);
    await tester.pumpAndSettle();
    expect(find.byType(AppGlassToolbar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
