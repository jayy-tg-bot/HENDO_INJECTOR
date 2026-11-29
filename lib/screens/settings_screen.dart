import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/hc_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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

          // ── Skin engine section ──────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: HCSectionHeader(title: 'SKIN ENGINE'),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Shizuku
                HCCard(
                  child: Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: state.shizukuReady
                            ? HC.green.withOpacity(0.1)
                            : HC.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        state.shizukuReady
                            ? PhosphorIcons.shieldCheck()
                            : PhosphorIcons.shieldWarning(),
                        color: state.shizukuReady ? HC.green : HC.red,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Skin Engine & Shizuku', style: TextStyle(color: HC.text, fontSize: 14, fontWeight: FontWeight.w600)),
                      Text(
                        state.shizukuReady
                            ? 'Active · Privileged injection ready'
                            : 'Not connected · Tap Setup',
                        style: TextStyle(color: state.shizukuReady ? HC.green : HC.muted, fontSize: 12),
                      ),
                    ])),
                    if (!state.shizukuReady)
                      _ActionButton(
                        label: 'SETUP',
                        color: HC.primary,
                        onTap: () => _setupShizuku(context, state),
                      ),
                  ]),
                ),

                const SizedBox(height: 8),

                // Game target
                HCCard(
                  child: Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: (state.game != null
                                ? HC.green
                                : HC.red)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        PhosphorIcons.gameController(),
                        color: state.game != null ? HC.green : HC.muted,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('MLBB Installation', style: TextStyle(color: HC.text, fontSize: 14, fontWeight: FontWeight.w600)),
                      Text(
                        state.game != null
                            ? state.game!.packageName
                            : 'Not found · Install MLBB first',
                        style: const TextStyle(color: HC.muted, fontSize: 12),
                      ),
                    ])),
                    _ActionButton(
                      label: 'REFRESH',
                      color: HC.cyan,
                      onTap: () => context.read<AppState>().refreshGame(),
                    ),
                  ]),
                ),

                const SizedBox(height: 8),

                // Active injected
                HCCard(
                  child: Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: HC.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(PhosphorIcons.palette(), color: HC.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Active Injected Skins', style: TextStyle(color: HC.text, fontSize: 14, fontWeight: FontWeight.w600)),
                      Text('${state.injected.length} skin${state.injected.length != 1 ? 's' : ''} active', style: const TextStyle(color: HC.muted, fontSize: 12)),
                    ])),
                    if (state.injected.isNotEmpty)
                      _ActionButton(
                        label: 'STOCK',
                        color: HC.red,
                        onTap: () => state.restoreAll(),
                      ),
                  ]),
                ),

                const SizedBox(height: 8),

                // Clear cache
                HCCard(
                  child: Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: HC.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(PhosphorIcons.trash(), color: HC.orange, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Clear App Cache', style: TextStyle(color: HC.text, fontSize: 14, fontWeight: FontWeight.w600)),
                      Text('Thumbnails & temp files', style: TextStyle(color: HC.muted, fontSize: 12)),
                    ])),
                    _ActionButton(
                      label: 'CLEAN',
                      color: HC.orange,
                      onTap: () {},
                    ),
                  ]),
                ),
              ]),
            ),
          ),

          // ── Community section ────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: HCSectionHeader(title: 'COMMUNITY & SUPPORT'),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _LinkTile(
                  icon: PhosphorIcons.telegramLogo(),
                  title: 'Telegram Community',
                  subtitle: 'Updates, guides & support',
                  color: const Color(0xFF2AABEE),
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _LinkTile(
                  icon: PhosphorIcons.info(),
                  title: 'Privacy & Data Sources',
                  subtitle: 'Local assets, online data, wiki images',
                  color: HC.muted,
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _LinkTile(
                  icon: PhosphorIcons.envelope(),
                  title: 'Feedback',
                  subtitle: 'Report issues or suggest features',
                  color: HC.cyan,
                  onTap: () {},
                ),
              ]),
            ),
          ),

          // ── Version ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(gradient: HC.primaryGrad, borderRadius: BorderRadius.circular(12)),
                    child: const Center(child: Text('H', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900))),
                  ),
                  const SizedBox(height: 8),
                  const Text('Hendo FX', style: TextStyle(color: HC.text, fontSize: 16, fontWeight: FontWeight.w700)),
                  const Text('v1.0.0 · MLBB Skin Injector', style: TextStyle(color: HC.muted, fontSize: 12)),
                  const SizedBox(height: 4),
                  const Text('Built with ❤️ for the MLBB community', style: TextStyle(color: HC.faint, fontSize: 11)),
                ]),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  void _setupShizuku(BuildContext context, AppState state) async {
    await state.requestShizuku();
    if (!state.shizukuReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Open Shizuku app first, then start the service'),
          backgroundColor: HC.orange,
        ),
      );
    }
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _LinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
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
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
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
