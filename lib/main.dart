import 'package:material_ui/material_ui.dart';
import 'period_tracker/period_store.dart';
import 'period_tracker/period_tracker_shell.dart';
import 'screens/app_lock_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/history_screen.dart';
import 'screens/money_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/to_buy_screen.dart';
import 'state/pawket_profile_store.dart';
import 'state/poppy_store.dart';
import 'super_app/super_app_hub_screen.dart';
import 'theme/poppy_theme.dart';
import 'widgets/poppy_widgets.dart';

enum SuperAppChoice { hub, pawket, periodTracker }

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    PoppyApp(
      store: PoppyStore(),
      periodStore: PeriodStore(),
      profileStore: PawketProfileStore(),
    ),
  );
}

class PoppyApp extends StatefulWidget {
  const PoppyApp({
    super.key,
    required this.store,
    this.periodStore,
    this.profileStore,
    this.skipSplash = false,
    this.initialApp = SuperAppChoice.hub,
  });

  final PoppyStore store;
  final PeriodStore? periodStore;
  final PawketProfileStore? profileStore;
  final bool skipSplash;
  final SuperAppChoice initialApp;

  @override
  State<PoppyApp> createState() => _PoppyAppState();
}

class _PoppyAppState extends State<PoppyApp> with WidgetsBindingObserver {
  late final PeriodStore _periodStore;
  late final PawketProfileStore _profileStore;
  late bool _showSplash;
  late bool _unlocked;
  late SuperAppChoice _activeApp;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _periodStore = widget.periodStore ?? PeriodStore();
    _profileStore = widget.profileStore ?? PawketProfileStore();
    if (!_periodStore.isLoaded) {
      _periodStore.load();
    }
    if (!_profileStore.isLoaded) {
      _profileStore.load(fallbackName: _periodStore.userName);
    }
    _showSplash = !widget.skipSplash;
    _unlocked = false;
    _activeApp = widget.initialApp;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.periodStore == null) {
      _periodStore.dispose();
    }
    if (widget.profileStore == null) {
      _profileStore.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && widget.store.isAppLockEnabled) {
      setState(() => _unlocked = false);
    }
  }

  Widget _buildActiveScreen() {
    if (_showSplash) {
      return SplashScreen(
        store: widget.store,
        onReady: () => setState(() => _showSplash = false),
      );
    }

    switch (_activeApp) {
      case SuperAppChoice.hub:
        return SuperAppHubScreen(
          profileStore: _profileStore,
          onOpenPawket: () => setState(() => _activeApp = SuperAppChoice.pawket),
          onOpenPeriodTracker: () =>
              setState(() => _activeApp = SuperAppChoice.periodTracker),
        );
      case SuperAppChoice.pawket:
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              setState(() => _activeApp = SuperAppChoice.hub);
            }
          },
          child: (widget.store.isAppLockEnabled && !_unlocked)
              ? AppLockScreen(
                  store: widget.store,
                  onUnlocked: () => setState(() => _unlocked = true),
                )
              : PoppyHomeShell(
                  store: widget.store,
                  periodStore: _periodStore,
                  profileStore: _profileStore,
                  onLockApp: () => setState(() => _unlocked = false),
                  onBackToHub: () =>
                      setState(() => _activeApp = SuperAppChoice.hub),
                ),
        );
      case SuperAppChoice.periodTracker:
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              setState(() => _activeApp = SuperAppChoice.hub);
            }
          },
          child: PeriodTrackerShell(
            store: _periodStore,
            profileStore: _profileStore,
            onBackToHub: () => setState(() => _activeApp = SuperAppChoice.hub),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pawket',
      debugShowCheckedModeBanner: false,
      theme: PoppyTheme.themeData,
      home: _buildActiveScreen(),
    );
  }
}

class PoppyHomeShell extends StatefulWidget {
  const PoppyHomeShell({
    super.key,
    required this.store,
    this.periodStore,
    this.profileStore,
    this.onLockApp,
    this.onBackToHub,
  });

  final PoppyStore store;
  final PeriodStore? periodStore;
  final PawketProfileStore? profileStore;
  final VoidCallback? onLockApp;
  final VoidCallback? onBackToHub;

  @override
  State<PoppyHomeShell> createState() => _PoppyHomeShellState();
}

class _PoppyHomeShellState extends State<PoppyHomeShell> {
  int _tabIndex = 0;
  final Set<int> _visitedTabs = {0};

  Widget _buildTab(int index) {
    if (!_visitedTabs.contains(index)) {
      return const SizedBox.shrink();
    }
    Widget content;
    switch (index) {
      case 0:
        content = ToBuyScreen(store: widget.store);
      case 1:
        content = CalendarScreen(store: widget.store);
      case 2:
        content = MoneyScreen(store: widget.store);
      case 3:
        content = HistoryScreen(store: widget.store);
      case 4:
        content = ProfileScreen(
          store: widget.store,
          periodStore: widget.periodStore,
          profileStore: widget.profileStore,
          onLockApp: widget.onLockApp,
        );
      default:
        content = const SizedBox.shrink();
    }
    return RepaintBoundary(child: content);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PoppySkyBackground(
        child: Column(
          children: [
            if (widget.onBackToHub != null)
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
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
                                color: PoppyColors.ink.withValues(alpha: 0.78),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Pawket',
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: PoppyColors.ink.withValues(alpha: 0.78),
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
                removeTop: widget.onBackToHub != null,
                child: AnimatedBuilder(
                  animation: widget.store,
                  builder: (context, _) {
                    return IndexedStack(
                      index: _tabIndex,
                      children: List.generate(5, _buildTab),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _FinchBottomBar(
        currentIndex: _tabIndex,
        onTap: (index) => setState(() {
          _tabIndex = index;
          _visitedTabs.add(index);
        }),
      ),
    );
  }
}

class _FinchBottomBar extends StatelessWidget {
  const _FinchBottomBar({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      (label: 'Buy', icon: Icons.favorite_rounded),
      (label: 'Calendar', icon: Icons.calendar_month_rounded),
      (label: 'Money', icon: Icons.account_balance_wallet_rounded),
      (label: 'History', icon: Icons.receipt_long_rounded),
      (label: 'Profile', icon: Icons.person_rounded),
    ];

    return ColoredBox(
      color: PoppyColors.navBlue,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = currentIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? PoppyColors.white.withValues(alpha: 0.25)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          item.icon,
                          size: 24,
                          color: selected
                              ? PoppyColors.yellow
                              : PoppyColors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12.5,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: PoppyColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
