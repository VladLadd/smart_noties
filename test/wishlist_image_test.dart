import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_noties/models/note_model.dart';
import 'package:smart_noties/providers/auth_provider.dart';
import 'package:smart_noties/providers/locale_provider.dart';
import 'package:smart_noties/providers/notes_provider.dart';
import 'package:smart_noties/screens/wishlist_edit_screen.dart';
import 'package:smart_noties/services/wishlist_image_service.dart';
import 'package:smart_noties/services/wishlist_service.dart';

class _ImageAPI extends WishlistService {
  String? url;
  bool fail = false;
  @override
  Future<dynamic> json(String path, String token,
      {String method = 'GET', Map<String, dynamic>? body}) async {
    expect(path, '/api/wishlists/image');
    expect(method, 'POST');
    url = body!['url'] as String;
    if (fail) throw Exception('wishlist_image_invalid');
    return {'imagePath': '/api/image/1/gift.jpg'};
  }
}

class _Notes extends NotesProvider {
  Note? saved;
  @override
  Future<Note> saveWishlist(Note note,
      {required String? token,
      required int? userId,
      int? wishlistRevision}) async {
    saved = note;
    return note;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgaPj/HwAEggJ/59habAAAAABJRU5ErkJggg==');
  test('Guest download returns bytes and never sends app credentials',
      () async {
    final client = MockClient((request) async {
      expect(request.url.toString(), 'https://images.example.com/photo');
      expect(request.headers.containsKey('authorization'), isFalse);
      return http.Response.bytes(png, 200);
    });
    addTearDown(client.close);
    final file = await WishlistImageService(client: client)
        .downloadImage('https://images.example.com/photo');
    expect(await file.readAsBytes(), png);
    expect(file.mimeType, 'image/png');
  });
  test('Guest image loader rejects unsafe URLs and non-image responses',
      () async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return http.Response('<html>no photo</html>', 200);
    });
    addTearDown(client.close);
    final service = WishlistImageService(client: client);
    for (final url in [
      'file:///private/photo.png',
      'javascript:alert(1)',
      'https://user:pass@example.com/a.png'
    ]) {
      await expectLater(service.downloadImage(url), throwsException);
    }
    expect(calls, 0);
    await expectLater(
        service.downloadImage('https://example.com/image'),
        throwsA(
            predicate((e) => e.toString().contains('wishlist_image_invalid'))));
  });
  test('Guest downloads enforce the size limit even without Content-Length',
      () async {
    final client = MockClient.streaming((_, __) async => http.StreamedResponse(
        Stream.fromIterable(
            [Uint8List(WishlistImageService.maxBytes), Uint8List(1)]),
        200));
    addTearDown(client.close);
    await expectLater(
        WishlistImageService(client: client)
            .downloadImage('https://example.com/image'),
        throwsA(predicate(
            (e) => e.toString().contains('wishlist_image_too_large'))));
  });
  testWidgets(
      'Gift image URL is imported, can be replaced, and survives note saving',
      (tester) async {
    final auth = AuthProvider();
    await tester.pump();
    auth.token = 'test-token';
    auth.userId = 1;
    final notes = _Notes();
    final api = _ImageAPI();
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ChangeNotifierProvider<NotesProvider>.value(value: notes),
    ], child: MaterialApp(home: WishlistEditScreen(productService: api))));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('wishlist-title')), 'Birthday');
    await tester.tap(find.text('Добавить подарок'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('gift-title')), 'Camera');
    // Поля не соприкасаются даже с плавающей подписью валюты.
    final gap = tester.getTopLeft(find.byKey(const ValueKey('RUB'))).dy -
        tester.getBottomLeft(find.byKey(const ValueKey('gift-price'))).dy;
    expect(gap, greaterThanOrEqualTo(16));
    expect(find.byKey(const ValueKey('gift-photo-file')), findsOneWidget);
    Future<void> openLink() async {
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await Scrollable.ensureVisible(
          tester.element(find.byKey(const ValueKey('gift-photo-link'))),
          alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('gift-photo-link')));
      await tester.pumpAndSettle();
    }

    await openLink();
    await tester.enterText(
        find.byKey(const ValueKey('gift-image-url')), 'javascript:alert(1)');
    await tester.tap(find.text('Загрузить фото'));
    await tester.pumpAndSettle();
    expect(api.url, isNull);
    await tester.enterText(find.byKey(const ValueKey('gift-image-url')),
        'https://images.example.com/gift.png');
    await tester.tap(find.text('Загрузить фото'));
    await tester.pumpAndSettle();
    expect(api.url, 'https://images.example.com/gift.png');
    expect(find.byKey(const ValueKey('gift-image-url')), findsNothing);
    api.fail = true;
    await openLink();
    await tester.enterText(find.byKey(const ValueKey('gift-image-url')),
        'https://images.example.com/bad');
    await tester.tap(find.text('Загрузить фото'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gift-image-url-error')), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Отмена').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();
    expect(
        notes.saved!.wishlist.items.single.imagePath, '/api/image/1/gift.jpg');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    auth.dispose();
    notes.dispose();
  });
  testWidgets(
      'A guest image link becomes a local photo before the note is saved',
      (tester) async {
    final client = MockClient((_) async => http.Response.bytes(png, 200));
    final auth = AuthProvider();
    Uint8List? stored;
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ],
        child: MaterialApp(
            home: WishlistEditScreen(
                imageService: WishlistImageService(client: client),
                onSave: (note) async {
                  final path = note.wishlist.items.single.imagePath;
                  expect(path.startsWith('http'), isFalse);
                  stored = await File(path).readAsBytes();
                  return note;
                }))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Добавить подарок'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('gift-title')), 'Local gift');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(
        tester.element(find.byKey(const ValueKey('gift-photo-link'))),
        alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('gift-photo-link')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('gift-image-url')),
        'https://images.example.com/gift.png');
    await tester.runAsync(() async {
      await tester.tap(find.text('Загрузить фото'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gift-image-url-error')), findsNothing);
    expect(find.byKey(const ValueKey('gift-image-url')), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить').last);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(stored, png);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    auth.dispose();
    client.close();
  });
}
