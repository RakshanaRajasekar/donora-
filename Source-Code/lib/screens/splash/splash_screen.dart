import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../widgets/donate_connect_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.isReady = false,
    this.onFinished,
    this.displayDuration = const Duration(milliseconds: 2200),
  });

  /// True once local app data initialization has completed.
  final bool isReady;

  /// Called once both [displayDuration] has elapsed and [isReady] is true.
  final VoidCallback? onFinished;

  /// Minimum time to showcase the splash animation on launch.
  final Duration displayDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _ambientController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _progress;

  Timer? _minDurationTimer;
  bool _minTimeElapsed = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _logoScale = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.58, curve: Curves.easeOutBack),
    );
    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOut),
    );
    _textFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.32, 0.85, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.24),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.32, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _progress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.18, 1.0, curve: Curves.easeInOut),
    );

    _introController.forward();
    if (widget.onFinished != null) {
      _minDurationTimer = Timer(widget.displayDuration, () {
        _minTimeElapsed = true;
        _tryFinish();
      });
    }
  }

  @override
  void didUpdateWidget(covariant SplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isReady && !oldWidget.isReady) {
      _tryFinish();
    }
  }

  void _tryFinish() {
    if (_finished || !mounted) return;
    if (_minTimeElapsed && widget.isReady && widget.onFinished != null) {
      _finished = true;
      widget.onFinished!();
    }
  }

  @override
  void dispose() {
    _minDurationTimer?.cancel();
    _introController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Donation-themed multi-layer animated background.
          AnimatedBuilder(
            animation: _ambientController,
            builder: (context, _) {
              return CustomPaint(
                painter: _DonationBackgroundPainter(
                  phase: _ambientController.value,
                ),
              );
            },
          ),

          // Centered brand composition.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                children: [
                  const Spacer(flex: 3),

                  // Donate Connect logo emblem with subtle breathing pulse.
                  AnimatedBuilder(
                    animation: Listenable.merge([_introController, _ambientController]),
                    builder: (context, child) {
                      final pulse = 1.0 +
                          math.sin(_ambientController.value * math.pi * 2) * 0.022;
                      return Opacity(
                        opacity: _logoFade.value,
                        child: Transform.scale(
                          scale: _logoScale.value * pulse,
                          child: child,
                        ),
                      );
                    },
                    child: const DonateConnectLogo(
                      size: 132,
                      showGlow: true,
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Brand pill + App name + Tagline.
                  FadeTransition(
                    opacity: _textFade,
                    child: SlideTransition(
                      position: _textSlide,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.24),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFFCF86),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'DONATE CONNECT',
                                  style: TextStyle(
                                    color: Color(0xFFFFEAC2),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            DonoraConstants.appName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 44,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.0,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            DonoraConstants.appTagline,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.84),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Bottom loading progress bar + trust badges.
                  FadeTransition(
                    opacity: _textFade,
                    child: Column(
                      children: [
                        SizedBox(
                          width: 168,
                          child: AnimatedBuilder(
                            animation: _progress,
                            builder: (context, _) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: _progress.value,
                                  minHeight: 4,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.18),
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    Color(0xFFFFD58A),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 14,
                          runSpacing: 6,
                          children: const [
                            _TrustTag(
                              icon: Icons.verified_outlined,
                              label: 'Verified Receipts',
                            ),
                            _TrustTag(
                              icon: Icons.favorite_border,
                              label: 'Impact Tracking',
                            ),
                            _TrustTag(
                              icon: Icons.offline_pin_outlined,
                              label: 'Offline Ready',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustTag extends StatelessWidget {
  const _TrustTag({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 13.5,
          color: const Color(0xFFFFE1A8).withValues(alpha: 0.9),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _DonationBackgroundPainter extends CustomPainter {
  const _DonationBackgroundPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);

    // 1. Rich emerald-to-deep-slate donation gradient.
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF063631),
          Color(0xFF0B6859),
          Color(0xFF0F5C69),
          Color(0xFF0B2F3F),
        ],
        stops: [0.0, 0.42, 0.72, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // 2. Warm halo behind the Donate Connect emblem.
    final haloCenter = Offset(w * 0.5, h * 0.39);
    final haloRadius = math.max(w, h) * 0.42;
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF2ED9B4).withValues(alpha: 0.24),
          const Color(0xFFFFC978).withValues(alpha: 0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: haloCenter, radius: haloRadius));
    canvas.drawCircle(haloCenter, haloRadius, haloPaint);

    // 3. Soft warm corner ambient glow.
    final topRightGlow = Offset(w * 0.88, h * 0.14);
    canvas.drawCircle(
      topRightGlow,
      w * 0.45,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFB866).withValues(alpha: 0.14),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: topRightGlow, radius: w * 0.45)),
    );

    // 4. Concentric giving ripple rings radiating outward from the logo.
    for (var i = 0; i < 3; i++) {
      final t = (phase + i / 3) % 1.0;
      final radius = w * 0.22 + t * w * 0.55;
      final opacity = (1.0 - t) * 0.16;
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(haloCenter, radius, ringPaint);
    }

    // 5. Delicate floating donation-themed hearts & connection sparkles.
    final heartSpecs = <({double x, double y, double size, double alpha, double speed})>[
      (x: 0.14, y: 0.22, size: 22, alpha: 0.13, speed: 1.0),
      (x: 0.86, y: 0.26, size: 18, alpha: 0.14, speed: 1.3),
      (x: 0.11, y: 0.56, size: 26, alpha: 0.10, speed: 0.9),
      (x: 0.88, y: 0.58, size: 24, alpha: 0.11, speed: 1.1),
      (x: 0.25, y: 0.72, size: 16, alpha: 0.12, speed: 1.4),
      (x: 0.76, y: 0.74, size: 19, alpha: 0.11, speed: 1.0),
    ];

    for (var i = 0; i < heartSpecs.length; i++) {
      final spec = heartSpecs[i];
      final drift = math.sin((phase * math.pi * 2 * spec.speed) + i) * 10;
      final center = Offset(w * spec.x, h * spec.y + drift);
      _drawFloatingHeart(
        canvas,
        center,
        spec.size,
        (i.isEven ? const Color(0xFFFFE1A8) : Colors.white)
            .withValues(alpha: spec.alpha),
      );
    }

    // Subtle connected constellation dots (community network).
    final nodes = <Offset>[
      Offset(w * 0.14, h * 0.16),
      Offset(w * 0.30, h * 0.12),
      Offset(w * 0.72, h * 0.13),
      Offset(w * 0.87, h * 0.19),
    ];
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;
    canvas.drawLine(nodes[0], nodes[1], linePaint);
    canvas.drawLine(nodes[2], nodes[3], linePaint);
    final dotPaint = Paint()..color = const Color(0xFFFFE1A8).withValues(alpha: 0.28);
    for (final node in nodes) {
      canvas.drawCircle(node, 3.0, dotPaint);
    }

    // 6. Layered translucent waves along the bottom representing warmth & unity.
    final wave1 = Path()
      ..moveTo(0, h * 0.82)
      ..cubicTo(
        w * 0.28,
        h * 0.76 + math.sin(phase * math.pi * 2) * 8,
        w * 0.68,
        h * 0.88 - math.sin(phase * math.pi * 2) * 8,
        w,
        h * 0.81,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      wave1,
      Paint()..color = Colors.white.withValues(alpha: 0.055),
    );

    final wave2 = Path()
      ..moveTo(0, h * 0.89)
      ..cubicTo(
        w * 0.35,
        h * 0.94 - math.cos(phase * math.pi * 2) * 6,
        w * 0.72,
        h * 0.83 + math.cos(phase * math.pi * 2) * 6,
        w,
        h * 0.88,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      wave2,
      Paint()..color = const Color(0xFF042225).withValues(alpha: 0.30),
    );
  }

  void _drawFloatingHeart(
    Canvas canvas,
    Offset center,
    double size,
    Color color,
  ) {
    final rect = Rect.fromCenter(center: center, width: size, height: size * 0.9);
    final cx = rect.center.dx;
    final path = Path()
      ..moveTo(cx, rect.bottom)
      ..cubicTo(
        rect.left - rect.width * 0.08,
        rect.top + rect.height * 0.56,
        rect.left + rect.width * 0.06,
        rect.top - rect.height * 0.02,
        cx,
        rect.top + rect.height * 0.24,
      )
      ..cubicTo(
        rect.right - rect.width * 0.06,
        rect.top - rect.height * 0.02,
        rect.right + rect.width * 0.08,
        rect.top + rect.height * 0.56,
        cx,
        rect.bottom,
      )
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _DonationBackgroundPainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}
