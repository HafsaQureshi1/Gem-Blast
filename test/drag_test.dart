import 'package:block_puzzle/main.dart';
import 'package:block_puzzle/sound.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('dragging a piece onto the empty board places it', (tester) async {
    kUseGoogleFonts = false;
    Sfx.disabled = true;
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: GameScreen()));
    await tester.pumpAndSettle();

    final piece = find.byType(PieceView).first;
    final start = tester.getCenter(piece);
    // The board is the big square container.
    final board = tester.getRect(find.byWidgetPredicate(
        (w) => w is Container && w.padding == const EdgeInsets.all(8)));
    final target = board.center + const Offset(0, 120);
    final gesture = await tester.startGesture(start);
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset.lerp(start, target, i / 10)!);
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(PieceView), findsNWidgets(2));
  });
}
