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
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pawket',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                height: 1.1,
                                color: Color(0xFF232325),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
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
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Material(
                        color: const Color(0xFFF0EDE5),
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: () => _editName(context),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 108),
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
                                const SizedBox(width: 6),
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
              const SizedBox(height: 22),

              // Stacked colorful banner deck.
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
                          height: 184,
                          onTap: onOpenPawket,
                          illustration: Positioned(
                            right: 4,
                            bottom: -30,
                            child: Image.asset(
                              'assets/pawket-dashboard/luna-peeking.png',
                              width: 176,
                              height: 234,
                              fit: BoxFit.contain,
                              alignment: Alignment.bottomRight,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _HubCategoryCard(
                          badgeLabel: 'Mochi',
                          description:
                              'Your bunny for period days, symptoms & moods',
                          backgroundColor: const Color(0xFFC2186A),
                          pillColor: const Color(0xFFFF5E9C),
                          height: 184,
                          onTap: onOpenPeriodTracker,
                          illustration: Positioned(
                            right: 4,
                            bottom: -30,
                            child: Image.asset(
                              'assets/pawket-dashboard/mochi-peeking.png',
                              width: 176,
                              height: 234,
                              fit: BoxFit.contain,
                              alignment: Alignment.bottomRight,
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
                left: 22,
                top: 24,
                right: 164,
                bottom: 20,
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
                    if (onTap != null)
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.24),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 19,
                          color: Colors.white,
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
