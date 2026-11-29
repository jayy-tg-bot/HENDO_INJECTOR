import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/skin_repository.dart';
import '../state/app_state.dart';
import '../theme/hc_theme.dart';

class HeroDetailScreen extends StatefulWidget {
  final String heroName;
  const HeroDetailScreen({super.key, required this.heroName});

  @override
  State<HeroDetailScreen> createState() => _HeroDetailScreenState();
}

class _HeroDetailScreenState extends State<HeroDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late final List<SkinEntry> _skins;
  SkinEntry? _selected;
  SkinEntry? _replaceSlot;
  bool _secondForm = false;
  bool _radiantKit = false;
  String _skinFilter = 'All';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _skins = SkinRepository.instance.skinsForHero(widget.heroName);
    // Default: select first non-default skin
    _selected = _skins.firstWhere((s) => !s.isDefault, orElse: () => _skins.first);
    // Replace slot defaults to DEFAULT
    _replaceSlot = _skins.firstWhere((s) => s.isDefault, orElse: () => _skins.first);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  List<SkinEntry> get _filteredSkins {
    if (_skinFilter == 'All') return _skins;
    final f = _skinFilter.toLowerCase();
    return _skins.where((s) => s.tag.toLowerCase().contains(f)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final featured = _selected ?? (_skins.isNotEmpty ? _skins.first : null);

    return Scaffold(
      backgroundColor: HC.bg,
      body: Column(
        children: [
          // ── Banner ────────────────────────────────────────────────
          _HeroBanner(skin: featured, heroName: widget.heroName),

          // ── Tabs ─────────────────────────────────────────────────
          Container(
            color: HC.surface,
            child: TabBar(
              controller: _tabs,
              tabs: [
                Tab(text: 'SKINS (${_skins.length})'),
                const Tab(text: 'INJECT'),
              ],
              labelColor: HC.primary,
              unselectedLabelColor: HC.muted,
              indicatorColor: HC.primary,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5),
              dividerColor: HC.border,
            ),
          ),

          // ── Tab views ────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                // Tab 0: Skins grid
                _SkinsTab(
                  skins: _skins,
                  selected: _selected,
                  skinFilter: _skinFilter,
                  onFilterChange: (f) => setState(() => _skinFilter = f),
                  onSelect: (s) => setState(() {
                    _selected = s;
                    if (!s.isDefault) _tabs.animateTo(1);
                  }),
                ),
                // Tab 1: Inject panel
                _InjectTab(
                  skin: _selected,
                  replaceSlot: _replaceSlot,
                  allSkins: _skins,
                  secondForm: _secondForm,
                  radiantKit: _radiantKit,
                  onReplaceSlotChange: (s) => setState(() => _replaceSlot = s),
                  onSecondFormChange: (v) => setState(() => _secondForm = v),
                  onRadiantKitChange: (v) => setState(() => _radiantKit = v),
                  onInject: () => _doInject(state),
                  onRestore: () => _doRestore(state),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _doInject(AppState state) async {
    if (_selected == null || _replaceSlot == null) return;
    final req = InjectRequest(
      skin: _selected!,
      replaceSlot: _replaceSlot!,
      secondForm: _secondForm,
      radiantKit: _radiantKit,
    );
    final ok = await state.injectSkin(req);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error), backgroundColor: HC.red),
      );
    }
  }

  Future<void> _doRestore(AppState state) async {
    final inj = state.injected.where((s) => s.heroName == widget.heroName).toList();
    if (inj.isEmpty) return;
    for (final s in inj) await state.restoreSkin(s);
  }
}

// ── Hero Banner ───────────────────────────────────────────────────────────────

class _HeroBanner extends StatelessWidget {
  final SkinEntry? skin;
  final String heroName;

  const _HeroBanner({this.skin, required this.heroName});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image
        SizedBox(
          height: 220,
          width: double.infinity,
          child: skin?.imageUrl != null
              ? CachedNetworkImage(
                  imageUrl: skin!.imageUrl!,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(color: HC.cardAlt),
                )
              : Container(color: HC.cardAlt),
        ),
        // Gradient overlay
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, HC.bg.withOpacity(0.9)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        // Top bar
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 8,
          right: 8,
          child: Row(children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(PhosphorIcons.arrowLeft(), color: Colors.white),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: HC.gold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: HC.gold.withOpacity(0.4)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(PhosphorIcons.star(), color: HC.gold, size: 14),
                const SizedBox(width: 4),
                const Text('FAVORITE', style: TextStyle(color: HC.gold, fontSize: 11, fontWeight: FontWeight.w700)),
              ]),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: HC.surface.withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: HC.border),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(PhosphorIcons.arrowsOut(), color: HC.muted, size: 14),
                const SizedBox(width: 4),
                const Text('HD', style: TextStyle(color: HC.muted, fontSize: 11, fontWeight: FontWeight.w700)),
              ]),
            ),
          ]),
        ),
        // Hero info
        Positioned(
          bottom: 12,
          left: 16,
          right: 16,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              heroName,
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            if (skin != null)
              Text(
                '${skin!.skinName} · ${skin!.tier}',
                style: const TextStyle(color: HC.muted, fontSize: 13),
              ),
          ]),
        ),
      ],
    );
  }
}

