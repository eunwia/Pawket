import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../period_models.dart';
import '../period_store.dart';
import '../period_theme.dart';
import '../widgets/mochi_mood_bunny.dart';

class PeriodHomeScreen extends StatefulWidget {
  const PeriodHomeScreen({
    super.key,
    required this.store,
    required this.selectedDate,
    required this.onSelectDate,
    required this.onOpenCalendarEdit,
    required this.onBackToHub,
  });

  final PeriodStore store;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onOpenCalendarEdit;
  final VoidCallback onBackToHub;

  @override
  State<PeriodHomeScreen> createState() => _PeriodHomeScreenState();
}

class _PeriodHomeScreenState extends State<PeriodHomeScreen> {
  static const _shortWeekdays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  List<DateTime> _weekAround(DateTime date) {
    final normalized = PeriodStore.dateOnly(date);
    final mondayOffset = normalized.weekday - DateTime.monday;
    final monday = normalized.subtract(Duration(days: mondayOffset));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  void _showNotificationsSheet() {
    final store = widget.store;
    final today = PeriodStore.dateOnly(DateTime.now());
    final daysUntil = store.daysUntilNextPeriod(today);
    final nextDate = store.nextPredictedPeriodStart;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: PeriodColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Cycle Updates',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: PeriodColors.ink,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: PeriodColors.berryPinkTint,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: PeriodColors.berryPink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.water_drop_rounded,
                        color: PeriodColors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        daysUntil == null
                            ? 'Log your first period day to start cycle predictions.'
                            : daysUntil > 0
                                ? 'Next predicted period in $daysUntil ${daysUntil == 1 ? 'day' : 'days'} (${PeriodStore.monthName(nextDate!.month)} ${nextDate.day}).'
                                : daysUntil == 0
                                    ? 'Your predicted period starts today.'
                                    : 'Predicted period was ${-daysUntil} ${-daysUntil == 1 ? 'day' : 'days'} ago.',
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: PeriodColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onBackToHub();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PeriodColors.ink,
                    side: const BorderSide(color: PeriodColors.trackGray),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.grid_view_rounded, size: 18),
                  label: const Text(
                    'Back to Pawket',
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
      ),
    );
  }

  void _showEditPeriodSheet() {
    final store = widget.store;
    final date = PeriodStore.dateOnly(widget.selectedDate);
    final isLogged = store.isPeriodDay(date);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: PeriodColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${PeriodStore.monthName(date.month)} ${date.day}',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: PeriodColors.ink,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                isLogged
                    ? 'This day is logged as a period day.'
                    : 'Log this date as a period day or pick multiple dates on the calendar.',
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  color: PeriodColors.mutedInk,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await store.togglePeriodDate(date);
                    if (context.mounted) Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isLogged
                        ? PeriodColors.lavenderSoft
                        : PeriodColors.berryPink,
                    foregroundColor:
                        isLogged ? PeriodColors.ink : PeriodColors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: Icon(
                    isLogged
                        ? Icons.remove_circle_outline_rounded
                        : Icons.water_drop_rounded,
                  ),
                  label: Text(
                    isLogged
                        ? 'Remove period log for this day'
                        : 'Log this day as period',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await store.startPeriodOn(date);
                    if (context.mounted) Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PeriodColors.berryPink,
                    side: const BorderSide(color: PeriodColors.berryPinkSoft),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: const Icon(Icons.date_range_rounded),
                  label: Text(
                    'Start ${store.defaultPeriodLength}-day period from here',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onOpenCalendarEdit();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: PeriodColors.ink,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.calendar_month_rounded, size: 19),
                  label: const Text(
                    'Open Calendar to edit dates',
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
      ),
    );
  }

  /// Unified daily check-in: asks for flow (light pink, medium pink, heavy red),
  /// mood emoji ("How do you feel?"), symptoms, and optional note.
  void _showCheckInSheet() {
    final store = widget.store;
    final date = PeriodStore.dateOnly(widget.selectedDate);
    final existing = store.logForDate(date);
    PeriodFlow? selectedFlow = existing.flow;
    PeriodMood? selectedMood = existing.mood;
    final selectedSymptoms = existing.symptoms.toSet();
    final noteController = TextEditingController(text: existing.note);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PeriodColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'How do you feel?',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: PeriodColors.ink,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),

                            // Flow intensity: Light (soft pink), Medium (pink), Heavy (red).
                            const Text(
                              'Flow',
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: PeriodColors.mutedInk,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: PeriodFlow.values.map((flow) {
                                final active = selectedFlow == flow;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: ChoiceChip(
                                      label: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            flow.icon,
                                            size: 16,
                                            color: active
                                                ? PeriodColors.white
                                                : flow.color,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(flow.label),
                                        ],
                                      ),
                                      selected: active,
                                      selectedColor: flow.color,
                                      backgroundColor: flow.softBg,
                                      labelStyle: TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: active
                                            ? PeriodColors.white
                                            : flow.color,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        side: BorderSide.none,
                                      ),
                                      showCheckmark: false,
                                      onSelected: (val) => setModalState(
                                        () => selectedFlow = val ? flow : null,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),

                            // Mood selector with emojis.
                            const Text(
                              'Mood',
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: PeriodColors.mutedInk,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: PeriodMood.values.map((mood) {
                                final active = selectedMood == mood;
                                return GestureDetector(
                                  onTap: () => setModalState(() {
                                    selectedMood = active ? null : mood;
                                  }),
                                  child: Container(
                                    width: 96,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? mood.color.withValues(alpha: 0.22)
                                          : PeriodColors.trackGray
                                              .withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: active
                                            ? mood.color
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        MochiMoodBunny(
                                          mood: mood,
                                          size: 36,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          mood.label,
                                          style: const TextStyle(
                                            fontFamily: 'Fredoka',
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: PeriodColors.ink,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),

                            // Symptoms.
                            const Text(
                              'Symptoms',
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: PeriodColors.mutedInk,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: PeriodSymptom.values.map((symptom) {
                                final active =
                                    selectedSymptoms.contains(symptom);
                                return FilterChip(
                                  avatar: Icon(
                                    symptom.icon,
                                    size: 16,
                                    color: active
                                        ? PeriodColors.white
                                        : PeriodColors.lavender,
                                  ),
                                  label: Text(symptom.label),
                                  selected: active,
                                  selectedColor: PeriodColors.lavender,
                                  backgroundColor: PeriodColors.lavenderSoft,
                                  showCheckmark: false,
                                  labelStyle: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: active
                                        ? PeriodColors.white
                                        : PeriodColors.ink,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide.none,
                                  ),
                                  onSelected: (val) => setModalState(() {
                                    if (val) {
                                      selectedSymptoms.add(symptom);
                                    } else {
                                      selectedSymptoms.remove(symptom);
                                    }
                                  }),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),

                            TextField(
                              controller: noteController,
                              maxLines: 2,
                              decoration: InputDecoration(
                                hintText: 'Add a quick note (optional)...',
                                hintStyle: const TextStyle(
                                  fontFamily: 'Fredoka',
                                  color: PeriodColors.mutedInk,
                                ),
                                filled: true,
                                fillColor: PeriodColors.trackGray
                                    .withValues(alpha: 0.45),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          await store.saveDayLog(
                            date,
                            existing.copyWith(
                              flow: selectedFlow,
                              clearFlow: selectedFlow == null,
                              mood: selectedMood,
                              clearMood: selectedMood == null,
                              symptoms: selectedSymptoms.toList(),
                              note: noteController.text.trim(),
                            ),
                          );
                          if (context.mounted) Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: PeriodColors.berryPink,
                          foregroundColor: PeriodColors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Save check-in',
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
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final selected = PeriodStore.dateOnly(widget.selectedDate);
    final today = PeriodStore.dateOnly(DateTime.now());
    final isTodaySelected =
        PeriodStore.dateKey(selected) == PeriodStore.dateKey(today);
    final weekDays = _weekAround(selected);
    final cycleDay = store.cycleDayFor(selected);
    final periodDayNum = store.periodDayNumberFor(selected);
    final cycleLen = store.effectiveCycleLength;
    final dayLog = store.logForDate(selected);
    final daysUntilNext = store.daysUntilNextPeriod(selected);
    final nextDate = store.nextPredictedPeriodStart;
    final isLogged = store.isPeriodDay(selected);

    final circleTitle = periodDayNum != null
        ? 'Day $periodDayNum'
        : cycleDay != null
            ? 'Day $cycleDay'
            : 'Day --';
    final circleSubtitle = periodDayNum != null
        ? 'Cycle lasted $cycleLen days'
        : daysUntilNext != null && daysUntilNext > 0
            ? 'Next period in $daysUntilNext d'
            : 'Cycle lasted $cycleLen days';
    final progress = cycleDay != null
        ? (cycleDay / cycleLen).clamp(0.08, 1.0)
        : 0.25;
    final activeColor = dayLog.flow?.color ?? PeriodColors.berryPink;

    final logButtonLabel = isLogged
        ? 'Logged ✓ · Update Check-in'
        : isTodaySelected
            ? 'Log Today as Period'
            : 'Log ${PeriodStore.monthName(selected.month).substring(0, 3)} ${selected.day} as Period';

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          children: [
            // Header: Back to Pawket button + notification bell.
            Row(
              children: [
                Material(
                  color: PeriodColors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: widget.onBackToHub,
                    borderRadius: BorderRadius.circular(14),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 16,
                            color: PeriodColors.ink,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Pawket',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: PeriodColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _showNotificationsSheet,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_rounded,
                        size: 28,
                        color: PeriodColors.ink,
                      ),
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 15,
                          height: 15,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: PeriodColors.berryPink,
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            '1',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: PeriodColors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Month label.
            Text(
              PeriodStore.monthName(selected.month),
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: PeriodColors.ink,
              ),
            ),
            const SizedBox(height: 10),

            // 7-day week strip showing flow color dots & mood emojis.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: weekDays.map((day) {
                final isSelected = PeriodStore.dateKey(day) ==
                    PeriodStore.dateKey(selected);
                final isPeriod = store.isPeriodDay(day);
                final isPredicted = store.isPredictedPeriodDay(day);
                final log = store.logForDate(day);
                final dotColor = log.flow?.color ?? PeriodColors.berryPink;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onSelectDate(day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? activeColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? PeriodColors.white
                                  : PeriodColors.ink,
                            ),
                          ),
                          Text(
                            _shortWeekdays[day.weekday - 1],
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? PeriodColors.white.withValues(alpha: 0.9)
                                  : PeriodColors.mutedInk,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 28,
                            child: Center(
                              child: log.mood != null
                                  ? MochiMoodBunny(
                                      mood: log.mood!,
                                      size: 27,
                                    )
                                  : Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isPeriod
                                            ? (isSelected
                                                ? PeriodColors.white
                                                : dotColor)
                                            : isPredicted
                                                ? PeriodColors.berryPinkSoft
                                                : Colors.transparent,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Big circular cycle badge flanked by previous/next day arrows.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _DayArrowButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Previous day',
                  onTap: () => widget.onSelectDate(
                    selected.subtract(const Duration(days: 1)),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 224,
                  height: 224,
                  child: CustomPaint(
                    painter: _CycleRingPainter(
                      progress: progress,
                      color: activeColor,
                    ),
                    child: Center(
                      child: Container(
                        width: 182,
                        height: 182,
                        decoration: BoxDecoration(
                          color: activeColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: activeColor.withValues(alpha: 0.34),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              circleTitle,
                              style: const TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: PeriodColors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                circleSubtitle,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color:
                                      PeriodColors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: _showEditPeriodSheet,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: PeriodColors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Edit Period Date',
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: activeColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _DayArrowButton(
                  icon: Icons.chevron_right_rounded,
                  tooltip: 'Next day',
                  onTap: () => widget.onSelectDate(
                    selected.add(const Duration(days: 1)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // One-tap Log Today button -> logs period day & opens check-in (flow, mood, symptoms).
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (!isLogged) {
                    await store.togglePeriodDate(selected);
                  }
                  if (!mounted) return;
                  _showCheckInSheet();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isLogged ? PeriodColors.white : PeriodColors.berryPink,
                  foregroundColor:
                      isLogged ? PeriodColors.berryPink : PeriodColors.white,
                  elevation: isLogged ? 1 : 4,
                  shadowColor: PeriodColors.berryPink.withValues(alpha: 0.32),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                icon: Icon(
                  isLogged
                      ? Icons.edit_note_rounded
                      : Icons.water_drop_rounded,
                  size: 21,
                ),
                label: Text(
                  logButtonLabel,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Card 1: Daily Check-in Summary (flow, mood emoji, symptoms, note).
            GestureDetector(
              onTap: _showCheckInSheet,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: PeriodColors.berryPinkTint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Image.asset(
                        dayLog.mood != null
                            ? 'assets/mochi/mochi-happy.png'
                            : 'assets/mochi/mochi-heating-pad.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                isTodaySelected
                                    ? "Today's check-in"
                                    : '${PeriodStore.monthName(selected.month).substring(0, 3)} ${selected.day} check-in',
                                style: const TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: PeriodColors.ink,
                                ),
                              ),
                              const Spacer(),
                              const Text(
                                'Edit',
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: PeriodColors.berryPink,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (dayLog.isEmpty)
                            const Text(
                              'Tap to log flow, mood & symptoms',
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 13,
                                color: PeriodColors.mutedInk,
                              ),
                            )
                          else ...[
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (dayLog.flow != null)
                                  _SummaryTag(
                                    label: '${dayLog.flow!.label} flow',
                                    bg: dayLog.flow!.softBg,
                                    fg: dayLog.flow!.color,
                                  ),
                                if (dayLog.mood != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: dayLog.mood!.color
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        MochiMoodBunny(
                                          mood: dayLog.mood!,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          dayLog.mood!.label,
                                          style: const TextStyle(
                                            fontFamily: 'Fredoka',
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: PeriodColors.ink,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ...dayLog.symptoms.map(
                                  (s) => _SummaryTag(
                                    label: s.label,
                                    bg: PeriodColors.lavenderSoft,
                                    fg: PeriodColors.lavender,
                                  ),
                                ),
                              ],
                            ),
                            if (dayLog.note.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                dayLog.note,
                                style: const TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 12.5,
                                  color: PeriodColors.mutedInk,
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Card 2: Cycle Overview & Fertility Window toggle.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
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
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: store.planningPregnancy
                          ? PeriodColors.mintSoft
                          : PeriodColors.lavenderSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Image.asset(
                      'assets/mochi/mochi-warm-heater.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Show fertility window',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: PeriodColors.ink,
                          ),
                        ),
                        Text(
                          nextDate != null
                              ? 'Next est. ${PeriodStore.monthName(nextDate.month).substring(0, 3)} ${nextDate.day} · Avg ${store.effectiveCycleLength}d cycle'
                              : 'Highlight fertile days on calendar',
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 12,
                            color: PeriodColors.mutedInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    activeThumbColor: PeriodColors.berryPink,
                    value: store.planningPregnancy,
                    onChanged: store.setPlanningPregnancy,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayArrowButton extends StatelessWidget {
  const _DayArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PeriodColors.white.withValues(alpha: 0.85),
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: PeriodColors.ink.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 26,
              color: PeriodColors.berryPink,
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryTag extends StatelessWidget {
  const _SummaryTag({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _CycleRingPainter extends CustomPainter {
  _CycleRingPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.72,
      math.pi * 1.45,
      false,
      bgPaint,
    );

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.65,
      math.pi * 1.3 * progress,
      false,
      arcPaint,
    );

    _drawDrop(canvas, Offset(center.dx - 78, center.dy - 78), 11, -0.5);
    _drawDrop(canvas, Offset(center.dx - 55, center.dy - 92), 7.5, -0.2);
  }

  void _drawDrop(Canvas canvas, Offset center, double size, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(0, -size)
      ..cubicTo(size * 0.85, 0, size * 0.75, size, 0, size)
      ..cubicTo(-size * 0.75, size, -size * 0.85, 0, 0, -size)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CycleRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
