import 'package:material_ui/material_ui.dart';
import '../../state/pawket_profile_store.dart';
import '../period_models.dart';
import '../period_store.dart';
import '../period_theme.dart';

class PeriodProfileScreen extends StatelessWidget {
  const PeriodProfileScreen({
    super.key,
    required this.store,
    this.profileStore,
    required this.onBackToHub,
  });

  final PeriodStore store;
  final PawketProfileStore? profileStore;
  final VoidCallback onBackToHub;

  @override
  Widget build(BuildContext context) {
    final ranges = store.periodRanges;
    final totalLoggedDays = store.periodDates.length;
    final displayName = profileStore?.userName ?? store.userName;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          const Text(
            'Mochi · Profile',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: PeriodColors.ink,
            ),
          ),
          const SizedBox(height: 14),

          // Read-only profile summary card (name is edited from the Pawket dashboard).
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: PeriodColors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: PeriodColors.ink.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    color: PeriodColors.berryPinkTint,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(6),
                  child: Image.asset(
                    'assets/mochi/mochi-calendar.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: PeriodColors.ink,
                        ),
                      ),
                      Text(
                        '${ranges.length} ${ranges.length == 1 ? 'cycle' : 'cycles'} · $totalLoggedDays period ${totalLoggedDays == 1 ? 'day' : 'days'} logged',
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 13,
                          color: PeriodColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Graphical period overview card.
          _CycleOverviewCard(store: store),
          const SizedBox(height: 14),

          // Cycle settings card.
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: PeriodColors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: PeriodColors.ink.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cycle Preferences',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: PeriodColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                _StepperRow(
                  label: 'Average cycle length',
                  valueText: '${store.averageCycleLength} days',
                  onMinus: () => store.setCycleSettings(
                    averageCycleLength: store.averageCycleLength - 1,
                  ),
                  onPlus: () => store.setCycleSettings(
                    averageCycleLength: store.averageCycleLength + 1,
                  ),
                ),
                const Divider(height: 24, color: PeriodColors.trackGray),
                _StepperRow(
                  label: 'Typical period length',
                  valueText: '${store.defaultPeriodLength} days',
                  onMinus: () => store.setCycleSettings(
                    defaultPeriodLength: store.defaultPeriodLength - 1,
                  ),
                  onPlus: () => store.setCycleSettings(
                    defaultPeriodLength: store.defaultPeriodLength + 1,
                  ),
                ),
                const Divider(height: 24, color: PeriodColors.trackGray),
                Material(
                  color: Colors.transparent,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Show fertility window',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: PeriodColors.ink,
                      ),
                    ),
                    subtitle: const Text(
                      'Highlight fertile days on calendar',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 12.5,
                        color: PeriodColors.mutedInk,
                      ),
                    ),
                    activeThumbColor: PeriodColors.berryPink,
                    value: store.planningPregnancy,
                    onChanged: store.setPlanningPregnancy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Back to Super App Hub button.
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onBackToHub,
              style: ElevatedButton.styleFrom(
                backgroundColor: PeriodColors.white,
                foregroundColor: PeriodColors.ink,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(
                Icons.grid_view_rounded,
                color: PeriodColors.berryPink,
              ),
              label: const Text(
                'Back to Pawket',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CycleOverviewCard extends StatelessWidget {
  const _CycleOverviewCard({required this.store});
  final PeriodStore store;

  @override
  Widget build(BuildContext context) {
    final now = PeriodStore.dateOnly(DateTime.now());
    final ranges = store.periodRanges;
    final avgPeriod = ranges.isNotEmpty
        ? (ranges.map((r) => r.lengthDays).reduce((a, b) => a + b) /
                ranges.length)
            .round()
        : store.defaultPeriodLength;
    final daysUntilNext = store.daysUntilNextPeriod(now);
    final nextText = daysUntilNext == null
        ? '--'
        : daysUntilNext > 0
            ? 'In ${daysUntilNext}d'
            : daysUntilNext == 0
                ? 'Today'
                : 'Due';

    // Build last 6 months period-day counts.
    final monthStats = <({String label, int days})>[];
    var maxDays = 5;
    for (var i = 5; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      final count = store.periodDates.where((key) {
        final d = PeriodStore.parseKey(key);
        return d.year == monthDate.year && d.month == monthDate.month;
      }).length;
      if (count > maxDays) maxDays = count;
      monthStats.add((
        label: PeriodStore.monthName(monthDate.month).substring(0, 3),
        days: count,
      ));
    }

    // Flow distribution across logged days.
    var lightCount = 0;
    var mediumCount = 0;
    var heavyCount = 0;
    for (final log in store.dayLogs.values) {
      switch (log.flow?.name) {
        case 'light':
          lightCount++;
          break;
        case 'medium':
          mediumCount++;
          break;
        case 'heavy':
          heavyCount++;
          break;
        default:
          break;
      }
    }
    final flowTotal = lightCount + mediumCount + heavyCount;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PeriodColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: PeriodColors.ink.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Period Overview',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: PeriodColors.ink,
            ),
          ),
          const SizedBox(height: 12),

          // Quick stats row.
          Row(
            children: [
              Expanded(
                child: _StatPill(
                  label: 'Avg cycle',
                  value: '${store.effectiveCycleLength}d',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatPill(
                  label: 'Avg period',
                  value: '${avgPeriod}d',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatPill(
                  label: 'Next',
                  value: nextText,
                  accent: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 6-month bar chart of logged period days.
          const Text(
            'Last 6 months (days logged)',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: PeriodColors.mutedInk,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 104,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: monthStats.map((stat) {
                final ratio = stat.days / maxDays;
                final barHeight = stat.days == 0 ? 6.0 : (ratio * 64).clamp(10.0, 64.0);
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        stat.days > 0 ? '${stat.days}' : '',
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: PeriodColors.berryPink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        width: 24,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: stat.days > 0
                              ? PeriodColors.berryPink
                              : PeriodColors.trackGray,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        stat.label,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: PeriodColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 24, color: PeriodColors.trackGray),

          // Flow breakdown bar.
          const Text(
            'Flow breakdown',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: PeriodColors.mutedInk,
            ),
          ),
          const SizedBox(height: 8),
          if (flowTotal == 0)
            const Text(
              'Log flow during check-in to see your pattern here.',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 12.5,
                color: PeriodColors.mutedInk,
              ),
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 12,
                child: Row(
                  children: [
                    if (lightCount > 0)
                      Expanded(
                        flex: lightCount,
                        child: ColoredBox(color: PeriodFlow.light.color),
                      ),
                    if (mediumCount > 0)
                      Expanded(
                        flex: mediumCount,
                        child: ColoredBox(color: PeriodFlow.medium.color),
                      ),
                    if (heavyCount > 0)
                      Expanded(
                        flex: heavyCount,
                        child: ColoredBox(color: PeriodFlow.heavy.color),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _FlowLegendDot(
                  color: PeriodFlow.light.color,
                  label: 'Light ($lightCount)',
                ),
                _FlowLegendDot(
                  color: PeriodFlow.medium.color,
                  label: 'Medium ($mediumCount)',
                ),
                _FlowLegendDot(
                  color: PeriodFlow.heavy.color,
                  label: 'Heavy ($heavyCount)',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: accent
            ? PeriodColors.berryPinkTint
            : PeriodColors.trackGray.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: accent ? PeriodColors.berryPink : PeriodColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: PeriodColors.mutedInk,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowLegendDot extends StatelessWidget {
  const _FlowLegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 12,
            color: PeriodColors.ink,
          ),
        ),
      ],
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.valueText,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final String valueText;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: PeriodColors.ink,
            ),
          ),
        ),
        _MiniIconButton(icon: Icons.remove_rounded, onTap: onMinus),
        SizedBox(
          width: 72,
          child: Text(
            valueText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: PeriodColors.berryPink,
            ),
          ),
        ),
        _MiniIconButton(icon: Icons.add_rounded, onTap: onPlus),
      ],
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: PeriodColors.berryPinkTint,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: PeriodColors.berryPink),
      ),
    );
  }
}
