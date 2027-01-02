import 'package:material_ui/material_ui.dart';
import '../state/pawket_profile_store.dart';

class SuperAppHubScreen extends StatelessWidget {
  const SuperAppHubScreen({
    super.key,
    required this.profileStore,
    required this.onOpenPawket,
    required this.onOpenPeriodTracker,
  });

  final PawketProfileStore profileStore;
  final VoidCallback onOpenPawket;
  final VoidCallback onOpenPeriodTracker;

  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(text: profileStore.userName);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFAF8F3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Your Pawket name',
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontWeight: FontWeight.w700,
            color: Color(0xFF232325),
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: 'Enter your name',
            hintStyle: const TextStyle(fontFamily: 'Fredoka'),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1D6BD1),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      await profileStore.setUserName(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: profileStore,
      builder: (context, _) {
        final name = profileStore.userName;
        return Scaffold(
          backgroundColor: const Color(0xFFFAF8F3),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Clean header with shared Pawket profile name editor.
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
                      Material(
                        color: const Color(0xFFF0EDE5),
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          onTap: () => _editName(context),
                          borderRadius: BorderRadius.circular(18),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 110),
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF232325),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.edit_rounded,
                                  size: 14,
                                  color: Color(0xFF6F6D66),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 58),
                    child: Text(
                      'Hi, $name! Choose who to visit today',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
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
                          illustration: Positioned(
                            right: 10,
                            bottom: -8,
                            child: Image.asset(
                              'assets/mochi/mochi-happy.png',
                              width: 122,
                              height: 122,
                              fit: BoxFit.contain,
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
      },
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
