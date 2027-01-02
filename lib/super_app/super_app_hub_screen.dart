import 'package:material_ui/material_ui.dart';

class SuperAppHubScreen extends StatelessWidget {
  const SuperAppHubScreen({
    super.key,
    required this.onOpenPawket,
    required this.onOpenPeriodTracker,
  });

  final VoidCallback onOpenPawket;
  final VoidCallback onOpenPeriodTracker;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F3),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Clean header matching the peg.
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0EDE5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.apps_rounded,
                      color: Color(0xFF232325),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'Pawket',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF232325),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Padding(
                padding: EdgeInsets.only(left: 58),
                child: Text(
                  'Choose who to visit today',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6F6D66),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Stacked colorful banner deck inspired by the attached peg.
              Expanded(
                child: SingleChildScrollView(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Column(
                      children: [
                        _HubCategoryCard(
                          badgeLabel: 'Luna',
                          description:
                              'Your cat for payday, budget & wishlist',
                          backgroundColor: const Color(0xFF1D6BD1),
                          pillColor: const Color(0xFF56A8FF),
                          height: 158,
                          onTap: onOpenPawket,
                          illustration: Positioned(
                            right: 10,
                            bottom: -8,
                            child: Image.asset(
                              'assets/cat-wave.png',
                              width: 122,
                              height: 122,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _HubCategoryCard(
                          badgeLabel: 'Mochi',
                          description:
                              'Your bunny for period days, symptoms & moods',
                          backgroundColor: const Color(0xFFC2186A),
                          pillColor: const Color(0xFFFF5E9C),
                          height: 158,
                          onTap: onOpenPeriodTracker,
                          illustration: const Positioned(
                            right: 8,
                            bottom: -6,
                            child: CustomPaint(
                              size: Size(124, 134),
                              painter: _MochiBunnyPainter(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _HubCategoryCard(
                          badgeLabel: 'Coming soon',
                          description:
                              'More Pawket friends will join soon',
                          backgroundColor: const Color(0xFF8C7355),
                          pillColor: const Color(0xFFC0A784),
                          height: 132,
                          onTap: null,
                          illustration: const Positioned(
                            right: -6,
                            bottom: -14,
                            child: CustomPaint(
                              size: Size(118, 118),
                              painter: _ComingSoonCharacterPainter(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HubCategoryCard extends StatelessWidget {
  const _HubCategoryCard({
    required this.badgeLabel,
    required this.description,
    required this.backgroundColor,
    required this.pillColor,
    required this.height,
    required this.illustration,
    this.onTap,
  });

  final String badgeLabel;
  final String description;
  final Color backgroundColor;
  final Color pillColor;
  final double height;
  final Widget illustration;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.white.withValues(alpha: 0.14),
        highlightColor: Colors.white.withValues(alpha: 0.08),
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // Playful illustration peeking in from the right.
              illustration,

              // Left column: pill badge + short description (never overflows).
              Positioned(
                left: 20,
                top: 22,
                right: 132,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: pillColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badgeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Text(
                        description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 13.5,
                          height: 1.32,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.94),
                        ),
                      ),
                    ),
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

/// Cute playful bunny character (Mochi) peeking up inside the period tracker card.
class _MochiBunnyPainter extends CustomPainter {
  const _MochiBunnyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final furPaint = Paint()..color = const Color(0xFFFFEEF4);
    final innerEarPaint = Paint()..color = const Color(0xFFFF7AA8);
    final blushPaint = Paint()..color = const Color(0xFFFF98BA).withValues(alpha: 0.7);
    final linePaint = Paint()
      ..color = const Color(0xFF2B2229)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Left bunny ear.
    canvas.save();
    canvas.translate(size.width * 0.36, size.height * 0.36);
    canvas.rotate(-0.18);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 24, height: 56),
      furPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 2), width: 12, height: 38),
      innerEarPaint,
    );
    canvas.restore();

    // Right bunny ear.
    canvas.save();
    canvas.translate(size.width * 0.64, size.height * 0.34);
    canvas.rotate(0.20);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 24, height: 56),
      furPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 2), width: 12, height: 38),
      innerEarPaint,
    );
    canvas.restore();

    // Round bunny head & peeking shoulders.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.50, size.height * 0.74),
        width: 92,
        height: 80,
      ),
      furPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.50, size.height * 1.04),
        width: 82,
        height: 44,
      ),
      furPaint,
    );

    // Rosy blush cheeks.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.31, size.height * 0.78),
        width: 16,
        height: 10,
      ),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.69, size.height * 0.78),
        width: 16,
        height: 10,
      ),
      blushPaint,
    );

    // Cute eyes.
    final eyePaint = Paint()..color = const Color(0xFF2B2229);
    final shinePaint = Paint()..color = Colors.white;
    final leftEye = Offset(size.width * 0.39, size.height * 0.68);
    final rightEye = Offset(size.width * 0.61, size.height * 0.68);
    canvas.drawCircle(leftEye, 4.5, eyePaint);
    canvas.drawCircle(rightEye, 4.5, eyePaint);
    canvas.drawCircle(leftEye.translate(-1.3, -1.5), 1.5, shinePaint);
    canvas.drawCircle(rightEye.translate(-1.3, -1.5), 1.5, shinePaint);

    // Tiny pink nose + w smile.
    final nose = Offset(size.width * 0.50, size.height * 0.74);
    canvas.drawOval(
      Rect.fromCenter(center: nose, width: 8, height: 5.5),
      innerEarPaint,
    );
    final mouth = Path()
      ..moveTo(size.width * 0.44, size.height * 0.80)
      ..quadraticBezierTo(
        size.width * 0.47,
        size.height * 0.84,
        size.width * 0.50,
        size.height * 0.78,
      )
      ..quadraticBezierTo(
        size.width * 0.53,
        size.height * 0.84,
        size.width * 0.56,
        size.height * 0.80,
      );
    canvas.drawPath(mouth, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Playful round peeking character for the Coming Soon card.
class _ComingSoonCharacterPainter extends CustomPainter {
  const _ComingSoonCharacterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final circlePaint = Paint()..color = const Color(0xFFC0A27A);
    final linePaint = Paint()
      ..color = const Color(0xFF23201B)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(
      Offset(size.width * 0.62, size.height * 0.56),
      52,
      circlePaint,
    );

    // Little peeking eyes rotated slightly like the peg's bottom card.
    final white = Paint()..color = Colors.white;
    final pupil = Paint()..color = const Color(0xFF23201B);
    final e1 = Offset(size.width * 0.48, size.height * 0.48);
    final e2 = Offset(size.width * 0.55, size.height * 0.60);
    canvas.drawOval(
      Rect.fromCenter(center: e1, width: 14, height: 10),
      white,
    );
    canvas.drawOval(
      Rect.fromCenter(center: e2, width: 14, height: 10),
      white,
    );
    canvas.drawCircle(e1.translate(-2, 0), 3.2, pupil);
    canvas.drawCircle(e2.translate(-2, 0), 3.2, pupil);

    final smile = Path()
      ..moveTo(size.width * 0.61, size.height * 0.45)
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.52,
        size.width * 0.65,
        size.height * 0.63,
      );
    canvas.drawPath(smile, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
