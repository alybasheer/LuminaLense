import 'package:flutter/material.dart';
import 'pairing_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _slideController;

  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _scaleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _slideController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _taglineFade = CurvedAnimation(parent: _fadeController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeIn));

    _scaleController.forward();
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () { if (mounted) _slideController.forward(); });

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const PairingScreen(),
            transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: _scaleAnim,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: const TransVisionLogo(size: 130),
                  ),
                ),
                const SizedBox(height: 32),
                SlideTransition(
                  position: _slideAnim,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: RichText(
                      text: const TextSpan(children: [
                        TextSpan(text: 'Trans', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 1)),
                        TextSpan(text: 'Vision', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w700, color: Color(0xFF4f8ef7), letterSpacing: 1)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                FadeTransition(
                  opacity: _taglineFade,
                  child: const Text('SEE  ·  CAPTURE  ·  TRANSLATE',
                    style: TextStyle(fontSize: 11, color: Color(0x80FFFFFF), letterSpacing: 3)),
                ),
                const SizedBox(height: 80),
                FadeTransition(opacity: _taglineFade, child: const _PulsingDots()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TransVisionLogo extends StatelessWidget {
  final double size;
  const TransVisionLogo({super.key, this.size = 100});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size, child: CustomPaint(painter: _LogoPainter()));
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    canvas.drawCircle(Offset(cx, cy), r,
      Paint()..color = const Color(0xFF4f8ef7).withOpacity(0.12)..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(cx, cy), r - 2,
      Paint()..color = const Color(0xFF4f8ef7).withOpacity(0.35)..style = PaintingStyle.stroke..strokeWidth = 1.5);

    final eyePath = Path()
      ..moveTo(cx - r * 0.7, cy)
      ..quadraticBezierTo(cx, cy - r * 0.45, cx + r * 0.7, cy)
      ..quadraticBezierTo(cx, cy + r * 0.45, cx - r * 0.7, cy)
      ..close();

    canvas.drawPath(eyePath, Paint()..color = const Color(0xFF4f8ef7).withOpacity(0.1)..style = PaintingStyle.fill);
    canvas.drawPath(eyePath, Paint()
      ..shader = const LinearGradient(colors: [Color(0xFF4f8ef7), Color(0xFF7c5cbf)])
          .createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke..strokeWidth = 2.0..strokeCap = StrokeCap.round);

    canvas.drawCircle(Offset(cx, cy), r * 0.32,
      Paint()..color = const Color(0xFF4f8ef7).withOpacity(0.18)..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(cx, cy), r * 0.32,
      Paint()..color = const Color(0xFF4f8ef7).withOpacity(0.55)..style = PaintingStyle.stroke..strokeWidth = 1.5);

    canvas.drawCircle(Offset(cx, cy), r * 0.18,
      Paint()..shader = RadialGradient(colors: const [Color(0xFF00d2ff), Color(0xFF4f8ef7)])
          .createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.18))
      ..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(cx, cy), r * 0.11,
      Paint()..color = const Color(0xFF1a1a2e)..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(cx - r * 0.07, cy - r * 0.07), r * 0.04,
      Paint()..color = Colors.white.withOpacity(0.6)..style = PaintingStyle.fill);

    void drawArrow(Offset from, Offset to, Color color) {
      final p = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round;
      canvas.drawLine(from, to, p);
    }

    drawArrow(Offset(cx - r * 0.72, cy - r * 0.18), Offset(cx - r * 0.48, cy - r * 0.18), const Color(0xFF4f8ef7));
    canvas.drawPath(Path()..moveTo(cx - r * 0.52, cy - r * 0.26)..lineTo(cx - r * 0.42, cy - r * 0.18)..lineTo(cx - r * 0.52, cy - r * 0.1),
      Paint()..color = const Color(0xFF4f8ef7)..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round);

    drawArrow(Offset(cx - r * 0.42, cy + r * 0.18), Offset(cx - r * 0.72, cy + r * 0.18), const Color(0xFF7c5cbf));
    canvas.drawPath(Path()..moveTo(cx - r * 0.68, cy + r * 0.1)..lineTo(cx - r * 0.78, cy + r * 0.18)..lineTo(cx - r * 0.68, cy + r * 0.26),
      Paint()..color = const Color(0xFF7c5cbf)..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round);

    drawArrow(Offset(cx + r * 0.48, cy - r * 0.18), Offset(cx + r * 0.72, cy - r * 0.18), const Color(0xFF4f8ef7));
    canvas.drawPath(Path()..moveTo(cx + r * 0.52, cy - r * 0.26)..lineTo(cx + r * 0.42, cy - r * 0.18)..lineTo(cx + r * 0.52, cy - r * 0.1),
      Paint()..color = const Color(0xFF4f8ef7)..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round);

    drawArrow(Offset(cx + r * 0.72, cy + r * 0.18), Offset(cx + r * 0.42, cy + r * 0.18), const Color(0xFF7c5cbf));
    canvas.drawPath(Path()..moveTo(cx + r * 0.68, cy + r * 0.1)..lineTo(cx + r * 0.78, cy + r * 0.18)..lineTo(cx + r * 0.68, cy + r * 0.26),
      Paint()..color = const Color(0xFF7c5cbf)..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PulsingDots extends StatefulWidget {
  const _PulsingDots();
  @override
  State<_PulsingDots> createState() => _PulsingDotsState();
}

class _PulsingDotsState extends State<_PulsingDots> with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _anims;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) => AnimationController(vsync: this, duration: const Duration(milliseconds: 600)));
    _anims = _controllers.map((c) => Tween<double>(begin: 0.3, end: 1.0).animate(CurvedAnimation(parent: c, curve: Curves.easeInOut))).toList();
    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 200), () { if (mounted) _controllers[i].repeat(reverse: true); });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) => FadeTransition(
        opacity: _anims[i],
        child: Container(
          width: 8, height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == 1 ? const Color(0xFF7c5cbf) : const Color(0xFF4f8ef7),
          ),
        ),
      )),
    );
  }
}
