import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/engine_service.dart';
import '../services/aether_api.dart';
import '../services/skin_repository.dart';

enum InjectStatus { idle, downloading, extracting, patching, done, error }

class AppState extends ChangeNotifier {
  // ── State ────────────────────────────────────────────────────────
  GameTarget? _game;
  String _shizuku = 'unavailable';
  List<InjectedSkin> _injected = [];
  InjectStatus _status = InjectStatus.idle;
  String _progress = '';
  String _error = '';
  double _progressPct = 0;

  // ── Getters ──────────────────────────────────────────────────────
  GameTarget? get game       => _game;
  String get shizuku         => _shizuku;
  List<InjectedSkin> get injected => _injected;
  InjectStatus get status    => _status;
  String get progress        => _progress;
  String get error           => _error;
  double get progressPct     => _progressPct;
  bool get isInjecting       => _status == InjectStatus.downloading ||
                                 _status == InjectStatus.extracting ||
                                 _status == InjectStatus.patching;
  bool get shizukuReady      => _shizuku == 'bound';

  // ── Init ─────────────────────────────────────────────────────────
  Future<void> init() async {
    await SkinRepository.instance.load();
    await _loadInjected();
    await refreshGame();
    await refreshShizuku();

    EngineService.onResume.listen((_) async {
      await refreshShizuku();
      notifyListeners();
    });
  }

  Future<void> refreshGame() async {
    _game = await EngineService.findGame();
    notifyListeners();
  }

  Future<void> refreshShizuku() async {
    _shizuku = await EngineService.shizukuState();
    notifyListeners();
  }

  Future<void> requestShizuku() async {
    await EngineService.requestShizukuPermission();
    await Future.delayed(const Duration(seconds: 1));
    await refreshShizuku();
  }

  Future<void> bindShizuku() async {
    await EngineService.bindShizuku();
    await Future.delayed(const Duration(milliseconds: 500));
    await refreshShizuku();
  }

  // ── Inject ───────────────────────────────────────────────────────
  Future<bool> injectSkin(InjectRequest req) async {
    if (_game == null) {
      _setError('MLBB not found. Open MLBB once then try again.');
      return false;
    }
    if (!shizukuReady) {
      _setError('Shizuku is not ready. Set it up in Settings.');
      return false;
    }

    _setStatus(InjectStatus.downloading, 'Looking up skin data…', 0.05);

    // ── 1. Find download URL ──────────────────────────────────────
    final skin = req.skin;
    String? zipUrl;

    // Try Aether API
    zipUrl = await AetherApi.getSkinZipUrl(skin.heroSlug, skin.skinId);

    // Try fallback CDN patterns
    if (zipUrl == null) {
      for (final url in AetherApi.fallbackUrls(skin.skinId)) {
        zipUrl = url;
        break; // try first, engine will return error if invalid
      }
    }

    if (zipUrl == null || zipUrl.isEmpty) {
      _setError('No download URL found for ${skin.skinName}. Check your connection.');
      return false;
    }

    _setStatus(InjectStatus.downloading, 'Downloading ${skin.skinName}…', 0.1);

    // ── 2. Download zip ───────────────────────────────────────────
    final cache = await EngineService.cacheDir();
    final zipPath = '${cache.path}/${skin.skinId}.zip';
    final dlResult = await EngineService.downloadFile(zipUrl, zipPath);

    if (!dlResult.ok) {
      // Try additional fallback URLs
      bool downloaded = false;
      for (final url in AetherApi.fallbackUrls(skin.skinId)) {
        if (url == zipUrl) continue;
        final r2 = await EngineService.downloadFile(url, zipPath);
        if (r2.ok) { downloaded = true; break; }
      }
      if (!downloaded) {
        _setError('Download failed: ${dlResult.error ?? 'unknown'}');
        return false;
      }
    }

    _setStatus(InjectStatus.extracting, 'Extracting skin files…', 0.45);

    // ── 3. Extract to game assets ─────────────────────────────────
    final assetsDir = _game!.assetsDir;
    final unzipResult = await EngineService.unzip(zipPath, assetsDir);

    if (!unzipResult.ok) {
      _setError('Extract failed: ${unzipResult.error ?? 'unknown'}');
      // cleanup
      try { File(zipPath).deleteSync(); } catch (_) {}
      return false;
    }

    _setStatus(InjectStatus.patching, 'Patching skin metadata…', 0.75);

    // ── 4. Patch Document.unity3d (name + tag) ────────────────────
    final fromId = req.replaceSlot.skinId; // the slot we're replacing
    final toId   = skin.skinId;            // the skin whose name/tag to show
    await EngineService.patchDocumentFiles(
      assetsDir: assetsDir,
      fromSkinId: fromId,
      toSkinId: toId,
    );

    // ── 5. Clear repair markers so MLBB doesn't re-download ───────
    await EngineService.clearRepairMarkers(assetsDir, _game!.dataDir);

    // ── 6. Record ─────────────────────────────────────────────────
    final entries = await EngineService.listZipEntries(zipPath);
    final injected = InjectedSkin(
      heroName: skin.hero,
      heroSkinId: fromId,
      injectedSkinId: toId,
      skinName: skin.skinName,
      skinTag: skin.tag,
      imageUrl: skin.imageUrl,
      files: entries.map((e) => e.$1).toList(),
    );

    _injected.removeWhere((s) => s.heroSkinId == fromId);
    _injected.add(injected);
    await _saveInjected();

    // cleanup zip
    try { File(zipPath).deleteSync(); } catch (_) {}

    _setStatus(InjectStatus.done, '${skin.skinName} injected!', 1.0);
    notifyListeners();
    await Future.delayed(const Duration(seconds: 2));
    _setStatus(InjectStatus.idle, '', 0);
    return true;
  }

