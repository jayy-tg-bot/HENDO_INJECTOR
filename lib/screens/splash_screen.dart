import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/hc_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _barWidth;
  late final Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.5, curve: Curves.elasticOut)),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.3, curve: Curves.easeOut)),
    );
    _barWidth = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.5, 0.95, curve: Curves.easeInOut)),
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.4, 0.7, curve: Curves.easeOut)),
    );

    _ctrl.forward();

    _init();
  }

  Future<void> _init() async {
    final appState = context.read<AppState>();
    await appState.init();
    await Future.delayed(const Duration(milliseconds: 2400));
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HC.bg,
      body: Stack(
        children: [
          // Grid overlay
          CustomPaint(
            painter: _GridPainter(),
            size: MediaQuery.of(context).size,
          ),
          // Gradient glow
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [HC.primary.withOpacity(0.15), Colors.transparent],
                ),
              ),
            ),
          ),
          Center(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Hexagonal logo ──────────────────────────────
                  FadeTransition(
                    opacity: _logoOpacity,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: _HexLogo(),
                    ),
                  ),
                  const SizedBox(height: 28),
                  // ── App name ─────────────────────────────────────
                  FadeTransition(
                    opacity: _textOpacity,
                    child: Column(
                      children: [
                        RichText(
                          text: const TextSpan(children: [
                            TextSpan(
                              text: 'HENDO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 4,
                              ),
                            ),
                            TextSpan(
                              text: ' FX',
                              style: TextStyle(
                                color: HC.primary,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 4,
                              ),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'MLBB SKIN INJECTOR',
                          style: TextStyle(
                            color: HC.muted,
                            fontSize: 12,
                            letterSpacing: 3,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  // ── Progress bar ─────────────────────────────────
                  Opacity(
                    opacity: _textOpacity.value,
                    child: SizedBox(
                      width: 220,
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: Container(
                              height: 2,
                              color: HC.surface,
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: _barWidth.value,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: HC.primaryGrad,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _barWidth.value >= 0.95 ? 'Ready 100%' : 'Loading…',
                                style: const TextStyle(
                                  color: HC.muted, fontSize: 11, letterSpacing: 1,
                                ),
                              ),
                              Text(
                                '${(_barWidth.value * 100).toInt()}%',
                                style: const TextStyle(
                                  color: HC.primary, fontSize: 11, fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Version tag
          Positioned(
            bottom: 32,
            left: 0, right: 0,
            child: Center(
              child: Text(
                'v1.0.0',
                style: TextStyle(color: HC.faint, fontSize: 11, letterSpacing: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HexLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        gradient: HC.primaryGrad,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: HC.primary.withOpacity(0.4), blurRadius: 24, spreadRadius: 2),
        ],
      ),
      child: const Center(
        child: Text(
          'H',
          style: TextStyle(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = HC.border
      ..strokeWidth = 0.5;
    const step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
