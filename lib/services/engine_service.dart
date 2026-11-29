import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart';

class EngineService {
  EngineService._();

  static const _ch = MethodChannel('com.hendo.injector/engine');
  static const _evCh = EventChannel('com.hendo.injector/lifecycle');

  static Stream<String> get onResume =>
      _evCh.receiveBroadcastStream().map((e) => e as String);

  // ── Game ──────────────────────────────────────────────────────────
  static Future<GameTarget?> findGame() async {
    final r = await _ch.invokeMethod<Map<dynamic, dynamic>>('findGame');
    return r == null ? null : GameTarget.fromMap(r);
  }

  static Future<bool> storageGranted() async =>
      await _ch.invokeMethod<bool>('storageGranted') ?? false;

  static Future<void> openStorageSettings() async =>
      _ch.invokeMethod<void>('openStorageSettings');

  // ── Shizuku ──────────────────────────────────────────────────────
  static Future<String> shizukuState() async =>
      await _ch.invokeMethod<String>('shizukuState') ?? 'unavailable';

  static Future<void> requestShizukuPermission() async =>
      _ch.invokeMethod<void>('requestShizukuPermission');

  static Future<void> bindShizuku() async =>
      _ch.invokeMethod<void>('bindShizuku');

  // ── File ops ─────────────────────────────────────────────────────
  static Future<DownloadResult> downloadFile(String url, String path) async {
    try {
      final r = await _ch
          .invokeMethod<bool>('downloadFile', {'url': url, 'path': path})
          .timeout(const Duration(minutes: 8));
      if (r == true) return const DownloadResult(ok: true);
      return const DownloadResult(ok: false, error: 'Download returned false');
    } on PlatformException catch (e) {
      return DownloadResult(ok: false, error: e.message);
    } catch (e) {
      return DownloadResult(ok: false, error: e.toString());
    }
  }

  static Future<DownloadResult> unzip(String source, String target) async {
    try {
      final r = await _ch
          .invokeMethod<bool>('unzip', {'source': source, 'target': target})
          .timeout(const Duration(minutes: 5));
      if (r == true) return const DownloadResult(ok: true);
      return const DownloadResult(ok: false, error: 'Unzip returned false');
    } on PlatformException catch (e) {
      return DownloadResult(ok: false, error: e.message);
    } catch (e) {
      return DownloadResult(ok: false, error: e.toString());
    }
  }

  static Future<bool> deleteFiles(List<String> paths) async {
    if (paths.isEmpty) return true;
    return await _ch.invokeMethod<bool>('deleteFiles', {'paths': paths})
            .timeout(const Duration(minutes: 2)) ??
        false;
  }

  static Future<bool> deleteFolder(String path) async =>
      await _ch.invokeMethod<bool>('deleteFolder', {'path': path}) ?? false;

  static Future<List<(String, int)>> listZipEntries(String path) async {
    final r = await _ch.invokeMethod<List<dynamic>>(
        'listZipEntries', {'path': path});
    return (r ?? []).map((e) {
      final p = e as List<dynamic>;
      return (p[0] as String, (p[1] as num).toInt());
    }).toList();
  }

  static Future<void> clearRepairMarkers(
          String assetsDir, String dataDir) async =>
      _ch.invokeMethod<void>(
          'clearRepairMarkers', {'assetsDir': assetsDir, 'dataDir': dataDir});

  /// Patches Document.unity3d + AllLanguage_*.unity3d to swap skin name & tag.
  static Future<bool> patchDocumentFiles({
    required String assetsDir,
    required int fromSkinId,
    required int toSkinId,
  }) async {
    try {
      final r = await _ch
          .invokeMethod<bool>('patchDocumentFiles', {
            'assetsDir': assetsDir,
            'fromSkinId': fromSkinId,
            'toSkinId': toSkinId,
          })
          .timeout(const Duration(minutes: 2));
      return r ?? false;
    } catch (_) {
      return false; // non-fatal – visuals still work
    }
  }

  static Future<Directory> cacheDir() async {
    final base = await getExternalStorageDirectory();
    final dir = Directory(
      '${base?.path ?? '/storage/emulated/0/Android/data/com.hendo.injector/files'}/skin_cache',
    );
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }
}
