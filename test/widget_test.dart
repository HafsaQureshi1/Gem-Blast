import 'package:block_puzzle/main.dart';
import 'package:block_puzzle/sound.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    kUseGoogleFonts = false;
    Sfx.disabled = true;
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home screen opens a game with three pieces', (tester) async {
    await tester.pumpWidget(const BlockPuzzleApp());
    await tester.pumpAndSettle();
    expect(find.text('High Scores'), findsOneWidget);

    await tester.tap(find.text('High Scores'));
    await tester.pumpAndSettle();
    expect(find.text('No scores yet'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    expect(find.byType(PieceView), findsNWidgets(3));
  });

  testWidgets('a saved board and tray come back', (tester) async {
    // Saved: score 57, combo 1, a full top row except the last cell, two
    // pieces left in the tray (a single block and a 2x2 square).
    final board = '0000000-${'-' * 56}';
    SharedPreferences.setMockInitialValues({
      'flutter.game': '57|1|$board|0:3,-,9:4',
    });
    await tester.pumpWidget(const MaterialApp(home: GameScreen()));
    await tester.pumpAndSettle();
    expect(find.text('57'), findsOneWidget);
    expect(find.byType(PieceView), findsNWidgets(2));
    expect(find.byType(Block), findsNWidgets(7 + 1 + 4));
  });

  testWidgets('the menu says Continue when a game is saved', (tester) async {
    SharedPreferences.setMockInitialValues({
      'flutter.game': '0|0|${'-' * 64}|0:1,0:2,0:3',
    });
    await tester.pumpWidget(const BlockPuzzleApp());
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('game fits a small phone screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: GameScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