// ── Skins Tab ─────────────────────────────────────────────────────────────────

class _SkinsTab extends StatelessWidget {
  final List<SkinEntry> skins;
  final SkinEntry? selected;
  final String skinFilter;
  final ValueChanged<String> onFilterChange;
  final ValueChanged<SkinEntry> onSelect;

  const _SkinsTab({
    required this.skins,
    this.selected,
    required this.skinFilter,
    required this.onFilterChange,
    required this.onSelect,
  });

  static const _filters = ['All', 'Legend', 'Epic', 'Basic'];

  List<SkinEntry> get _filtered {
    if (skinFilter == 'All') return skins;
    final f = skinFilter.toLowerCase();
    return skins.where((s) => s.tag.toLowerCase().contains(f)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Column(
      children: [
        // Filter chips row
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((f) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => onFilterChange(f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: skinFilter == f ? HC.primary : HC.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: skinFilter == f ? HC.primary : HC.border),
                    ),
                    child: Text(
                      f,
                      style: TextStyle(
                        color: skinFilter == f ? Colors.white : HC.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),
        ),
        // Grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.5,
            ),
            itemCount: filtered.length,
            itemBuilder: (_, i) => _SkinCard(
              skin: filtered[i],
              isSelected: selected?.skinId == filtered[i].skinId,
              onTap: () => onSelect(filtered[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _SkinCard extends StatelessWidget {
  final SkinEntry skin;
  final bool isSelected;
  final VoidCallback onTap;

  const _SkinCard({required this.skin, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? HC.primary : HC.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isSelected ? 11 : 12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image
              skin.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: skin.imageUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(color: HC.cardAlt),
                    )
                  : Container(color: HC.cardAlt),
              // Gradient
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              // Tag pill
              Positioned(
                top: 6, right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: HC.tagColor(skin.tag).withOpacity(0.85),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    skin.tier.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              // Check on selected
              if (isSelected)
                Positioned(
                  top: 6, left: 6,
                  child: Container(
                    width: 20, height: 20,
                    decoration: const BoxDecoration(color: HC.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.check, color: Colors.white, size: 13),
                  ),
                ),
              // Name
              Positioned(
                bottom: 6, left: 6, right: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      skin.skinName,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (skin.series != null)
                      Text(skin.series!, style: const TextStyle(color: HC.muted, fontSize: 9)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Inject Tab ───────────────────────────────────────────────────────────────

class _InjectTab extends StatelessWidget {
  final SkinEntry? skin;
  final SkinEntry? replaceSlot;
  final List<SkinEntry> allSkins;
  final bool secondForm;
  final bool radiantKit;
  final ValueChanged<SkinEntry> onReplaceSlotChange;
  final ValueChanged<bool> onSecondFormChange;
  final ValueChanged<bool> onRadiantKitChange;
  final VoidCallback onInject;
  final VoidCallback onRestore;

  const _InjectTab({
    this.skin,
    this.replaceSlot,
    required this.allSkins,
    required this.secondForm,
    required this.radiantKit,
    required this.onReplaceSlotChange,
    required this.onSecondFormChange,
    required this.onRadiantKitChange,
    required this.onInject,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (skin == null) {
      return const Center(child: Text('Select a skin first', style: TextStyle(color: HC.muted)));
    }

    final isInjecting = state.isInjecting;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Skin preview card ────────────────────────────────────────
        HCCard(
          padding: EdgeInsets.zero,
          child: Row(children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: SizedBox(
                width: 80, height: 80,
                child: skin!.imageUrl != null
                    ? CachedNetworkImage(imageUrl: skin!.imageUrl!, fit: BoxFit.cover)
                    : Container(color: HC.cardAlt),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                HCTag(label: skin!.tier, color: HC.tagColor(skin!.tag)),
                const SizedBox(height: 6),
                Text(skin!.skinName, style: const TextStyle(color: HC.text, fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('3D Model · Full Skill VFX · Voice', style: const TextStyle(color: HC.muted, fontSize: 11)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: HC.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: HC.green.withOpacity(0.4)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(PhosphorIcons.shieldCheck(), color: HC.green, size: 12),
                  const SizedBox(width: 4),
                  const Text('SHIZUKU', style: TextStyle(color: HC.green, fontSize: 10, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ]),
        ),

        const SizedBox(height: 12),

        // ── Shizuku status ────────────────────────────────────────────
        HCCard(
          child: Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: state.shizukuReady
                    ? HC.green.withOpacity(0.15)
                    : HC.red.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                state.shizukuReady ? PhosphorIcons.shieldCheck() : PhosphorIcons.shieldWarning(),
                color: state.shizukuReady ? HC.green : HC.red,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                'Shizuku',
                style: const TextStyle(color: HC.text, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              Text(
                state.shizukuReady ? 'Ready · Privileged access' : 'Not ready · Tap to setup',
                style: const TextStyle(color: HC.muted, fontSize: 12),
              ),
            ])),
            if (!state.shizukuReady)
              TextButton(
                onPressed: () => context.read<AppState>().requestShizuku(),
                child: const Text('SETUP', style: TextStyle(color: HC.primary, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
          ]),
        ),

        const SizedBox(height: 12),

        // ── Replace slot (skin-to-skin) ───────────────────────────────
        HCCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('REPLACE SLOT', style: TextStyle(color: HC.muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
            const SizedBox(height: 8),
            const Text('Tap Swap to change which skin slot gets replaced.', style: TextStyle(color: HC.muted, fontSize: 12)),
            const SizedBox(height: 10),
            Row(children: [
              // Slot thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 44, height: 44,
                  child: replaceSlot?.imageUrl != null
                      ? CachedNetworkImage(imageUrl: replaceSlot!.imageUrl!, fit: BoxFit.cover)
                      : Container(color: HC.cardAlt),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(
                    replaceSlot?.skinName ?? 'DEFAULT',
                    style: const TextStyle(color: HC.text, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: HC.faint.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      replaceSlot?.tier.toUpperCase() ?? 'DEFAULT',
                      style: const TextStyle(color: HC.muted, fontSize: 9, fontWeight: FontWeight.w700),
                    ),
                  ),
                ]),
                const Text('Default Skin · Skin-to-Skin injection', style: TextStyle(color: HC.muted, fontSize: 11)),
              ])),
              // Swap button
              GestureDetector(
                onTap: () => _showSlotPicker(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: HC.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: HC.primary.withOpacity(0.4)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Text('Swap', style: TextStyle(color: HC.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 3),
                    Icon(PhosphorIcons.caretDown(), color: HC.primary, size: 12),
                  ]),
                ),
              ),
            ]),
          ]),
        ),

        const SizedBox(height: 12),

        // ── Extra features ────────────────────────────────────────────
        if (skin!.hasSecondForm || skin!.hasRadiantKit)
          HCCard(
            child: Column(children: [
              if (skin!.hasSecondForm)
                _ToggleRow(
                  icon: PhosphorIcons.lightning(),
                  title: 'Second Form',
                  subtitle: 'Show skin\'s powered-up alternate form',
                  value: secondForm,
                  onChanged: onSecondFormChange,
                  color: HC.gold,
                ),
              if (skin!.hasSecondForm && skin!.hasRadiantKit)
                Divider(color: HC.border, height: 16),
              if (skin!.hasRadiantKit)
                _ToggleRow(
                  icon: PhosphorIcons.sparkle(),
                  title: 'Radiant Kit',
                  subtitle: 'Enhanced visual effects overlay',
                  value: radiantKit,
                  onChanged: onRadiantKitChange,
                  color: HC.cyan,
                ),
            ]),
          ),

        if (skin!.hasSecondForm || skin!.hasRadiantKit) const SizedBox(height: 12),

        // ── Progress/status ───────────────────────────────────────────
        if (isInjecting) ...[
          HCCard(
            child: Column(children: [
              Row(children: [
                SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: HC.primary,
                    value: state.progressPct > 0 ? state.progressPct : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(state.progress, style: const TextStyle(color: HC.text, fontSize: 13))),
                Text(
                  '${(state.progressPct * 100).toInt()}%',
                  style: const TextStyle(color: HC.primary, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ]),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: state.progressPct,
                  backgroundColor: HC.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(HC.primary),
                  minHeight: 3,
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
        ],

        // ── Error ─────────────────────────────────────────────────────
        if (state.error.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: HC.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: HC.red.withOpacity(0.3)),
            ),
            child: Row(children: [
              Icon(PhosphorIcons.warning(), color: HC.red, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(state.error, style: const TextStyle(color: HC.red, fontSize: 13))),
              GestureDetector(
                onTap: () => context.read<AppState>().clearError(),
                child: Icon(PhosphorIcons.x(), color: HC.muted, size: 16),
              ),
            ]),
          ),
          const SizedBox(height: 12),
        ],

        // ── RESTORE button ────────────────────────────────────────────
        OutlinedButton.icon(
          onPressed: isInjecting ? null : onRestore,
          icon: Icon(PhosphorIcons.arrowCounterClockwise(), size: 16),
          label: const Text('RESTORE ORIGINAL'),
          style: OutlinedButton.styleFrom(
            foregroundColor: HC.muted,
            side: BorderSide(color: HC.border),
            minimumSize: const Size(double.infinity, 44),
          ),
        ),

        const SizedBox(height: 10),

        // ── SLIDE TO INJECT ───────────────────────────────────────────
        _SlideToInject(
          label: skin!.skinName,
          enabled: !isInjecting && state.shizukuReady,
          onInject: onInject,
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  void _showSlotPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: HC.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SlotPicker(
        skins: allSkins,
        current: replaceSlot,
        onSelect: (s) {
          onReplaceSlotChange(s);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color color;

  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 16),
      ),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: HC.text, fontSize: 13, fontWeight: FontWeight.w600)),
        Text(subtitle, style: const TextStyle(color: HC.muted, fontSize: 11)),
      ])),
      Switch(
        value: value,
        onChanged: onChanged,
        activeColor: color,
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? color.withOpacity(0.3) : HC.border,
        ),
      ),
    ]);
  }
}

class _SlideToInject extends StatefulWidget {
  final String label;
  final bool enabled;
  final VoidCallback onInject;

  const _SlideToInject({
    required this.label,
    required this.enabled,
    required this.onInject,
  });

  @override
  State<_SlideToInject> createState() => _SlideToInjectState();
}

class _SlideToInjectState extends State<_SlideToInject> {
  double _drag = 0;
  static const _trackW = double.infinity;
  static const _thumbW = 56.0;
  static const _h = 56.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, box) {
        final maxDrag = box.maxWidth - _thumbW - 8;
        return Container(
          height: _h,
          decoration: BoxDecoration(
            gradient: widget.enabled
                ? const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)])
                : null,
            color: widget.enabled ? null : HC.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(alignment: Alignment.centerLeft, children: [
            // Label
            Center(
              child: Text(
                widget.enabled
                    ? 'Slide to Inject · ${widget.label}'
                    : (widget.enabled ? '' : 'Shizuku required'),
                style: TextStyle(
                  color: widget.enabled ? Colors.white.withOpacity(0.7) : HC.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Thumb
            GestureDetector(
              onHorizontalDragUpdate: widget.enabled
                  ? (d) => setState(() {
                        _drag = (_drag + d.delta.dx).clamp(0, maxDrag);
                        if (_drag >= maxDrag * 0.9) {
                          _drag = 0;
                          widget.onInject();
                        }
                      })
                  : null,
              onHorizontalDragEnd: (_) => setState(() => _drag = 0),
              child: Padding(
                padding: EdgeInsets.only(left: 4 + _drag),
                child: Container(
                  width: _thumbW,
                  height: _h - 8,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.chevron_right, color: HC.primaryD, size: 24),
                  ),
                ),
              ),
            ),
          ]),
        );
      },
    );
  }
}

class _SlotPicker extends StatelessWidget {
  final List<SkinEntry> skins;
  final SkinEntry? current;
  final ValueChanged<SkinEntry> onSelect;

  const _SlotPicker({required this.skins, this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        width: 36, height: 4,
        decoration: BoxDecoration(color: HC.border, borderRadius: BorderRadius.circular(2)),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text('SELECT REPLACE SLOT', style: TextStyle(color: HC.muted, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1)),
      ),
      Flexible(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: skins.length,
          itemBuilder: (_, i) {
            final s = skins[i];
            return ListTile(
              onTap: () => onSelect(s),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 44, height: 44,
                  child: s.imageUrl != null
                      ? CachedNetworkImage(imageUrl: s.imageUrl!, fit: BoxFit.cover)
                      : Container(color: HC.cardAlt),
                ),
              ),
              title: Text(s.skinName, style: const TextStyle(color: HC.text, fontSize: 14)),
              subtitle: Text(s.tier, style: const TextStyle(color: HC.muted, fontSize: 12)),
              trailing: current?.skinId == s.skinId
                  ? const Icon(Icons.check_circle, color: HC.primary)
                  : null,
            );
          },
        ),
      ),
      const SizedBox(height: 20),
    ]);
  }
}
