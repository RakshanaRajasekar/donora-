import 'package:material_ui/material_ui.dart';

/// Custom vector emblem for **Donate Connect** — cupped giving arcs with
/// linked donor/cause nodes cradling a glowing heart inside a rounded badge.
class DonateConnectLogo extends StatelessWidget {
  const DonateConnectLogo({
    super.key,
    this.size = 120,
    this.showGlow = true,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(size * 0.28);

    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF14A085),
              Color(0xFF0E7C66),
              Color(0xFF0C5260),
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.38),
            width: (size * 0.018).clamp(1.2, 2.6),
          ),
          boxShadow: showGlow
              ? [
                  BoxShadow(
                    color: const Color(0xFF28D5B3).withValues(alpha: 0.34),
                    blurRadius: size * 0.28,
                    spreadRadius: size * 0.02,
                    offset: Offset(0, size * 0.08),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.24),
                    blurRadius: size * 0.16,
                    offset: Offset(0, size * 0.06),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: CustomPaint(
            size: Size.square(size),
            painter: const _DonateConnectLogoPainter(),
          ),
        ),
      ),
    );
  }
}

class _DonateConnectLogoPainter extends CustomPainter {
  const _DonateConnectLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft internal top-left sheen for depth.
    final sheenPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.55, -0.7),
        radius: 0.95,
        colors: [
          Colors.white.withValues(alpha: 0.28),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), sheenPaint);

    // Subtle circular ring linking donor and recipient sides.
    final linkRingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawCircle(Offset(w * 0.5, h * 0.49), w * 0.34, linkRingPaint);

    // Left cupped giving hand / connection arc.
    final arcStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w * 0.072
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFD5F7EE),
        ],
      ).createShader(Rect.fromLTWH(w * 0.14, h * 0.3, w * 0.72, h * 0.55));

    final leftArc = Path()
      ..moveTo(w * 0.22, h * 0.47)
      ..cubicTo(
        w * 0.20,
        h * 0.66,
        w * 0.33,
        h * 0.78,
        w * 0.50,
        h * 0.78,
      );
    canvas.drawPath(leftArc, arcStroke);

    // Right cupped giving hand / connection arc.
    final rightArc = Path()
      ..moveTo(w * 0.78, h * 0.47)
      ..cubicTo(
        w * 0.80,
        h * 0.66,
        w * 0.67,
        h * 0.78,
        w * 0.50,
        h * 0.78,
      );
    canvas.drawPath(rightArc, arcStroke);

    // Inner interlocking accent arc (warm gold ribbon).
    final ribbonPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.032
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFFD996),
          Color(0xFFFFFFFF),
          Color(0xFFFFD996),
        ],
      ).createShader(Rect.fromLTWH(w * 0.25, h * 0.6, w * 0.5, h * 0.22));
    final ribbonPath = Path()
      ..moveTo(w * 0.30, h * 0.68)
      ..quadraticBezierTo(w * 0.50, h * 0.85, w * 0.70, h * 0.68);
    canvas.drawPath(ribbonPath, ribbonPaint);

    // Left & right connection nodes symbolizing Donor <-> Cause link.
    final nodeFill = Paint()..color = const Color(0xFFFFE1A8);
    final nodeBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..color = Colors.white;
    final leftNode = Offset(w * 0.22, h * 0.44);
    final rightNode = Offset(w * 0.78, h * 0.44);
    canvas.drawCircle(leftNode, w * 0.056, nodeFill);
    canvas.drawCircle(leftNode, w * 0.056, nodeBorder);
    canvas.drawCircle(rightNode, w * 0.056, nodeFill);
    canvas.drawCircle(rightNode, w * 0.056, nodeBorder);

    // Center glowing heart cradled by the connected arcs.
    final heartRect = Rect.fromLTWH(w * 0.31, h * 0.30, w * 0.38, h * 0.34);
    final heartPath = _buildHeartPath(heartRect);

    final heartGlow = Paint()
      ..color = const Color(0xFFFF9A5A).withValues(alpha: 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.05);
    canvas.drawPath(heartPath, heartGlow);

    final heartPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFCF86),
          Color(0xFFFF9254),
          Color(0xFFE95C5C),
        ],
      ).createShader(heartRect);
    canvas.drawPath(heartPath, heartPaint);

    // Subtle specular highlight inside the heart.
    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.026
      ..color = Colors.white.withValues(alpha: 0.52);
    final highlight = Path()
      ..moveTo(w * 0.37, h * 0.41)
      ..quadraticBezierTo(w * 0.39, h * 0.35, w * 0.44, h * 0.36);
    canvas.drawPath(highlight, highlightPaint);

    // Rising impact sparkles above the heart.
    final sparklePaint = Paint()..color = const Color(0xFFFFEAC2);
    canvas.drawCircle(Offset(w * 0.50, h * 0.21), w * 0.024, sparklePaint);
    canvas.drawCircle(
      Offset(w * 0.39, h * 0.24),
      w * 0.015,
      Paint()..color = Colors.white.withValues(alpha: 0.78),
    );
    canvas.drawCircle(
      Offset(w * 0.61, h * 0.24),
      w * 0.015,
      Paint()..color = Colors.white.withValues(alpha: 0.78),
    );
  }

  Path _buildHeartPath(Rect rect) {
    final cx = rect.center.dx;
    final topY = rect.top + rect.height * 0.24;
    final bottomY = rect.bottom;
    return Path()
      ..moveTo(cx, bottomY)
      ..cubicTo(
        rect.left - rect.width * 0.08,
        rect.top + rect.height * 0.56,
        rect.left + rect.width * 0.06,
        rect.top - rect.height * 0.02,
        cx,
        topY,
      )
      ..cubicTo(
        rect.right - rect.width * 0.06,
        rect.top - rect.height * 0.02,
        rect.right + rect.width * 0.08,
        rect.top + rect.height * 0.56,
        cx,
        bottomY,
      )
      ..close();
  }

  @override
  bool shouldRepaint(covariant _DonateConnectLogoPainter oldDelegate) => false;
}
