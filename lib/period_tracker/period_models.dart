import 'package:material_ui/material_ui.dart';

enum PeriodFlow {
  light(
    'Light',
    Icons.water_drop_outlined,
    Color(0xFFF48FB1),
    Color(0xFFFCE4EC),
  ),
  medium(
    'Medium',
    Icons.water_drop_rounded,
    Color(0xFFD83E67),
    Color(0xFFF8D0DC),
  ),
  heavy(
    'Heavy',
    Icons.opacity_rounded,
    Color(0xFFC62828),
    Color(0xFFFFE3E3),
  );

  const PeriodFlow(this.label, this.icon, this.color, this.softBg);
  final String label;
  final IconData icon;
  final Color color;
  final Color softBg;
}

enum PeriodSymptom {
  cramps('Cramps', Icons.bolt_rounded),
  headache('Headache', Icons.psychology_alt_rounded),
  bloating('Bloating', Icons.cloud_rounded),
  fatigue('Fatigue', Icons.bedtime_rounded),
  acne('Acne', Icons.blur_on_rounded),
  tenderBreasts('Tenderness', Icons.favorite_border_rounded),
  backache('Backache', Icons.accessibility_new_rounded),
  nausea('Nausea', Icons.sick_rounded);

  const PeriodSymptom(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum PeriodMood {
  happy(
    'Happy',
    '😊',
    Icons.sentiment_very_satisfied_rounded,
    Color(0xFFFFB74D),
  ),
  calm(
    'Calm',
    '😌',
    Icons.sentiment_satisfied_rounded,
    Color(0xFF7BC29A),
  ),
  tired(
    'Tired',
    '😴',
    Icons.sentiment_neutral_rounded,
    Color(0xFF8F86C9),
  ),
  irritable(
    'Irritable',
    '😠',
    Icons.sentiment_dissatisfied_rounded,
    Color(0xFFE57373),
  ),
  sad(
    'Sad',
    '😢',
    Icons.sentiment_very_dissatisfied_rounded,
    Color(0xFF64B5F6),
  ),
  anxious(
    'Anxious',
    '😰',
    Icons.mood_bad_rounded,
    Color(0xFFBA68C8),
  );

  const PeriodMood(this.label, this.emoji, this.icon, this.color);
  final String label;
  final String emoji;
  final IconData icon;
  final Color color;
}

class PeriodDayLog {
  const PeriodDayLog({
    this.flow,
    this.symptoms = const [],
    this.mood,
    this.note = '',
  });

  final PeriodFlow? flow;
  final List<PeriodSymptom> symptoms;
  final PeriodMood? mood;
  final String note;

  bool get isEmpty =>
      flow == null && symptoms.isEmpty && mood == null && note.trim().isEmpty;

  PeriodDayLog copyWith({
    PeriodFlow? flow,
    bool clearFlow = false,
    List<PeriodSymptom>? symptoms,
    PeriodMood? mood,
    bool clearMood = false,
    String? note,
  }) {
    return PeriodDayLog(
      flow: clearFlow ? null : (flow ?? this.flow),
      symptoms: symptoms ?? this.symptoms,
      mood: clearMood ? null : (mood ?? this.mood),
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'flow': flow?.name,
        'symptoms': symptoms.map((e) => e.name).toList(),
        'mood': mood?.name,
        'note': note,
      };

  factory PeriodDayLog.fromJson(Map<String, dynamic> json) {
    final flowName = json['flow'] as String?;
    final moodName = json['mood'] as String?;
    final symptomNames =
        (json['symptoms'] as List<dynamic>?)?.cast<String>() ?? const [];

    return PeriodDayLog(
      flow: PeriodFlow.values.where((e) => e.name == flowName).firstOrNull,
      mood: PeriodMood.values.where((e) => e.name == moodName).firstOrNull,
      symptoms: symptomNames
          .map(
            (name) =>
                PeriodSymptom.values.where((e) => e.name == name).firstOrNull,
          )
          .whereType<PeriodSymptom>()
          .toList(),
      note: (json['note'] as String?) ?? '',
    );
  }
}

class PeriodRange {
  const PeriodRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  int get lengthDays => end.difference(start).inDays + 1;
}
