import 'dart:io';
import 'dart:ui' as ui;

import 'package:block_puzzle/main.dart';
import 'package:block_puzzle/sound.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Renders README screenshots to PNG. Does nothing unless SNAPSHOT_DIR is set.
/// Optional FONT_DIR: Flutter's material_fonts folder, so text and icons render
/// for real instead of as boxes.
///
///   SNAPSHOT_DIR=screenshots FONT_DIR=FLUTTER_SDK/bin/cache/artifacts/material_fonts flutter test test/snapshot_test.dart
Future<void> _loadFonts(String fontDir) async {
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(File('$fontDir/$name').readAsBytesSync());
  final roboto = FontLoader('Roboto');
  for (final f in ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf', 'roboto-black.ttf']) {
    roboto.addFont(read(f));
  }
  await roboto.load();
  await (FontLoader('MaterialIcons')..addFont(read('materialicons-regular.otf'))).load();
}

/// A game well under way: a half-filled board (digits are block colours,
/// '-' is empty) and three pieces in the tray (shape:colour).
const _board = '0123-456'
    '45--0123'
    '--34--56'
    '6012345-'
    '--------'
    '12----34'
    '5612--01'
    '23450---';
const _sampleGame = '2380|2|$_board|10:4,15:0,19:3';

void main() {
  final dir = Platform.environment['SNAPSHOT_DIR'];
  final fontDir = Platform.environment['FONT_DIR'];

  Future<void> shoot(WidgetTester tester, Widget app, String name) async {
    if (fontDir != null) await tester.runAsync(() => _loadFonts(fontDir));
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: app));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(dir!).createSync(recursive: true);
      File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  setUp(() {
    kUseGoogleFonts = false;
    Sfx.disabled = true;
  });

  testWidgets('snapshot: menu', (tester) async {
    if (dir == null) return;
    SharedPreferences.setMockInitialValues({'flutter.best': 5120, 'flutter.game': _sampleGame});
    await shoot(tester, const BlockPuzzleApp(), 'menu');
  });

  testWidgets('snapshot: game', (tester) async {
    if (dir == null) return;
    SharedPreferences.setMockInitialValues({'flutter.best': 5120, 'flutter.game': _sampleGame});
    await shoot(tester, const MaterialApp(debugShowCheckedModeBanner: false, home: GameScreen()), 'game');
  });
}
