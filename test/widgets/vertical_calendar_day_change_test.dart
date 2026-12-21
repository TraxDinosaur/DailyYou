// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/custom_locale_delegates.dart';
import 'package:daily_you/database/entry_store.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:daily_you/models/mood_scale_preset.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/providers/entry_attachments_provider.dart';
import 'package:daily_you/providers/mood_scale_provider.dart';
import 'package:daily_you/providers/tags_provider.dart';
import 'package:daily_you/providers/today_provider.dart';
import 'package:daily_you/widgets/entry_day_cell.dart';
import 'package:daily_you/widgets/vertical_calendar.dart';
import 'package:daily_you/widgets/year_month_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../support/config_provider_harness.dart';
import '../support/test_clock.dart';

void main() {
  useTemporaryConfig();

  testWidgets('year overview counts journal days once on a narrow phone',
      (tester) async {
    tester.view.physicalSize = const Size(320, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Builder(
      builder: (context) => TextButton(
          onPressed: () => showYearMonthPicker(context,
              initialDate: DateTime(2024, 2),
              journalDates: [DateTime(2024, 2, 29), DateTime(2024, 2, 29, 15)]),
          child: const Text('Year')),
    ))));
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('February: 1/29')), findsOneWidget);
    await tester.tap(find.text('February'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  late ScrollController scrollController;
  final selectedDates = <DateTime>[];

  setUp(() {
    selectedDates.clear();
    scrollController = ScrollController();
  });

  tearDown(() {
    scrollController.dispose();
    EntryStore.instance.entries = [];
  });

  Future<TestClock> pumpCalendar(
      WidgetTester tester, DateTime startTime) async {
    final clock = TestClock(startTime)..attach(tester);
    MoodScaleProvider.instance.levels = MoodScalePreset.emoji.levels;
    EntryAttachmentsProvider.instance.isLoaded = true;
    EntryStore.instance.entries = [];
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: EntriesProvider.instance),
        ChangeNotifierProvider.value(value: EntryAttachmentsProvider.instance),
        ChangeNotifierProvider.value(value: TagsProvider.instance),
        ChangeNotifierProvider.value(value: MoodScaleProvider.instance),
        ChangeNotifierProvider.value(value: ConfigProvider.instance),
        ChangeNotifierProvider<TodayProvider>.value(value: clock.provider),
      ],
      child: MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...appLocalizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: VerticalCalendar(
            scrollController: scrollController,
            onDaySelected: (context, date) => selectedDates.add(date),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    return clock;
  }

  Finder dayCell(DateTime date) => find.byWidgetPredicate(
      (widget) => widget is EntryDayCell && widget.date == date);

  testWidgets('the next day becomes selectable after resuming within a month',
      (tester) async {
    final clock = await pumpCalendar(tester, DateTime(2026, 11, 20, 23, 50));
    expect(dayCell(DateTime(2026, 11, 21)), findsNothing);

    await clock.sleepUntil(tester, DateTime(2026, 11, 21, 8));

    expect(dayCell(DateTime(2026, 11, 21)), findsOneWidget);
    await tester.tap(dayCell(DateTime(2026, 11, 21)));
    expect(selectedDates, [DateTime(2026, 11, 21)]);
  });

  testWidgets('the new month appears after resuming on its first day',
      (tester) async {
    final clock = await pumpCalendar(tester, DateTime(2026, 11, 30, 23, 50));
    expect(dayCell(DateTime(2026, 12, 1)), findsNothing);

    await clock.sleepUntil(tester, DateTime(2026, 12, 1, 8));

    expect(dayCell(DateTime(2026, 12, 1)), findsOneWidget);
    await tester.tap(dayCell(DateTime(2026, 12, 1)));
    expect(selectedDates, [DateTime(2026, 12, 1)]);
  });
}
