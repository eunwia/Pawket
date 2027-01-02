import 'package:material_ui/material_ui.dart';
import '../period_models.dart';

/// Cute vector-drawn Mochi bunny emoticon matching each mood.
class MochiMoodBunny extends StatelessWidget {
  const MochiMoodBunny({
    super.key,
    required this.mood,
    this.size = 36,
  });

  final PeriodMood mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MochiMoodBunnyPainter(mood: mood),
      ),
    );
  }
}

class _MochiMoodBunnyPainter extends CustomPainter {
  const _MochiMoodBunnyPainter({required this.mood});
  final PeriodMood mood;

  Color get _earTint {
    switch (mood) {
      case PeriodMood.happy:
        return const Color(0xFFFFA5C0);
      case PeriodMood.calm:
        return const Color(0xFF9AD9B8);
      case PeriodMood.tired:
        return const Color(0xFFB8B0E6);
      case PeriodMood.irritable:
        return const Color(0xFFFF8A80);
      case PeriodMood.sad:
        return const Color(0xFF90CAF9);
      case PeriodMood.anxious:
        return const Color(0xFFCE93D8);
    }
  }

  Color get _headTint {
    switch (mood) {
      case PeriodMood.irritable:
        return const Color(0xFFFFECEA);
      case PeriodMood.sad:
        return const Color(0xFFF0F7FF);
      case PeriodMood.tired:
        return const Color(0xFFF5F2FC);
      default:
        return const Color(0xFFFFF8FA);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final furPaint = Paint()..color = _headTint;
    final earPaint = Paint()..color = _earTint;
    final outlinePaint = Paint()
      ..color = const Color(0xFF3A2D34)
      ..strokeWidth = s * 0.052
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dotPaint = Paint()..color = const Color(0xFF3A2D34);
    final blushPaint = Paint()..color = _earTint.withValues(alpha: 0.55);

    // Left bunny ear.
    canvas.save();
    canvas.translate(s * 0.30, s * 0.25);
    canvas.rotate(-0.18);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: s * 0.23, height: s * 0.44),
      furPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, s * 0.02),
        width: s * 0.12,
        height: s * 0.28,
      ),
      earPaint,
    );
    canvas.restore();

    // Right bunny ear.
    canvas.save();
    canvas.translate(s * 0.70, s * 0.25);
    canvas.rotate(0.18);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: s * 0.23, height: s * 0.44),
      furPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, s * 0.02),
        width: s * 0.12,
        height: s * 0.28,
      ),
      earPaint,
    );
    canvas.restore();

    // Chubby bunny head.
    final headRect = Rect.fromCenter(
      center: Offset(s * 0.50, s * 0.63),
      width: s * 0.80,
      height: s * 0.64,
    );
    canvas.drawOval(headRect, furPaint);
    canvas.drawOval(
      headRect,
      Paint()
        ..color = const Color(0xFF3A2D34).withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.032,
    );

    // Rosy cheeks.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.26, s * 0.68),
        width: s * 0.15,
        height: s * 0.09,
      ),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.74, s * 0.68),
        width: s * 0.15,
        height: s * 0.09,
      ),
      blushPaint,
    );

    // Eyes & expression per mood.
    final lx = s * 0.36;
    final rx = s * 0.64;
    final ey = s * 0.59;

    switch (mood) {
      case PeriodMood.happy:
        canvas.drawCircle(Offset(lx, ey), s * 0.055, dotPaint);
        canvas.drawCircle(Offset(rx, ey), s * 0.055, dotPaint);
        // Wide joyful smile.
        final smile = Path()
          ..moveTo(s * 0.40, s * 0.70)
          ..quadraticBezierTo(s * 0.50, s * 0.84, s * 0.60, s * 0.70)
          ..close();
        canvas.drawPath(smile, dotPaint);
        break;

      case PeriodMood.calm:
        // Soft curved closed eyes + gentle smile.
        canvas.drawArc(
          Rect.fromCenter(center: Offset(lx, ey), width: s * 0.13, height: s * 0.09),
          0.2,
          2.74,
          false,
          outlinePaint,
        );
        canvas.drawArc(
          Rect.fromCenter(center: Offset(rx, ey), width: s * 0.13, height: s * 0.09),
          0.2,
          2.74,
          false,
          outlinePaint,
        );
        final smile = Path()
          ..moveTo(s * 0.43, s * 0.71)
          ..quadraticBezierTo(s * 0.50, s * 0.78, s * 0.57, s * 0.71);
        canvas.drawPath(smile, outlinePaint);
        break;

      case PeriodMood.tired:
        // Sleepy flat eyes + neutral line mouth.
        canvas.drawLine(
          Offset(lx - s * 0.06, ey),
          Offset(lx + s * 0.06, ey),
          outlinePaint,
        );
        canvas.drawLine(
          Offset(rx - s * 0.06, ey),
          Offset(rx + s * 0.06, ey),
          outlinePaint,
        );
        canvas.drawLine(
          Offset(s * 0.44, s * 0.73),
          Offset(s * 0.56, s * 0.73),
          outlinePaint,
        );
        break;

      case PeriodMood.irritable:
        // Angled eyebrows + grumpy frown.
        canvas.drawLine(
          Offset(lx - s * 0.06, ey - s * 0.08),
          Offset(lx + s * 0.06, ey - s * 0.02),
          outlinePaint,
        );
        canvas.drawLine(
          Offset(rx + s * 0.06, ey - s * 0.08),
          Offset(rx - s * 0.06, ey - s * 0.02),
          outlinePaint,
        );
        canvas.drawCircle(Offset(lx, ey + s * 0.03), s * 0.048, dotPaint);
        canvas.drawCircle(Offset(rx, ey + s * 0.03), s * 0.048, dotPaint);
        final frown = Path()
          ..moveTo(s * 0.42, s * 0.77)
          ..quadraticBezierTo(s * 0.50, s * 0.68, s * 0.58, s * 0.77);
        canvas.drawPath(frown, outlinePaint);
        break;

      case PeriodMood.sad:
        canvas.drawCircle(Offset(lx, ey), s * 0.05, dotPaint);
        canvas.drawCircle(Offset(rx, ey), s * 0.05, dotPaint);
        // Tiny teardrop under right eye.
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(rx + s * 0.06, ey + s * 0.11),
            width: s * 0.06,
            height: s * 0.10,
          ),
          Paint()..color = const Color(0xFF4FC3F7),
        );
        final frown = Path()
          ..moveTo(s * 0.42, s * 0.77)
          ..quadraticBezierTo(s * 0.50, s * 0.69, s * 0.58, s * 0.77);
        canvas.drawPath(frown, outlinePaint);
        break;

      case PeriodMood.anxious:
        canvas.drawCircle(Offset(lx, ey), s * 0.052, dotPaint);
        canvas.drawCircle(Offset(rx, ey), s * 0.052, dotPaint);
        // Wavy worried mouth.
        final wavy = Path()
          ..moveTo(s * 0.40, s * 0.74)
          ..quadraticBezierTo(s * 0.45, s * 0.69, s * 0.50, s * 0.74)
          ..quadraticBezierTo(s * 0.55, s * 0.79, s * 0.60, s * 0.74);
        canvas.drawPath(wavy, outlinePaint);
        // Little sweat drop on top right.
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(s * 0.80, s * 0.48),
            width: s * 0.065,
            height: s * 0.10,
          ),
          Paint()..color = const Color(0xFF64B5F6),
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _MochiMoodBunnyPainter oldDelegate) =>
      oldDelegate.mood != mood;
}
