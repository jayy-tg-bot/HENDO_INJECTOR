import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/hc_theme.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      backgroundColor: HC.bg,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 16),
              child: Row(children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(gradient: HC.primaryGrad, borderRadius: BorderRadius.circular(10)),
                  child: const Center(child: Text('H', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900))),
                ),
                const SizedBox(width: 10),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  RichText(text: const TextSpan(children: [
                    TextSpan(text: 'HENDO', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    TextSpan(text: ' FX', style: TextStyle(color: HC.primary, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  ])),
                  const Text('MLBB SKIN INJECTOR', style: TextStyle(color: HC.muted, fontSize: 10, letterSpacing: 1.5)),
                ]),
              ]),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: HCSectionHeader(title: 'INJECT TOOLS'),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _MenuTile(
                  icon: PhosphorIcons.palette(),
                  color: HC.primary,
                  title: 'MLBB Skin Injector',
                  subtitle: '${state.injected.length} skins injected · Shizuku',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _MenuTile(
                  icon: PhosphorIcons.heart(),
                  color: HC.red,
                  title: 'Favorites',
                  subtitle: 'Saved skins for quick inject',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _MenuTile(
                  icon: PhosphorIcons.arrowCounterClockwise(),
                  color: HC.cyan,
                  title: 'Restore All',
                  subtitle: 'Remove all injected skins',
                  onTap: () => _confirmRestoreAll(context, state),
                ),
                const SizedBox(height: 8),
                _MenuTile(
                  icon: PhosphorIcons.lightning(),
                  color: HC.gold,
                  title: 'Second Form / Radiant Kit',
                  subtitle: 'Legend · Collector · Mythic eligible skins',
                  onTap: () {},
                ),
              ]),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: HCSectionHeader(title: 'ACTIVE INJECTIONS'),
            ),
          ),

          state.injected.isEmpty
              ? SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(children: [
                        Icon(PhosphorIcons.palette(), color: HC.faint, size: 36),
                        const SizedBox(height: 10),
                        const Text('No skins injected yet', style: TextStyle(color: HC.muted)),
                        const SizedBox(height: 4),
                        const Text('Go to Heroes to start injecting', style: TextStyle(color: HC.faint, fontSize: 12)),
                      ]),
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _InjectedTile(
                        skin: state.injected[i],
                        onRestore: () => state.restoreSkin(state.injected[i]),
                      ),
                      childCount: state.injected.length,
                    ),
                  ),
                ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  void _confirmRestoreAll(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: HC.surface,
        title: const Text('Restore All', style: TextStyle(color: HC.text)),
        content: const Text('Remove all injected skins and restore originals?', style: TextStyle(color: HC.muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: HC.muted))),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              state.restoreAll();
            },
            child: const Text('Restore All', style: TextStyle(color: HC.red)),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HCCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: HC.text, fontSize: 14, fontWeight: FontWeight.w600)),
          Text(subtitle, style: const TextStyle(color: HC.muted, fontSize: 12)),
        ])),
        Icon(PhosphorIcons.caretRight(), color: HC.faint, size: 16),
      ]),
    );
  }
}

class _InjectedTile extends StatelessWidget {
  final dynamic skin;
  final VoidCallback onRestore;

  const _InjectedTile({required this.skin, required this.onRestore});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: HCCard(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Container(
            width: 8, height: 8,
            decoration: const BoxDecoration(color: HC.green, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(skin.heroName, style: const TextStyle(color: HC.text, fontSize: 13, fontWeight: FontWeight.w600)),
            Text(skin.skinName, style: const TextStyle(color: HC.muted, fontSize: 12)),
          ])),
          GestureDetector(
            onTap: onRestore,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: HC.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: HC.red.withOpacity(0.3)),
              ),
              child: const Text('Restore', style: TextStyle(color: HC.red, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ),
    );
  }
}
