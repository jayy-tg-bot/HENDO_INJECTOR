import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../models/models.dart';
import '../services/skin_repository.dart';
import '../state/app_state.dart';
import '../theme/hc_theme.dart';
import 'hero_detail_screen.dart';

class HeroesScreen extends StatefulWidget {
  const HeroesScreen({super.key});

  @override
  State<HeroesScreen> createState() => _HeroesScreenState();
}

class _HeroesScreenState extends State<HeroesScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _filter = 'All'; // All | Injected

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = SkinRepository.instance;
    final state = context.watch<AppState>();

    // Build hero list
    final allHeroes = repo.heroes;
    final injectedHeroes = state.injected.map((s) => s.heroName).toSet();

    List<String> heroes;
    if (_query.isNotEmpty) {
      heroes = allHeroes.where((h) => h.toLowerCase().contains(_query.toLowerCase())).toList();
    } else if (_filter == 'Injected') {
      heroes = allHeroes.where((h) => injectedHeroes.contains(h)).toList();
    } else {
      heroes = allHeroes;
    }

    // Thumbnail map
    final thumbMap = <String, SkinEntry>{};
    for (final s in repo.heroThumbnails()) {
      thumbMap[s.hero] = s;
    }

    return Scaffold(
      backgroundColor: HC.bg,
      body: CustomScrollView(
        slivers: [
          // ── Header ───────────────────────────────────────────────
          SliverToBoxAdapter(child: _Header()),

          // ── Spotlight banner ──────────────────────────────────────
          SliverToBoxAdapter(child: _SpotlightBanner(heroCount: allHeroes.length)),

          // ── Search + filter ───────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search bar
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: HC.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: HC.border),
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      style: const TextStyle(color: HC.text, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search hero name…',
                        hintStyle: const TextStyle(color: HC.faint, fontSize: 14),
                        prefixIcon: Icon(PhosphorIcons.magnifyingGlass(),
                            color: HC.faint, size: 18),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: Icon(PhosphorIcons.x(), color: HC.faint, size: 16),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Filter chips
                  Row(children: [
                    _FilterChip(
                      label: 'All',
                      active: _filter == 'All',
                      onTap: () => setState(() => _filter = 'All'),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Injected',
                      count: state.injected.length,
                      active: _filter == 'Injected',
                      icon: PhosphorIcons.lightning(),
                      onTap: () => setState(() => _filter = 'Injected'),
                    ),
                  ]),
                ],
              ),
            ),
          ),

          // ── Section header ────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: HCSectionHeader(
                title: _filter == 'Injected' ? 'INJECTED HEROES' : 'ALL HEROES',
                count: heroes.length.toString(),
              ),
            ),
          ),

          // ── Hero list ────────────────────────────────────────────
          heroes.isEmpty
              ? SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(48),
                    child: Center(
                      child: Column(children: [
                        Icon(PhosphorIcons.smiley(), color: HC.faint, size: 40),
                        const SizedBox(height: 12),
                        const Text('No heroes found', style: TextStyle(color: HC.muted)),
                      ]),
                    ),
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _HeroRow(
                      name: heroes[i],
                      thumb: thumbMap[heroes[i]],
                      injected: injectedHeroes.contains(heroes[i]),
                      skins: repo.skinsForHero(heroes[i]),
                    ),
                    childCount: heroes.length,
                  ),
                ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 12),
      child: Row(children: [
        // Logo box
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: HC.primaryGrad,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Center(
            child: Text('H', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
          ),
        ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          RichText(
            text: const TextSpan(children: [
              TextSpan(text: 'HENDO', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
              TextSpan(text: ' FX', style: TextStyle(color: HC.primary, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
            ]),
          ),
          const Text('MLBB SKIN INJECTOR', style: TextStyle(color: HC.muted, fontSize: 10, letterSpacing: 1.5)),
        ]),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            border: Border.all(color: HC.primary.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text('BETA', style: TextStyle(color: HC.primary, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1)),
        ),
      ]),
    );
  }
}

// ── Spotlight Banner ──────────────────────────────────────────────────────────

