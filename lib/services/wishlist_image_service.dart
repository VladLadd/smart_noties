import 'dart:async';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'wishlist_service.dart';

class WishlistImageService {
  static const maxBytes = 10 * 1024 * 1024;
  final http.Client? client;
  final WishlistService api;
  WishlistImageService({this.client, WishlistService? api})
      : api = api ?? WishlistService();

  static bool validURL(String input) {
    final uri = Uri.tryParse(input.trim());
    return input.trim().length <= 2048 &&
        uri != null &&
        ['http', 'https'].contains(uri.scheme) &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
  }

  Future<String> importImage(String url, String token,
      {String? mediaPassword}) async {
    if (!validURL(url)) throw Exception('wishlist_invalid_url');
    try {
      final data = await api.json('/api/wishlists/image', token,
          method: 'POST',
          body: {
            'url': url.trim(),
            if (mediaPassword != null) 'password': mediaPassword
          });
      final path = data is Map ? data['imagePath'] : null;
      if (path is! String || !path.startsWith('/api/image/')) {
        throw Exception('wishlist_image_failed');
      }
      return path;
    } on FormatException {
      throw Exception('wishlist_image_failed');
    }
  }

  /// У гостя на мобильном фото сразу становится локальным вложением.
  /// Токены приложения внешнему сайту не передаются.
  Future<XFile> downloadImage(String url) async {
    if (!validURL(url)) throw Exception('wishlist_invalid_url');
    final active = client ?? http.Client();
    try {
      return await (() async {
        final response =
            await active.send(http.Request('GET', Uri.parse(url.trim())));
        if (response.statusCode != 200) {
          throw Exception('wishlist_image_failed');
        }
        if ((response.contentLength ?? 0) > maxBytes) {
          throw Exception('wishlist_image_too_large');
        }
        final bytes = BytesBuilder(copy: false);
        await for (final chunk in response.stream) {
          if (bytes.length + chunk.length > maxBytes) {
            throw Exception('wishlist_image_too_large');
          }
          bytes.add(chunk);
        }
        final data = bytes.takeBytes();
        final String ext;
        if (data.length >= 3 &&
            data[0] == 255 &&
            data[1] == 216 &&
            data[2] == 255) {
          ext = 'jpg';
        } else if (data.length >= 8 &&
            data[0] == 137 &&
            data[1] == 80 &&
            data[2] == 78 &&
            data[3] == 71) {
          ext = 'png';
        } else if (data.length >= 12 &&
            String.fromCharCodes(data.sublist(0, 4)) == 'RIFF' &&
            String.fromCharCodes(data.sublist(8, 12)) == 'WEBP') {
          if (data.length > 2 * 1024 * 1024) {
            throw Exception('wishlist_image_webp_too_large');
          }
          ext = 'webp';
        } else {
          throw Exception('wishlist_image_invalid');
        }
        return XFile.fromData(data,
            name: 'gift.$ext',
            mimeType: 'image/${ext == 'jpg' ? 'jpeg' : ext}');
      })()
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw Exception('wishlist_image_failed');
    } on http.ClientException {
      throw Exception('wishlist_image_failed');
    } finally {
      if (client == null) active.close();
    }
  }
}
