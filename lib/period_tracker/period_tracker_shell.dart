import 'package:material_ui/material_ui.dart';
import '../state/pawket_profile_store.dart';
import 'period_store.dart';
import 'period_theme.dart';
import 'screens/period_calendar_screen.dart';
import 'screens/period_home_screen.dart';
import 'screens/period_onboarding_screen.dart';
import 'screens/period_profile_screen.dart';

class PeriodTrackerShell extends StatefulWidget {
  const PeriodTrackerShell({
    super.key,
    required this.store,
    this.profileStore,
    required this.onBackToHub,
  });

  final PeriodStore store;
  final PawketProfileStore? profileStore;
  final VoidCallback onBackToHub;

  @override
  State<PeriodTrackerShell> createState() => _PeriodTrackerShellState();
}

class _PeriodTrackerShellState extends State<PeriodTrackerShell> {
  // 0 = Calendar, 1 = Home (default), 2 = Profile
  int _tabIndex = 1;
  bool _calendarEditMode = false;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = PeriodStore.dateOnly(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        if (!widget.store.hasSeenOnboarding) {
          return PeriodOnboardingScreen(
            onStart: widget.store.completeOnboarding,
            onBackToHub: widget.onBackToHub,
          );
        }

        return Scaffold(
          backgroundColor: PeriodColors.skyBg,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  PeriodColors.skyBgTop,
                  PeriodColors.skyBg,
                  PeriodColors.skyBgBottom,
                ],
              ),
            ),
            child: Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: widget.onBackToHub,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 14,
                                  color: PeriodColors.ink.withValues(alpha: 0.76),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Pawket',
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: PeriodColors.ink.withValues(alpha: 0.76),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: IndexedStack(
                      index: _tabIndex,
                      children: [
                        PeriodCalendarScreen(
                          store: widget.store,
                          selectedDate: _selectedDate,
                          initialEditMode: _calendarEditMode,
                          onSelectDate: (d) =>
                              setState(() => _selectedDate = d),
                          onClose: () => setState(() {
                            _tabIndex = 1;
                            _calendarEditMode = false;
                          }),
                        ),
                        PeriodHomeScreen(
                          store: widget.store,
                          selectedDate: _selectedDate,
                          onSelectDate: (d) =>
                              setState(() => _selectedDate = d),
                          onOpenCalendarEdit: () => setState(() {
                            _calendarEditMode = true;
                            _tabIndex = 0;
                          }),
                          onBackToHub: widget.onBackToHub,
                        ),
                        PeriodProfileScreen(
                          store: widget.store,
                          profileStore: widget.profileStore,
                          onBackToHub: widget.onBackToHub,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _PeriodBottomNav(
            currentIndex: _tabIndex,
            onTap: (index) => setState(() {
              _tabIndex = index;
              if (index != 0) _calendarEditMode = false;
            }),
          ),
        );
      },
    );
  }
}

class _PeriodBottomNav extends StatelessWidget {
  const _PeriodBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: PeriodColors.white,
        boxShadow: [
          BoxShadow(
            color: PeriodColors.ink.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              // Calendar tab.
              Expanded(
                child: _NavTabButton(
                  icon: Icons.calendar_month_rounded,
                  label: 'Calendar',
                  selected: currentIndex == 0,
                  onTap: () => onTap(0),
                ),
              ),
              // Center raised circular drop Home button matching the peg.
              Expanded(
                child: GestureDetector(
                  onTap: () => onTap(1),
                  behavior: HitTestBehavior.opaque,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: -18,
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: PeriodColors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: PeriodColors.ink.withValues(alpha: 0.08),
                                blurRadius: 10,
                                offset: const Offset(0, -2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(5),
                          child: Container(
                            decoration: BoxDecoration(
                              color: currentIndex == 1
                                  ? PeriodColors.berryPink
                                  : PeriodColors.berryPinkSoft,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.water_drop_rounded,
                              size: 26,
                              color: currentIndex == 1
                                  ? PeriodColors.white
                                  : PeriodColors.berryPink,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        child: Text(
                          'Home',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 11.5,
                            fontWeight: currentIndex == 1
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: currentIndex == 1
                                ? PeriodColors.berryPink
                                : PeriodColors.mutedInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Profile tab.
              Expanded(
                child: _NavTabButton(
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  selected: currentIndex == 2,
                  onTap: () => onTap(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? PeriodColors.berryPink : PeriodColors.ink;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 24,
            color: selected ? color : color.withValues(alpha: 0.72),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? color : PeriodColors.mutedInk,
            ),
          ),
        ],
      ),
    );
  }
}
