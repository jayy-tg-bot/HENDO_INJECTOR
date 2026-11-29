// ─────────────────────────────────────────────────────────────────────────────
// Hendo Injector – data models
// ─────────────────────────────────────────────────────────────────────────────

class SkinEntry {
  final String hero;
  final String heroSlug;
  final int skinId;
  final String skinName;
  final String? rarity;
  final String tag;
  final String? series;
  final String? availability;
  final String? imageUrl;
  final String? tagImageUrl;
  final bool hd;

  const SkinEntry({
    required this.hero,
    required this.heroSlug,
    required this.skinId,
    required this.skinName,
    this.rarity,
    this.tag = 'DEFAULT',
    this.series,
    this.availability,
    this.imageUrl,
    this.tagImageUrl,
    this.hd = false,
  });

  factory SkinEntry.fromJson(Map<String, dynamic> j) => SkinEntry(
        hero: j['hero'] as String? ?? '',
        heroSlug: j['hero_slug'] as String? ?? '',
        skinId: int.tryParse(j['skin_id']?.toString() ?? '') ?? 0,
        skinName: j['skin_name'] as String? ?? '',
        rarity: j['rarity'] as String?,
        tag: j['tag'] as String? ?? 'DEFAULT',
        series: j['series'] as String?,
        availability: j['availability'] as String?,
        imageUrl: j['image_url'] as String?,
        tagImageUrl: j['tag_image_url'] as String?,
        hd: j['hd'] as bool? ?? false,
      );

  String get tier => _tier();
  bool get hasSecondForm => ['legend', 'collector', 'mythic']
      .any((t) => tag.toLowerCase().contains(t));
  bool get hasRadiantKit => ['legend', 'collector', 'mythic', 'epic', 'starlight']
      .any((t) => tag.toLowerCase().contains(t));
  bool get isDefault => tag.toUpperCase() == 'DEFAULT';

  String _tier() {
    final t = tag.toLowerCase();
    if (t.contains('legend'))    return 'Legend';
    if (t.contains('collector')) return 'Collector';
    if (t.contains('mythic'))    return 'Mythic';
    if (t.contains('epic'))      return 'Epic';
    if (t.contains('starlight') || t.contains('star')) return 'StarLight';
    if (t.contains('elite'))     return 'Elite';
    if (t.contains('basic'))     return 'Basic';
    if (t.toUpperCase() == 'DEFAULT') return 'Default';
    if (series != null) return series!;
    return tag;
  }
}

// ── Inject models ────────────────────────────────────────────────────────────

class InjectedSkin {
  final String heroName;
  final int heroSkinId;      // the DEFAULT slot skin id
  final int injectedSkinId;  // the skin we're showing
  final String skinName;
  final String skinTag;
  final String? imageUrl;
  final List<String> files;

  const InjectedSkin({
    required this.heroName,
    required this.heroSkinId,
    required this.injectedSkinId,
    required this.skinName,
    required this.skinTag,
    this.imageUrl,
    this.files = const [],
  });

  factory InjectedSkin.fromJson(Map<String, dynamic> j) => InjectedSkin(
        heroName: j['heroName'] as String? ?? '',
        heroSkinId: j['heroSkinId'] as int? ?? 0,
        injectedSkinId: j['injectedSkinId'] as int? ?? 0,
        skinName: j['skinName'] as String? ?? '',
        skinTag: j['skinTag'] as String? ?? '',
        imageUrl: j['imageUrl'] as String?,
        files: (j['files'] as List? ?? []).cast<String>(),
      );

  Map<String, dynamic> toJson() => {
        'heroName': heroName,
        'heroSkinId': heroSkinId,
        'injectedSkinId': injectedSkinId,
        'skinName': skinName,
        'skinTag': skinTag,
        'imageUrl': imageUrl,
        'files': files,
      };
}

class InjectRequest {
  final SkinEntry skin;        // skin to inject
  final SkinEntry replaceSlot; // slot being replaced (skin-to-skin donor)
  final bool secondForm;
  final bool radiantKit;

  const InjectRequest({
    required this.skin,
    required this.replaceSlot,
    this.secondForm = false,
    this.radiantKit = false,
  });
}

class GameTarget {
  final String packageName;
  final String assetsDir;
  final String dataDir;

  const GameTarget({
    this.packageName = '',
    this.assetsDir = '',
    this.dataDir = '',
  });

  factory GameTarget.fromMap(Map<dynamic, dynamic> m) => GameTarget(
        packageName: m['packageName'] as String? ?? '',
        assetsDir: m['assetsDir'] as String? ?? '',
        dataDir: m['dataDir'] as String? ?? '',
      );
}

class DownloadResult {
  final bool ok;
  final String? error;

  const DownloadResult({required this.ok, this.error});
}
