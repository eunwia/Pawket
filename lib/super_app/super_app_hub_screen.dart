import 'package:material_ui/material_ui.dart';
import '../period_tracker/period_theme.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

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
      body: PoppySkyBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: PoppyColors.white.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.apps_rounded,
                        color: PoppyColors.navBlue,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pawket Hub',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: PoppyColors.ink,
                          ),
                        ),
                        Text(
                          'Choose an app to open',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: PoppyColors.mutedInk,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Text(
                  'Where would you\nlike to go today?',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 28,
                    height: 1.18,
                    fontWeight: FontWeight.w700,
                    color: PoppyColors.white,
                  ),
                ),
                const SizedBox(height: 26),
                _AppChoiceCard(
                  title: 'Pawket',
                  subtitle: 'Budget, wishlist, payday & daily tracker',
                  tag: 'Finance',
                  accentColor: PoppyColors.navBlue,
                  softBg: PoppyColors.inputBg,
                  leading: Image.asset(
                    'assets/pawket-logo.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
                  onTap: onOpenPawket,
                ),
                const SizedBox(height: 16),
                _AppChoiceCard(
                  title: 'Period Tracker',
                  subtitle: 'Log your period days, symptoms & moods',
                  tag: 'Cycle',
                  accentColor: PeriodColors.berryPink,
                  softBg: PeriodColors.berryPinkTint,
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: PeriodColors.berryPink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: PeriodColors.white,
                      size: 28,
                    ),
                  ),
                  onTap: onOpenPeriodTracker,
                ),
                const Spacer(),
                Center(
                  child: Text(
                    'More mini-apps coming soon ✨',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: PoppyColors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppChoiceCard extends StatelessWidget {
  const _AppChoiceCard({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.accentColor,
    required this.softBg,
    required this.leading,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String tag;
  final Color accentColor;
  final Color softBg;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: PoppyColors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: PoppyColors.ink.withValues(alpha: 0.10),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: softBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: leading,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: PoppyColors.ink,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: softBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 13.5,
                        color: PoppyColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: PoppyColors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
