import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../period_models.dart';
import '../period_store.dart';
import '../period_theme.dart';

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

  void _showSymptomSheet() {
    final store = widget.store;
    final date = PeriodStore.dateOnly(widget.selectedDate);
    final existing = store.logForDate(date);
    final selectedSymptoms = existing.symptoms.toSet();
    PeriodFlow? selectedFlow = existing.flow;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PeriodColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Log symptoms · ${PeriodStore.monthName(date.month).substring(0, 3)} ${date.day}',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 19,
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
                const SizedBox(height: 10),
                const Text(
                  'Flow intensity',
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
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                flow.icon,
                                size: 15,
                                color: active
                                    ? PeriodColors.white
                                    : PeriodColors.berryPink,
                              ),
                              const SizedBox(width: 4),
                              Text(flow.label),
                            ],
                          ),
                          selected: active,
                          selectedColor: PeriodColors.berryPink,
                          backgroundColor: PeriodColors.berryPinkTint,
                          labelStyle: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? PeriodColors.white
                                : PeriodColors.ink,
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
                    final active = selectedSymptoms.contains(symptom);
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
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: active ? PeriodColors.white : PeriodColors.ink,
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
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await store.saveDayLog(
                        date,
                        existing.copyWith(
                          flow: selectedFlow,
                          clearFlow: selectedFlow == null,
                          symptoms: selectedSymptoms.toList(),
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
                      'Save symptoms',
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
    );
  }

  void _showMoodSheet() {
    final store = widget.store;
    final date = PeriodStore.dateOnly(widget.selectedDate);
    final existing = store.logForDate(date);
    PeriodMood? selectedMood = existing.mood;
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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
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
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: PeriodMood.values.map((mood) {
                      final active = selectedMood == mood;
                      return GestureDetector(
                        onTap: () => setModalState(() {
                          selectedMood = active ? null : mood;
                        }),
                        child: Container(
                          width: 96,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: active
                                ? mood.color.withValues(alpha: 0.22)
                                : PeriodColors.trackGray.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: active ? mood.color : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(mood.icon, color: mood.color, size: 28),
                              const SizedBox(height: 4),
                              Text(
                                mood.label,
                                style: const TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 13,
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
                      fillColor: PeriodColors.trackGray.withValues(alpha: 0.45),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        await store.saveDayLog(
                          date,
                          existing.copyWith(
                            mood: selectedMood,
                            clearMood: selectedMood == null,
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
                        'Save mood',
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
    );
  }

  void _showPregnancySheet() {
    final store = widget.store;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: PeriodColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Planning a pregnancy',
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
                const SizedBox(height: 8),
                const Text(
                  'When enabled, your calendar highlights estimated fertile windows and ovulation days based on your cycle length.',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    color: PeriodColors.mutedInk,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: PeriodColors.mintSoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Show fertile window',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w600,
                        color: PeriodColors.ink,
                      ),
                    ),
                    activeThumbColor: PeriodColors.berryPink,
                    value: store.planningPregnancy,
                    onChanged: (val) async {
                      await store.setPlanningPregnancy(val);
                      setModalState(() {});
                    },
                  ),
                ),
              ],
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
    final weekDays = _weekAround(selected);
    final cycleDay = store.cycleDayFor(selected);
    final periodDayNum = store.periodDayNumberFor(selected);
    final cycleLen = store.effectiveCycleLength;
    final dayLog = store.logForDate(selected);
    final daysUntilNext = store.daysUntilNextPeriod(selected);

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
            const SizedBox(height: 16),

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
            const SizedBox(height: 12),

            // 7-day week strip matching the peg.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: weekDays.map((day) {
                final isSelected = PeriodStore.dateKey(day) ==
                    PeriodStore.dateKey(selected);
                final isPeriod = store.isPeriodDay(day);
                final isPredicted = store.isPredictedPeriodDay(day);

                return Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onSelectDate(day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? PeriodColors.berryPink
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 16.5,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? PeriodColors.white
                                  : PeriodColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _shortWeekdays[day.weekday - 1],
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? PeriodColors.white.withValues(alpha: 0.9)
                                  : PeriodColors.mutedInk,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isPeriod
                                  ? (isSelected
                                      ? PeriodColors.white
                                      : PeriodColors.berryPink)
                                  : isPredicted
                                      ? PeriodColors.berryPinkSoft
                                      : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 26),

            // Big circular berry-pink cycle badge with outer arc & droplets.
            SizedBox(
              width: 262,
              height: 262,
              child: CustomPaint(
                painter: _CycleRingPainter(progress: progress),
                child: Center(
                  child: Container(
                    width: 210,
                    height: 210,
                    decoration: BoxDecoration(
                      color: PeriodColors.berryPink,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              PeriodColors.berryPink.withValues(alpha: 0.34),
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
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: PeriodColors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            circleSubtitle,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: PeriodColors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: _showEditPeriodSheet,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: PeriodColors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Edit Period Date',
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: PeriodColors.berryPink,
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
            const SizedBox(height: 16),

            // One-tap "Log Today" button that logs period day & opens "How do you feel?".
            Builder(
              builder: (context) {
                final today = PeriodStore.dateOnly(DateTime.now());
                final isTodaySelected =
                    PeriodStore.dateKey(selected) == PeriodStore.dateKey(today);
                final isLogged = store.isPeriodDay(selected);
                final label = isLogged
                    ? 'Logged ✓ · How do you feel?'
                    : isTodaySelected
                        ? 'Log Today as Period'
                        : 'Log ${PeriodStore.monthName(selected.month).substring(0, 3)} ${selected.day} as Period';

                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (!isLogged) {
                        await store.togglePeriodDate(selected);
                      }
                      if (!context.mounted) return;
                      _showMoodSheet();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isLogged
                          ? PeriodColors.white
                          : PeriodColors.berryPink,
                      foregroundColor: isLogged
                          ? PeriodColors.berryPink
                          : PeriodColors.white,
                      elevation: isLogged ? 1 : 4,
                      shadowColor:
                          PeriodColors.berryPink.withValues(alpha: 0.32),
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
                          ? Icons.sentiment_satisfied_rounded
                          : Icons.water_drop_rounded,
                      size: 20,
                    ),
                    label: Text(
                      label,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            // 3 Quick-action white cards with Mochi mascots side by side.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _QuickCard(
                    title: 'Log your\nsymptoms',
                    onTap: _showSymptomSheet,
                    badge: SizedBox(
                      width: 54,
                      height: 54,
                      child: Image.asset(
                        'assets/mochi/mochi-heating-pad.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    subtitle: dayLog.symptoms.isNotEmpty
                        ? '${dayLog.symptoms.length} logged'
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickCard(
                    title: 'Planning\na pregnancy',
                    onTap: _showPregnancySheet,
                    badge: SizedBox(
                      width: 54,
                      height: 54,
                      child: Image.asset(
                        'assets/mochi/mochi-warm-heater.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    subtitle: store.planningPregnancy ? 'Active' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickCard(
                    title: 'How do you\nfeel?',
                    onTap: _showMoodSheet,
                    badge: SizedBox(
                      width: 54,
                      height: 54,
                      child: Image.asset(
                        dayLog.mood != null
                            ? 'assets/mochi/mochi-happy.png'
                            : 'assets/mochi/mochi-write.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    subtitle: dayLog.mood?.label,
                  ),
                ),
              ],
            ),

            // Quick status pill when a period day or log exists on selected date.
            if (store.isPeriodDay(selected) ||
                dayLog.flow != null ||
                dayLog.symptoms.isNotEmpty ||
                dayLog.note.isNotEmpty) ...[
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PeriodColors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.water_drop_rounded,
                          size: 17,
                          color: PeriodColors.berryPink,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${PeriodStore.monthName(selected.month)} ${selected.day} summary',
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: PeriodColors.ink,
                          ),
                        ),
                      ],
                    ),
                    if (dayLog.flow != null || dayLog.symptoms.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (dayLog.flow != null)
                            _SummaryTag(
                              label: '${dayLog.flow!.label} flow',
                              bg: PeriodColors.berryPinkTint,
                              fg: PeriodColors.berryPink,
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
                    ],
                    if (dayLog.note.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        dayLog.note,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 13,
                          color: PeriodColors.mutedInk,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.title,
    required this.badge,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final Widget badge;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 136,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        decoration: BoxDecoration(
          color: PeriodColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: PeriodColors.ink.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 13,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: PeriodColors.ink,
              ),
            ),
            badge,
            Text(
              subtitle ?? ' ',
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: PeriodColors.mutedInk,
              ),
            ),
          ],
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
  _CycleRingPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Subtle faded arc background.
    final bgPaint = Paint()
      ..color = PeriodColors.berryPink.withValues(alpha: 0.14)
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

    // Active arc matching the peg.
    final arcPaint = Paint()
      ..color = PeriodColors.berryPink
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

    // Two little berry-pink droplets at top-left.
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
    canvas.drawPath(path, Paint()..color = PeriodColors.berryPink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CycleRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