  // ── Restore ──────────────────────────────────────────────────────
  Future<bool> restoreSkin(InjectedSkin injected) async {
    if (_game == null || !shizukuReady) return false;

    _setStatus(InjectStatus.patching, 'Restoring ${injected.heroName}…', 0.3);

    if (injected.files.isNotEmpty) {
      final fullPaths = injected.files
          .map((f) => '${_game!.assetsDir}/$f')
          .toList();
      await EngineService.deleteFiles(fullPaths);
    }

    // Reverse the Document patch
    await EngineService.patchDocumentFiles(
      assetsDir: _game!.assetsDir,
      fromSkinId: injected.injectedSkinId,
      toSkinId: injected.heroSkinId,
    );

    await EngineService.clearRepairMarkers(_game!.assetsDir, _game!.dataDir);

    _injected.removeWhere((s) => s.heroSkinId == injected.heroSkinId);
    await _saveInjected();

    _setStatus(InjectStatus.done, 'Restored!', 1.0);
    notifyListeners();
    await Future.delayed(const Duration(seconds: 2));
    _setStatus(InjectStatus.idle, '', 0);
    return true;
  }

  Future<void> restoreAll() async {
    if (_game == null || !shizukuReady) return;
    final copy = List<InjectedSkin>.from(_injected);
    for (final s in copy) await restoreSkin(s);
  }

  // ── Helpers ──────────────────────────────────────────────────────
  bool isInjected(int skinId) => _injected.any((s) => s.injectedSkinId == skinId);
  InjectedSkin? injectedForSlot(int heroSkinId) {
    try {
      return _injected.firstWhere((s) => s.heroSkinId == heroSkinId);
    } catch (_) {
      return null;
    }
  }

  void _setStatus(InjectStatus s, String msg, double pct) {
    _status = s;
    _progress = msg;
    _progressPct = pct;
    if (s != InjectStatus.error) _error = '';
    notifyListeners();
  }

  void _setError(String msg) {
    _status = InjectStatus.error;
    _error = msg;
    _progress = '';
    notifyListeners();
  }

  void clearError() {
    _error = '';
    _status = InjectStatus.idle;
    notifyListeners();
  }

  // ── Persistence ──────────────────────────────────────────────────
  Future<void> _loadInjected() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('injected_v1') ?? '[]';
    try {
      final list = jsonDecode(raw) as List;
      _injected = list
          .map((e) => InjectedSkin.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _injected = [];
    }
  }

  Future<void> _saveInjected() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'injected_v1',
      jsonEncode(_injected.map((s) => s.toJson()).toList()),
    );
  }
}
