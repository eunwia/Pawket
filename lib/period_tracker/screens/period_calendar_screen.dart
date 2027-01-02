import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../period_store.dart';
import '../period_theme.dart';
import '../widgets/mochi_mood_bunny.dart';

class PeriodCalendarScreen extends StatefulWidget {
  const PeriodCalendarScreen({
    super.key,
    required this.store,
    required this.selectedDate,
    required this.onSelectDate,
    required this.onClose,
    this.initialEditMode = false,
  });

  final PeriodStore store;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onClose;
  final bool initialEditMode;

  @override
  State<PeriodCalendarScreen> createState() => _PeriodCalendarScreenState();
}

class _PeriodCalendarScreenState extends State<PeriodCalendarScreen> {
  static const _headers = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
  static const _predictedYellow = Color(0xFFFFF3B0);

  late bool _isYearView;
  late bool _isEditingDates;
  late int _anchorYear;
  late int _anchorMonth;

  @override
  void initState() {
    super.initState();
    _isYearView = false;
    _isEditingDates = widget.initialEditMode;
    _anchorYear = widget.selectedDate.year;
    _anchorMonth = widget.selectedDate.month;
  }

  @override
  void didUpdateWidget(covariant PeriodCalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialEditMode && !oldWidget.initialEditMode) {
      _isEditingDates = true;
    }
  }

  void _shiftAnchorMonth(int delta) {
    final next = DateTime(_anchorYear, _anchorMonth + delta, 1);
    setState(() {
      _anchorYear = next.year;
      _anchorMonth = next.month;
    });
  }

  Future<void> _onDayTap(DateTime date) async {
    widget.onSelectDate(date);
    if (_isEditingDates) {
      await widget.store.togglePeriodDate(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final months = [
      DateTime(_anchorYear, _anchorMonth, 1),
      DateTime(_anchorYear, _anchorMonth + 1, 1),
      DateTime(_anchorYear, _anchorMonth + 2, 1),
    ];

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            children: [
              // Top bar: X close button + Month/Year toggle.
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: widget.onClose,
                      tooltip: 'Close calendar',
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 28,
                        color: PeriodColors.ink,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: PeriodColors.trackGray,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _TogglePill(
                            label: 'Month',
                            active: !_isYearView,
                            onTap: () => setState(() => _isYearView = false),
                          ),
                          _TogglePill(
                            label: 'Year',
                            active: _isYearView,
                            onTap: () => setState(() => _isYearView = true),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // Balance spacer matching icon button width.
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Legend at the very top, visible on both Month and Year views.
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: _CalendarLegend(),
              ),

              if (_isEditingDates)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: PeriodColors.berryPinkTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.touch_app_rounded,
                          size: 16,
                          color: PeriodColors.berryPink,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Tap any day to log or remove period',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: PeriodColors.berryPink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Calendar body.
              Expanded(
                child: _isYearView
                    ? _buildYearView()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton.icon(
                                onPressed: () => _shiftAnchorMonth(-1),
                                style: TextButton.styleFrom(
                                  foregroundColor: PeriodColors.ink,
                                ),
                                icon: const Icon(
                                  Icons.chevron_left_rounded,
                                  size: 20,
                                ),
                                label: const Text(
                                  'Earlier',
                                  style: TextStyle(fontFamily: 'Fredoka'),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _shiftAnchorMonth(1),
                                style: TextButton.styleFrom(
                                  foregroundColor: PeriodColors.ink,
                                ),
                                icon: const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
                                ),
                                label: const Text(
                                  'Later',
                                  style: TextStyle(fontFamily: 'Fredoka'),
                                ),
                              ),
                            ],
                          ),
                          for (final m in months) ...[
                            _MonthCard(
                              year: m.year,
                              month: m.month,
                              store: widget.store,
                              selectedDate: widget.selectedDate,
                              headers: _headers,
                              predictedColor: _predictedYellow,
                              onDayTap: _onDayTap,
                            ),
                            const SizedBox(height: 16),
                          ],
                        ],
                      ),
              ),
            ],
          ),

          // Floating berry-pink "Change Dates" pill button matching the peg.
          if (!_isYearView)
            Positioned(
              left: 0,
              right: 0,
              bottom: 18,
              child: Center(
                child: ElevatedButton.icon(
                  onPressed: () =>
                      setState(() => _isEditingDates = !_isEditingDates),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PeriodColors.berryPink,
                    foregroundColor: PeriodColors.white,
                    elevation: 6,
                    shadowColor:
                        PeriodColors.berryPink.withValues(alpha: 0.45),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  icon: Icon(
                    _isEditingDates
                        ? Icons.check_rounded
                        : Icons.edit_calendar_rounded,
                    size: 19,
                  ),
                  label: Text(
                    _isEditingDates ? 'Done Editing' : 'Change Dates',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildYearView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () => setState(() => _anchorYear -= 1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              '$_anchorYear',
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: PeriodColors.ink,
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _anchorYear += 1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.96,
          ),
          itemCount: 12,
          itemBuilder: (context, index) {
            final month = index + 1;
            return GestureDetector(
              onTap: () => setState(() {
                _anchorMonth = month;
                _isYearView = false;
              }),
              child: _MiniMonthCard(
                year: _anchorYear,
                month: month,
                store: widget.store,
                predictedColor: _predictedYellow,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TogglePill extends StatelessWidget {
  const _TogglePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        decoration: BoxDecoration(
          color: active ? PeriodColors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: PeriodColors.ink.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 13.5,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? PeriodColors.ink : PeriodColors.mutedInk,
          ),
        ),
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({
    required this.year,
    required this.month,
    required this.store,
    required this.selectedDate,
    required this.headers,
    required this.predictedColor,
    required this.onDayTap,
  });

  final int year;
  final int month;
  final PeriodStore store;
  final DateTime selectedDate;
  final List<String> headers;
  final Color predictedColor;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    // Sunday = 0, Monday = 1, ..., Saturday = 6.
    final leadingBlanks = firstDay.weekday % 7;
    final totalCells = leadingBlanks + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
      decoration: BoxDecoration(
        color: PeriodColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: PeriodColors.ink.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            PeriodStore.monthName(month),
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: PeriodColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: headers
                .map(
                  (h) => Expanded(
                    child: Center(
                      child: Text(
                        h,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: PeriodColors.mutedInk,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          for (var r = 0; r < rows; r++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: List.generate(7, (c) {
                  final index = r * 7 + c;
                  final dayNum = index - leadingBlanks + 1;
                  if (dayNum < 1 || dayNum > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 40));
                  }
                  final date = DateTime(year, month, dayNum);
                  final today = PeriodStore.dateOnly(DateTime.now());
                  final tomorrow = today.add(const Duration(days: 1));
                  final isToday = date == today;
                  final isTomorrow = date == tomorrow;
                  final isSelected = PeriodStore.dateKey(date) ==
                      PeriodStore.dateKey(selectedDate);
                  final isPeriod = store.isPeriodDay(date);
                  final isPredicted = store.isPredictedPeriodDay(date);
                  final isFertile =
                      store.planningPregnancy && store.isFertileDay(date);
                  final log = store.logForDate(date);
                  final flowColor = log.flow?.color ?? PeriodColors.berryPink;
                  final hasLog = !log.isEmpty;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onDayTap(date),
                      behavior: HitTestBehavior.opaque,
                      child: SizedBox(
                        height: 54,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Sushi-calendar style: big Mochi mood bunny above the day number when logged!
                            if (log.mood != null)
                              MochiMoodBunny(
                                mood: log.mood!,
                                size: 30,
                              )
                            else
                              const SizedBox(height: 2),
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                // Base fill: logged period = full color circle, predicted = pastel yellow, fertile = light green.
                                if (isPeriod && log.mood == null)
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: flowColor,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                else if (isPeriod && log.mood != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: flowColor,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$dayNum',
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: PeriodColors.white,
                                      ),
                                    ),
                                  )
                                else if (isPredicted && log.mood == null)
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: predictedColor,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                else if (isFertile && log.mood == null)
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: const BoxDecoration(
                                      color: PeriodColors.mintSoft,
                                      shape: BoxShape.circle,
                                    ),
                                  ),

                                // Outlines for unlogged Today (solid) and Tomorrow (broken lines).
                                if (!isPeriod && isToday && log.mood == null)
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: PeriodColors.berryPink,
                                        width: 2,
                                      ),
                                    ),
                                  )
                                else if (!isPeriod &&
                                    isTomorrow &&
                                    log.mood == null)
                                  CustomPaint(
                                    size: const Size(30, 30),
                                    painter: _DashedCirclePainter(
                                      color: PeriodColors.berryPink,
                                    ),
                                  ),

                                // Subtle selection halo when tapping a non-period day.
                                if (isSelected &&
                                    !isPeriod &&
                                    !isToday &&
                                    !isTomorrow &&
                                    log.mood == null)
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: PeriodColors.ink
                                            .withValues(alpha: 0.35),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),

                                if (!(isPeriod && log.mood != null))
                                  Text(
                                    '$dayNum',
                                    style: TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize:
                                          log.mood != null ? 11.5 : 13.5,
                                      fontWeight:
                                          (isPeriod || isToday || isSelected)
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                      color: isPeriod
                                          ? PeriodColors.white
                                          : isToday
                                              ? PeriodColors.berryPink
                                              : PeriodColors.ink,
                                    ),
                                  ),
                              ],
                            ),
                            if (log.mood == null && hasLog && !isPeriod)
                              Container(
                                width: 4.5,
                                height: 4.5,
                                margin: const EdgeInsets.only(top: 1),
                                decoration: const BoxDecoration(
                                  color: PeriodColors.lavender,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniMonthCard extends StatelessWidget {
  const _MiniMonthCard({
    required this.year,
    required this.month,
    required this.store,
    required this.predictedColor,
  });

  final int year;
  final int month;
  final PeriodStore store;
  final Color predictedColor;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leadingBlanks = firstDay.weekday % 7;
    final today = PeriodStore.dateOnly(DateTime.now());
    final tomorrow = today.add(const Duration(days: 1));

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PeriodColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: PeriodColors.ink.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            PeriodStore.monthName(month),
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: PeriodColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
              ),
              itemCount: leadingBlanks + daysInMonth,
              itemBuilder: (context, index) {
                final dayNum = index - leadingBlanks + 1;
                if (dayNum < 1) return const SizedBox.shrink();
                final date = DateTime(year, month, dayNum);
                final isToday = date == today;
                final isTomorrow = date == tomorrow;
                final isPeriod = store.isPeriodDay(date);
                final isPredicted = store.isPredictedPeriodDay(date);
                final isFertile =
                    store.planningPregnancy && store.isFertileDay(date);
                final flowColor =
                    store.logForDate(date).flow?.color ?? PeriodColors.berryPink;

                return Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (isPeriod)
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: flowColor,
                            shape: BoxShape.circle,
                          ),
                        )
                      else if (isPredicted)
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: predictedColor,
                            shape: BoxShape.circle,
                          ),
                        )
                      else if (isFertile)
                        Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: PeriodColors.mintSoft,
                            shape: BoxShape.circle,
                          ),
                        ),
                      if (!isPeriod && isToday)
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: PeriodColors.berryPink,
                              width: 1.4,
                            ),
                          ),
                        )
                      else if (!isPeriod && isTomorrow)
                        CustomPaint(
                          size: const Size(18, 18),
                          painter: _DashedCirclePainter(
                            color: PeriodColors.berryPink,
                          ),
                        ),
                      Text(
                        '$dayNum',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 8.5,
                          fontWeight: (isPeriod || isToday)
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color:
                              isPeriod ? PeriodColors.white : PeriodColors.ink,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: PeriodColors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 6,
        children: [
          _legendItem(
            child: Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                color: Color(0xFFF48FB1),
                shape: BoxShape.circle,
              ),
            ),
            label: 'Light',
          ),
          _legendItem(
            child: Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                color: Color(0xFFD83E67),
                shape: BoxShape.circle,
              ),
            ),
            label: 'Medium',
          ),
          _legendItem(
            child: Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                color: Color(0xFFC62828),
                shape: BoxShape.circle,
              ),
            ),
            label: 'Heavy',
          ),
          _legendItem(
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: PeriodColors.berryPink, width: 1.8),
              ),
            ),
            label: 'Today',
          ),
          _legendItem(
            child: CustomPaint(
              size: const Size(12, 12),
              painter: _DashedCirclePainter(color: PeriodColors.berryPink),
            ),
            label: 'Tomorrow',
          ),
          _legendItem(
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF3B0),
                shape: BoxShape.circle,
              ),
            ),
            label: 'Predicted',
          ),
          _legendItem(
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: PeriodColors.mintSoft,
                shape: BoxShape.circle,
              ),
            ),
            label: 'Fertile',
          ),
        ],
      ),
    );
  }

  Widget _legendItem({required Widget child, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        const SizedBox(width: 6),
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

class _DashedCirclePainter extends CustomPainter {
  _DashedCirclePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final radius = size.width / 2 - 1;
    final center = Offset(size.width / 2, size.height / 2);
    const dashes = 10;
    const sweep = (2 * math.pi) / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.58,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color;
}
