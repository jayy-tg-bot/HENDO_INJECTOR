import 'dart:convert';
import 'package:http/http.dart' as http;

/// Fetches skin zip download URLs from the Aether FX CDN.
/// Primary: https://arena.fastapicloud.dev/api/heroes/{slug}/
/// The API returns hero data with skins, each skin having a `skin_zip_url` field.
class AetherApi {
  AetherApi._();
  static const _base = 'https://arena.fastapicloud.dev';

  // Cache hero slug → skin_id → download_url
  static final Map<String, Map<int, String>> _cache = {};

  /// Returns the zip download URL for a given hero + skinId.
  /// Returns null if not found.
  static Future<String?> getSkinZipUrl(String heroSlug, int skinId) async {
    // Check cache
    if (_cache[heroSlug] != null) {
      return _cache[heroSlug]![skinId];
    }

    try {
      // Try hero-level endpoint
      final heroUrl = '$_base/api/heroes/${Uri.encodeComponent(heroSlug)}/';
      final res = await http.get(Uri.parse(heroUrl)).timeout(
            const Duration(seconds: 15),
          );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _parseAndCache(heroSlug, data);
        return _cache[heroSlug]?[skinId];
      }
    } catch (_) {}

    // Fallback: search in full list (paginated)
    try {
      final listUrl = '$_base/api/heroes/?search=${Uri.encodeComponent(heroSlug)}';
      final res = await http.get(Uri.parse(listUrl)).timeout(
            const Duration(seconds: 15),
          );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final results = data is List
            ? data
            : (data['results'] as List? ?? []);
        for (final hero in results) {
          final slug = (hero['slug'] ?? hero['hero_slug'] ?? '').toString();
          _parseAndCache(slug, hero);
        }
        return _cache[heroSlug]?[skinId];
      }
    } catch (_) {}

    return null;
  }

  static void _parseAndCache(String slug, dynamic heroData) {
    _cache[slug] ??= {};
    final skins = heroData['skins'] as List? ?? [];
    for (final skin in skins) {
      final id = int.tryParse(skin['skin_id']?.toString() ?? '') ?? 0;
      if (id == 0) continue;
      // Try multiple field names Aether might use
      final url = skin['skin_zip_url'] as String? ??
          skin['zip_url'] as String? ??
          skin['sc'] as String? ??
          skin['download_url'] as String?;
      if (url != null && url.isNotEmpty) {
        _cache[slug]![id] = url;
      }
    }
  }

  /// Direct CDN URL patterns tried when API lookup fails.
  static List<String> fallbackUrls(int skinId) => [
        '$_base/skins/$skinId.zip',
        '$_base/api/skins/$skinId/download/',
        'https://cdn.fastapicloud.dev/mlbb/skins/$skinId.zip',
      ];
}
