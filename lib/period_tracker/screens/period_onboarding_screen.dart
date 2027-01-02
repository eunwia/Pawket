import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../period_theme.dart';

class PeriodOnboardingScreen extends StatelessWidget {
  const PeriodOnboardingScreen({
    super.key,
    required this.onStart,
    required this.onBackToHub,
  });

  final VoidCallback onStart;
  final VoidCallback onBackToHub;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PeriodColors.skyBg,
      body: Stack(
        children: [
          // Soft bottom hill & botanical daisies painted like the peg.
          Positioned.fill(
            child: CustomPaint(
              painter: _OnboardingBackdropPainter(),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 8),
                  child: Row(
                    children: [
                      // Page indicator dots + berry pill.
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: PeriodColors.ink,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: PeriodColors.ink.withValues(alpha: 0.45),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Container(
                            width: 22,
                            height: 7,
                            decoration: BoxDecoration(
                              color: PeriodColors.berryPink,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: onStart,
                        child: Container(
                          width: 74,
                          height: 74,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: PeriodColors.berryPink,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: PeriodColors.berryPink
                                    .withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Text(
                            'START',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: PeriodColors.white,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 28),
                  child: Text(
                    "Let's Track Your\nCycle Together",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 32,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: PeriodColors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Simple daily logging for periods,\nsymptoms, and moods.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 15,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: PeriodColors.ink.withValues(alpha: 0.72),
                  ),
                ),
                const Spacer(),
                // Center circular floral-drop emblem.
                Container(
                  width: 196,
                  height: 196,
                  decoration: BoxDecoration(
                    color: PeriodColors.white.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: PeriodColors.berryPink,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              PeriodColors.berryPink.withValues(alpha: 0.30),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.water_drop_rounded,
                            size: 64,
                            color: PeriodColors.white,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Cycle',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: PeriodColors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: TextButton.icon(
                    onPressed: onBackToHub,
                    style: TextButton.styleFrom(
                      backgroundColor: PeriodColors.white.withValues(alpha: 0.78),
                      foregroundColor: PeriodColors.ink,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: const Text(
                      'Back to Super App',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Rolling soft sage-green hill at the bottom, inspired by the peg.
    final hillPaint = Paint()..color = const Color(0xFFB5C48D);
    final hillPath = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.65,
        size.width * 0.68,
        size.height * 0.78,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.84,
        size.width,
        size.height * 0.80,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hillPath, hillPaint);

    // Scatter white daisies around the composition.
    _drawDaisy(canvas, Offset(size.width * 0.14, size.height * 0.50), 15);
    _drawDaisy(canvas, Offset(size.width * 0.88, size.height * 0.36), 19);
    _drawDaisy(canvas, Offset(size.width * 0.11, size.height * 0.84), 20);
    _drawDaisy(canvas, Offset(size.width * 0.82, size.height * 0.74), 16);
    _drawDaisy(canvas, Offset(size.width * 0.91, size.height * 0.86), 13);
    _drawDaisy(canvas, Offset(size.width * 0.27, size.height * 0.77), 12);
    _drawDaisy(canvas, Offset(size.width * 0.08, size.height * 0.64), 10);
  }

  void _drawDaisy(Canvas canvas, Offset center, double radius) {
    final petalPaint = Paint()..color = PeriodColors.white.withValues(alpha: 0.95);
    final centerPaint = Paint()..color = const Color(0xFFE9B96E);
    const petals = 7;
    for (var i = 0; i < petals; i++) {
      final angle = (2 * math.pi / petals) * i;
      final offset = Offset(
        center.dx + math.cos(angle) * radius * 0.62,
        center.dy + math.sin(angle) * radius * 0.62,
      );
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius * 0.85,
          height: radius * 0.48,
        ),
        petalPaint,
      );
      canvas.restore();
    }
    canvas.drawCircle(center, radius * 0.26, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
