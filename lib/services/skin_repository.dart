import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/models.dart';

class SkinRepository {
  SkinRepository._();
  static final SkinRepository instance = SkinRepository._();

  List<SkinEntry> _all = [];
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    final raw = await rootBundle.loadString('assets/accurate_skins.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _all = list
        .map((e) => SkinEntry.fromJson(e as Map<String, dynamic>))
        .where((s) => s.skinId > 0 && s.hero.isNotEmpty)
        .toList();
    _loaded = true;
  }

  /// All hero names, sorted alphabetically.
  List<String> get heroes {
    final set = <String>{};
    for (final s in _all) set.add(s.hero);
    return set.toList()..sort();
  }

  /// Skins for a hero, DEFAULT slot first then sorted by tier.
  List<SkinEntry> skinsForHero(String hero) {
    final list = _all.where((s) => s.hero == hero).toList();
    list.sort((a, b) {
      if (a.isDefault && !b.isDefault) return -1;
      if (!a.isDefault && b.isDefault) return 1;
      return _tierOrder(a.tag).compareTo(_tierOrder(b.tag));
    });
    return list;
  }

  /// Find by skin ID.
  SkinEntry? byId(int id) {
    try {
      return _all.firstWhere((s) => s.skinId == id);
    } catch (_) {
      return null;
    }
  }

  /// Search skins by hero or skin name.
  List<SkinEntry> search(String query) {
    final q = query.toLowerCase();
    return _all
        .where((s) =>
            s.hero.toLowerCase().contains(q) ||
            s.skinName.toLowerCase().contains(q))
        .toList();
  }

  /// Return one representative skin per hero (highest tier non-default).
  List<SkinEntry> heroThumbnails() {
    final map = <String, SkinEntry>{};
    for (final s in _all) {
      final existing = map[s.hero];
      if (existing == null || _tierOrder(s.tag) < _tierOrder(existing.tag)) {
        if (!s.isDefault) map[s.hero] = s;
      }
    }
    // Fall back to default if no non-default found
    for (final s in _all) {
      if (!map.containsKey(s.hero)) map[s.hero] = s;
    }
    return map.values.toList();
  }

  int _tierOrder(String tag) {
    final t = tag.toLowerCase();
    if (t.contains('legend'))    return 0;
    if (t.contains('collector')) return 1;
    if (t.contains('mythic'))    return 2;
    if (t.contains('epic'))      return 3;
    if (t.contains('starlight') || t.contains('star')) return 4;
    if (t.contains('elite'))     return 5;
    if (t.contains('basic'))     return 6;
    return 7;
  }
}