class _SpotlightBanner extends StatelessWidget {
  final int heroCount;
  const _SpotlightBanner({required this.heroCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [HC.primaryD, HC.card],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: HC.border),
        ),
        child: Stack(
          children: [
            // Glow
            Positioned(
              right: -20, top: -20,
              child: Container(
                width: 160, height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [HC.primary.withOpacity(0.3), Colors.transparent],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: HC.primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: HC.primary.withOpacity(0.4)),
                    ),
                    child: const Text('SPOTLIGHT • INJECT', style: TextStyle(color: HC.primary, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1)),
                  ),
                  const SizedBox(height: 8),
                  const Text('Heroes ///', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('Full skin injection · Skin-to-Skin', style: TextStyle(color: HC.muted, fontSize: 12)),
                  const Spacer(),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: HC.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.person, color: Colors.white, size: 14),
                        const SizedBox(width: 4),
                        Text('$heroCount HEROES', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filter chip ───────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final int? count;
  final IconData? icon;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.count,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? HC.primary : HC.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? HC.primary : HC.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, color: active ? Colors.white : HC.muted, size: 14),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : HC.muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (count != null && count! > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: active ? Colors.white.withOpacity(0.2) : HC.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: active ? Colors.white : HC.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

// ── Hero row ─────────────────────────────────────────────────────────────────

class _HeroRow extends StatelessWidget {
  final String name;
  final SkinEntry? thumb;
  final bool injected;
  final List<SkinEntry> skins;

  const _HeroRow({
    required this.name,
    this.thumb,
    required this.injected,
    required this.skins,
  });

  @override
  Widget build(BuildContext context) {
    final hasLegend = skins.any((s) => s.tag.toLowerCase().contains('legend'));
    final hasCollector = skins.any((s) => s.tag.toLowerCase().contains('collector'));
    final hasMythic = skins.any((s) => s.tag.toLowerCase().contains('mythic'));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: HCCard(
        padding: EdgeInsets.zero,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => HeroDetailScreen(heroName: name)),
        ),
        child: Row(children: [
          // Portrait
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16), bottomLeft: Radius.circular(16),
            ),
            child: SizedBox(
              width: 80,
              height: 80,
              child: thumb?.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: thumb!.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Shimmer.fromColors(
                        baseColor: HC.surface,
                        highlightColor: HC.card,
                        child: Container(color: HC.surface),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: HC.cardAlt,
                        child: Center(
                          child: Text(name[0], style: const TextStyle(color: HC.muted, fontSize: 24, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    )
                  : Container(
                      color: HC.cardAlt,
                      child: Center(
                        child: Text(name[0], style: const TextStyle(color: HC.muted, fontSize: 24, fontWeight: FontWeight.w700)),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(name, style: const TextStyle(color: HC.text, fontSize: 15, fontWeight: FontWeight.w700)),
                if (injected) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: HC.green.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('INJECTED', style: TextStyle(color: HC.green, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                  ),
                ],
              ]),
              const SizedBox(height: 2),
              Row(children: [
                if (hasLegend) _TierDot(HC.tagColor('Legend')),
                if (hasCollector) _TierDot(HC.tagColor('Collector')),
                if (hasMythic) _TierDot(HC.tagColor('Mythic')),
                const SizedBox(width: 4),
                Text(
                  '${skins.length} skins',
                  style: const TextStyle(color: HC.muted, fontSize: 12),
                ),
                if (hasLegend || hasCollector) ...[
                  const Text(' · ', style: TextStyle(color: HC.faint, fontSize: 12)),
                  const Text('Full VFX & Voice', style: TextStyle(color: HC.muted, fontSize: 12)),
                ],
              ]),
            ]),
          ),
          const SizedBox(width: 8),
          Icon(PhosphorIcons.caretRight(), color: HC.faint, size: 16),
          const SizedBox(width: 12),
        ]),
      ),
    );
  }
}

class _TierDot extends StatelessWidget {
  final Color color;
  const _TierDot(this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7, height: 7,
      margin: const EdgeInsets.only(right: 3),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
