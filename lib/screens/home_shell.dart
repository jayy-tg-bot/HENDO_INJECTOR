import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../theme/hc_theme.dart';
import 'heroes_screen.dart';
import 'menu_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _screens = [HeroesScreen(), MenuScreen(), SettingsScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HC.bg,
      body: IndexedStack(index: _tab, children: _screens),
      bottomNavigationBar: _HendoNav(
        current: _tab,
        onSelect: (i) => setState(() => _tab = i),
      ),
    );
  }
}

class _HendoNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onSelect;

  const _HendoNav({required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HC.surface,
        border: Border(top: BorderSide(color: HC.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: PhosphorIcons.users(),
                label: 'Heroes',
                active: current == 0,
                onTap: () => onSelect(0),
              ),
              _NavItem(
                icon: PhosphorIcons.squaresFour(),
                label: 'Menu',
                active: current == 1,
                onTap: () => onSelect(1),
              ),
              _NavItem(
                icon: PhosphorIcons.gear(),
                label: 'Settings',
                active: current == 2,
                onTap: () => onSelect(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: active ? HC.primary.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? HC.primary : HC.faint, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: active ? HC.primary : HC.faint,
                fontSize: 10,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
