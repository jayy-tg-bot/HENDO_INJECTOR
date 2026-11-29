import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Hendo Injector color system – purple / gold aesthetic
class HC {
  HC._();

  // ── Backgrounds ──────────────────────────────────────────────────
  static const Color bg      = Color(0xFF090714);
  static const Color surface = Color(0xFF110F28);
  static const Color card    = Color(0xFF1A1840);
  static const Color cardAlt = Color(0xFF201E4A);
  static const Color border  = Color(0x17FFFFFF);

  // ── Brand ────────────────────────────────────────────────────────
  static const Color primary  = Color(0xFF8B5CF6); // purple
  static const Color primaryD = Color(0xFF6D28D9);
  static const Color gold     = Color(0xFFF59E0B); // amber/gold
  static const Color cyan     = Color(0xFF22D3EE);
  static const Color green    = Color(0xFF10B981);
  static const Color red      = Color(0xFFEF4444);
  static const Color orange   = Color(0xFFF97316);

  // ── Text ────────────────────────────────────────────────────────
  static const Color text    = Color(0xFFF1F5F9);
  static const Color muted   = Color(0xFF94A3B8);
  static const Color faint   = Color(0xFF475569);

  // ── Gradients ────────────────────────────────────────────────────
  static const LinearGradient primaryGrad = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGrad = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGrad = LinearGradient(
    colors: [Color(0xFF090714), Color(0xFF0D0B22)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Tag colors ───────────────────────────────────────────────────
  static Color tagColor(String? tag) {
    if (tag == null) return faint;
    final t = tag.toLowerCase();
    if (t.contains('legend'))    return const Color(0xFFEF4444);
    if (t.contains('collector')) return const Color(0xFFF97316);
    if (t.contains('mythic'))    return const Color(0xFFEC4899);
    if (t.contains('epic'))      return primary;
    if (t.contains('starlight') || t.contains('star')) return gold;
    if (t.contains('elite'))     return cyan;
    if (t.contains('basic'))     return muted;
    if (t.contains('default'))   return faint;
    return const Color(0xFF64748B);
  }

  static Color tagBg(String? tag) => tagColor(tag).withOpacity(0.15);
}

ThemeData buildHendoTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: HC.bg,
    colorScheme: const ColorScheme.dark(
      primary: HC.primary,
      secondary: HC.gold,
      surface: HC.surface,
      onPrimary: Colors.white,
      onSecondary: Colors.black,
      onSurface: HC.text,
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
      headlineLarge: GoogleFonts.inter(
        color: HC.text, fontSize: 28, fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineMedium: GoogleFonts.inter(
        color: HC.text, fontSize: 22, fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: GoogleFonts.inter(
        color: HC.text, fontSize: 18, fontWeight: FontWeight.w600,
      ),
      titleMedium: GoogleFonts.inter(
        color: HC.text, fontSize: 15, fontWeight: FontWeight.w600,
      ),
      bodyLarge: GoogleFonts.inter(color: HC.text, fontSize: 15),
      bodyMedium: GoogleFonts.inter(color: HC.muted, fontSize: 13),
      labelSmall: GoogleFonts.inter(
        color: HC.muted, fontSize: 11, fontWeight: FontWeight.w500,
        letterSpacing: 0.6,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: HC.bg,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.inter(
        color: HC.text, fontSize: 18, fontWeight: FontWeight.w700,
      ),
      iconTheme: const IconThemeData(color: HC.text),
    ),
    cardTheme: const CardTheme(
      color: HC.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: HC.border, space: 1),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

// ── Shared widget helpers ────────────────────────────────────────────

class HCCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final double radius;
  final VoidCallback? onTap;
  final Gradient? gradient;

  const HCCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.radius = 16,
    this.onTap,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? HC.card) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: HC.border),
      ),
      child: child,
    );
    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          splashColor: HC.primary.withOpacity(0.1),
          child: content,
        ),
      );
    }
    return content;
  }
}

class HCTag extends StatelessWidget {
  final String label;
  final Color? color;

  const HCTag({super.key, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? HC.tagColor(label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.withOpacity(0.4)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: c, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class HCSectionHeader extends StatelessWidget {
  final String title;
  final String? count;

  const HCSectionHeader({super.key, required this.title, this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [
        Text(
          title,
          style: const TextStyle(
            color: HC.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: HC.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              count!,
              style: const TextStyle(
                color: HC.primary, fontSize: 11, fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        const SizedBox(width: 12),
        Expanded(child: Divider(color: HC.border)),
        const SizedBox(width: 8),
        Text('///', style: TextStyle(color: HC.primary.withOpacity(0.5), fontSize: 11)),
      ]),
    );
  }
}
