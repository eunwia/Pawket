import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawket/main.dart';
import 'package:pawket/period_tracker/period_models.dart';
import 'package:pawket/period_tracker/period_store.dart';
import 'package:pawket/period_tracker/widgets/mochi_mood_bunny.dart';
import 'package:pawket/state/poppy_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('PeriodStore logs dates, calculates cycle day, and saves symptoms/moods',
      () async {
    final store = PeriodStore();
    await store.load();

    final start = DateTime(2027, 1, 1);
    await store.startPeriodOn(start, days: 4);

    expect(store.periodRanges.length, 1);
    expect(store.periodRanges.first.lengthDays, 4);
    expect(store.isPeriodDay(DateTime(2027, 1, 1)), isTrue);
    expect(store.isPeriodDay(DateTime(2027, 1, 4)), isTrue);
    expect(store.isPeriodDay(DateTime(2027, 1, 5)), isFalse);
    expect(store.periodDayNumberFor(DateTime(2027, 1, 3)), 3);
    expect(store.cycleDayFor(DateTime(2027, 1, 10)), 10);
    expect(store.nextPredictedPeriodStart, DateTime(2027, 1, 29));
    expect(store.isPredictedPeriodDay(DateTime(2027, 1, 29)), isTrue);

    await store.saveDayLog(
      DateTime(2027, 1, 2),
      const PeriodDayLog(
        flow: PeriodFlow.medium,
        symptoms: [PeriodSymptom.cramps, PeriodSymptom.fatigue],
        mood: PeriodMood.calm,
        note: 'Rest day',
      ),
    );
    final saved = store.logForDate(DateTime(2027, 1, 2));
    expect(saved.flow, PeriodFlow.medium);
    expect(saved.symptoms.length, 2);
    expect(saved.mood, PeriodMood.calm);
    expect(saved.note, 'Rest day');
  });

  testWidgets('Super App Hub opens Period Tracker and supports logging flow', (
    tester,
  ) async {
    final poppyStore = PoppyStore();
    final periodStore = PeriodStore();
    await poppyStore.load();
    await periodStore.load();

    await tester.pumpWidget(
      PoppyApp(
        store: poppyStore,
        periodStore: periodStore,
        skipSplash: true,
      ),
    );
    await tester.pumpAndSettle();

    // Lands on Pawket selector with Luna (cat) and Mochi (bunny).
    expect(find.text('Pawket'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Mochi'), findsOneWidget);

    // Edit shared Pawket name from the Pawket page.
    await tester.tap(find.text('Friend'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Aria');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Aria'), findsOneWidget);
    expect(find.text('Hi, Aria! Choose who to visit today'), findsOneWidget);

    // Open Mochi -> shows onboarding first.
    await tester.tap(find.text('Mochi'));
    await tester.pumpAndSettle();
    expect(find.text("Let's Track Your\nCycle Together"), findsOneWidget);
    expect(find.text('START'), findsOneWidget);

    // Tap START -> enters Period Tracker Home screen.
    await tester.tap(find.text('START'));
    await tester.pumpAndSettle();
    expect(find.text('Pawket'), findsOneWidget);
    expect(find.text('Edit Period Date'), findsOneWidget);
    expect(find.text("Today's check-in"), findsOneWidget);
    expect(find.text('Show fertility window'), findsOneWidget);
    expect(find.text('Planning a pregnancy'), findsNothing);

    // Tap one-tap Log Today as Period -> logs Day 1 AND opens unified check-in sheet.
    await tester.tap(find.text('Log Today as Period'));
    await tester.pumpAndSettle();
    expect(find.text('Day 1'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Heavy'), findsOneWidget);

    await tester.tap(find.text('Heavy'));
    await tester.tap(find.text('Happy'));
    await tester.tap(find.text('Save check-in'));
    await tester.pumpAndSettle();

    // Mood bunny and flow badge appear on Home.
    expect(find.text('Heavy flow'), findsOneWidget);
    expect(find.text('Happy'), findsOneWidget);
    expect(find.byType(MochiMoodBunny), findsWidgets);

    // Switch to Calendar tab.
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Year'), findsOneWidget);
    expect(find.text('Change Dates'), findsOneWidget);

    // Toggle to Year view and back.
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(find.text('Change Dates'), findsNothing);
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();

    // Switch to Profile: shared name "Aria" appears read-only + Period Overview is shown.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Aria'), findsOneWidget);
    expect(find.text('Period Overview'), findsOneWidget);
    expect(find.byTooltip('Edit name'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Back to Pawket'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Back to Pawket'));
    await tester.pumpAndSettle();
    expect(find.text('Pawket'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Mochi'), findsOneWidget);
  });
}
