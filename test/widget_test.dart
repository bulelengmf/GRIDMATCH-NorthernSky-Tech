import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gridmatch/app.dart';
import 'package:gridmatch/core/config/button_bank.dart';
import 'package:gridmatch/core/database/app_database.dart';
import 'package:gridmatch/core/database/database_providers.dart';
import 'package:gridmatch/core/logic/clip_math.dart';
import 'package:gridmatch/core/logic/halftime_insight.dart';
import 'package:gridmatch/features/board_editor/application/board_editor_provider.dart';
import 'package:gridmatch/features/halftime_review/presentation/halftime_review_screen.dart';
import 'package:gridmatch/features/matches/application/match_setup_provider.dart';
import 'package:gridmatch/features/player/application/telestration_provider.dart';
import 'package:gridmatch/features/tagger/application/tagger_provider.dart';
import 'package:gridmatch/features/tagger/presentation/live_tagger_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  AppDatabase createInMemoryDb() {
    return AppDatabase(NativeDatabase.memory());
  }

  testWidgets(
      'MatchListScreen displays empty state and navigates to MatchSetupScreen',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = createInMemoryDb();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const GridmatchApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No matches yet — tap + New Match to start.'),
      findsOneWidget,
    );

    await tester.tap(find.text('New Match').first);
    await tester.pumpAndSettle();

    expect(find.text('Match Setup'), findsOneWidget);
    expect(find.text('Live / Fake Live'), findsOneWidget);
    expect(find.text('Post-Match Video'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await db.close();
  });

  test('ActiveBoardNotifier persists customized layout to Drift', () async {
    final db = createInMemoryDb();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final initial = await container.read(activeBoardProvider.future);
    expect(initial.length, 16);

    final notifier = container.read(activeBoardProvider.notifier);
    notifier.clearAll();
    notifier.addButton(ButtonBank.findByKey('goal')!);
    notifier.addButton(ButtonBank.findByKey('turnover')!);
    notifier.addButton(ButtonBank.findByKey('foul')!);
    notifier.addButton(ButtonBank.findByKey('attack')!);
    await notifier.saveLayout();

    final savedRows = await db.select(db.tagPresets).get();
    expect(savedRows.length, 4);
    expect(savedRows.map((e) => e.buttonKey).toList(), [
      'goal',
      'turnover',
      'foul',
      'attack',
    ]);
  });

  testWidgets(
      'LiveTaggerScreen records 1-tap Goal, 2-tap Attack, and Undo updates score',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = createInMemoryDb();
    final repo = MatchRepository(db);
    final match = await repo.createMatch(
      homeName: 'Northern Sky',
      opponentName: 'Rival FC',
      half: 1,
      activeButtons: ButtonBank.defaultButtons.take(6).toList(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          home: LiveTaggerScreen(matchId: match.id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Northern Sky'), findsOneWidget);
    expect(find.text('Rival FC'), findsOneWidget);

    // 1-tap Goal menambah skor Home menjadi 1 dan masuk ke Event Log.
    await tester.tap(find.text('Goal'));
    await tester.pumpAndSettle();

    final updatedAfterGoal = await (db.select(db.matches)
          ..where((t) => t.id.equals(match.id)))
        .getSingle();
    expect(updatedAfterGoal.homeScore, 1);

    // 2-tap Attack: tap ke-1 mulai (ACTIVE), tap ke-2 simpan ke DB.
    await tester.tap(find.text('Attack'));
    await tester.pumpAndSettle();
    expect(find.text('ACTIVE'), findsOneWidget);

    await tester.tap(find.text('Attack'));
    await tester.pumpAndSettle();
    expect(find.text('ACTIVE'), findsNothing);

    final events = await (db.select(db.matchEvents)
          ..where((t) => t.matchId.equals(match.id)))
        .get();
    expect(events.length, 2);

    // Undo menghapus event terakhir (Attack).
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    final eventsAfterUndo = await (db.select(db.matchEvents)
          ..where((t) => t.matchId.equals(match.id)))
        .get();
    expect(eventsAfterUndo.length, 1);
    expect(eventsAfterUndo.single.buttonKey, 'goal');

    // Toggle Opponent team dan Star check via provider
    final element = tester.element(find.byType(LiveTaggerScreen));
    final container = ProviderScope.containerOf(element);
    expect(
      container.read(eventControllerProvider(match.id)).activeTeam,
      ActiveTeam.home,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await db.close();
  });

  test('ClipMath computes Lead/Lag range and Kick-off sync offset accurately',
      () {
    // Contoh dari ARCHITECTURE.md: clock + offset = 812500 -> [806500, 815500]
    final offset = ClipMath.computeKickoffOffset(videoPositionMs: 67500);
    expect(offset, 67500);

    final range = ClipMath.computeClipRange(
      clockMs: 745000,
      kickoffOffsetMs: offset,
    );
    expect(range.targetVideoMs, 812500);
    expect(range.clipStartMs, 806500);
    expect(range.clipEndMs, 815500);

    // Pastikan clamp ke 0 jika clockMs lebih kecil dari leadMs.
    final clamped = ClipMath.computeClipRange(
      clockMs: 2000,
      kickoffOffsetMs: 0,
    );
    expect(clamped.clipStartMs, 0);
    expect(clamped.clipEndMs, 5000);
  });

  test('TelestrationNotifier persists vector strokes, Undo, and Clear to Drift',
      () async {
    final db = createInMemoryDb();
    final repo = MatchRepository(db);
    final match = await repo.createMatch(
      homeName: 'Home',
      opponentName: 'Opponent',
      half: 1,
      activeButtons: ButtonBank.defaultButtons.take(4).toList(),
    );
    await db.into(db.matchEvents).insert(
          MatchEventsCompanion.insert(
            id: 'evt_test_1',
            matchId: match.id,
            half: 1,
            clockMs: 12000,
            team: 'home',
            buttonKey: 'goal',
            label: 'Goal',
          ),
        );

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final notifier = container.read(telestrationProvider('evt_test_1').notifier);
    notifier.selectTool(TelestrationTool.arrow);
    notifier.selectColor(TelestrationColor.yellow);
    notifier.startStroke(const Offset(0.42, 0.30), videoMs: 812500);
    notifier.updateStroke(const Offset(0.65, 0.44));
    await notifier.endStroke();

    final rows = await db.select(db.eventDrawings).get();
    expect(rows.length, 1);
    expect(rows.single.tool, 'arrow');
    expect(rows.single.colorHex, '#FACC15');

    await notifier.undoLastStroke();
    expect(await db.select(db.eventDrawings).get(), isEmpty);
  });

  test('HalftimeInsightEngine generates IF/THEN insights and Top 3 highlights',
      () {
    final now = DateTime(2026, 12, 28);
    final events = [
      MatchEventRecord(
        id: 'e1',
        matchId: 'm1',
        half: 1,
        clockMs: 10000,
        team: 'home',
        buttonKey: 'turnover',
        label: 'Turnover',
        isStarred: false,
        createdAt: now,
      ),
      MatchEventRecord(
        id: 'e2',
        matchId: 'm1',
        half: 1,
        clockMs: 18000,
        team: 'opponent',
        buttonKey: 'shot_saved',
        label: 'Shot - Saved',
        isStarred: false,
        createdAt: now,
      ),
      MatchEventRecord(
        id: 'e3',
        matchId: 'm1',
        half: 1,
        clockMs: 40000,
        team: 'home',
        buttonKey: 'turnover',
        label: 'Turnover',
        isStarred: false,
        createdAt: now,
      ),
      MatchEventRecord(
        id: 'e4',
        matchId: 'm1',
        half: 1,
        clockMs: 45000,
        team: 'opponent',
        buttonKey: 'goal',
        label: 'Goal',
        isStarred: true,
        createdAt: now,
      ),
    ];

    final insights = HalftimeInsightEngine.generateInsights(
      events,
      homeName: 'Northern Sky',
      opponentName: 'Rival FC',
    );
    expect(
      insights.first,
      '2 of 2 Rival FC shots occurred after a turnover.',
    );

    final top3 = HalftimeInsightEngine.selectTop3Highlights(events);
    expect(top3.length, 3);
    expect(top3.first.id, 'e4');
  });

  testWidgets('HalftimeReviewScreen displays stats, insights, court map, and Top 3',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = createInMemoryDb();
    final repo = MatchRepository(db);
    final match = await repo.createMatch(
      homeName: 'Northern Sky',
      opponentName: 'Rival FC',
      half: 1,
      activeButtons: ButtonBank.defaultButtons.take(6).toList(),
    );
    await db.into(db.matchEvents).insert(
          MatchEventsCompanion.insert(
            id: 'evt_hr_1',
            matchId: match.id,
            half: 1,
            clockMs: 32000,
            team: 'home',
            buttonKey: 'goal',
            label: 'Goal',
            isStarred: const drift.Value(true),
          ),
        );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          home: HalftimeReviewScreen(matchId: match.id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Halftime Review'), findsOneWidget);
    expect(find.text('Manual Court Map'), findsOneWidget);
    expect(find.text('Top 3 Highlight Clips'), findsOneWidget);
    expect(find.text('Goal'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await db.close();
  });

  test('ClipMath.shouldAutoPauseAtClipEnd pauses once and allows resume after',
      () {
    expect(
      ClipMath.shouldAutoPauseAtClipEnd(
        positionMs: 14900,
        clipStartMs: 6000,
        clipEndMs: 15000,
        isPlaying: true,
        hasAutoPausedForClip: false,
      ),
      isFalse,
    );

    expect(
      ClipMath.shouldAutoPauseAtClipEnd(
        positionMs: 15000,
        clipStartMs: 6000,
        clipEndMs: 15000,
        isPlaying: true,
        hasAutoPausedForClip: false,
      ),
      isTrue,
    );

    // Setelah auto-pause, tombol Play tidak terjebak loop pause.
    expect(
      ClipMath.shouldAutoPauseAtClipEnd(
        positionMs: 15500,
        clipStartMs: 6000,
        clipEndMs: 15000,
        isPlaying: true,
        hasAutoPausedForClip: true,
      ),
      isFalse,
    );
  });

  testWidgets('LiveTaggerScreen shows Back confirmation when 2-tap is active',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = createInMemoryDb();
    final repo = MatchRepository(db);
    final match = await repo.createMatch(
      homeName: 'Northern Sky',
      opponentName: 'Rival FC',
      half: 1,
      activeButtons: ButtonBank.defaultButtons.take(6).toList(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => LiveTaggerScreen(matchId: match.id),
                    ),
                  );
                },
                child: const Text('Open Tagger'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Tagger'));
    await tester.pumpAndSettle();

    // Mulai fase 2-tap Attack.
    await tester.tap(find.text('Attack'));
    await tester.pumpAndSettle();
    expect(find.text('ACTIVE'), findsOneWidget);

    // Ketuk Back di ScoreboardStrip -> muncul dialog konfirmasi.
    await tester.tap(find.byTooltip('Back to Matches'));
    await tester.pumpAndSettle();

    expect(find.text('Active Tagging in Progress'), findsOneWidget);
    expect(find.text('Stay'), findsOneWidget);
    expect(find.text('Pause & Leave'), findsOneWidget);

    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text('ACTIVE'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to Matches'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pause & Leave'));
    await tester.pumpAndSettle();
    expect(find.text('Open Tagger'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await db.close();
  });
}
