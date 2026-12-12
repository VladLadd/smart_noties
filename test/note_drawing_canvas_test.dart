import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_noties/models/note_drawing_model.dart';
import 'package:smart_noties/widgets/note_drawing_canvas.dart';

void main() {
  const original = NoteDrawing(canvasAspectRatio: 0.5, strokes: [
    DrawingStroke(color: Colors.red, width: 0.02, points: [
      DrawingPoint(x: 0.2, y: 0.5),
      DrawingPoint(x: 0.8, y: 0.5),
    ]),
  ]);

  testWidgets('Палитра и рост содержимого не сдвигают сохранённый штрих',
      (tester) async {
    final key = GlobalKey();
    Future<void> check(double height, {bool editable = false}) async {
      await tester.pumpWidget(MaterialApp(
          home: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: 200,
              height: height,
              child: NoteDrawingCanvas(drawing: original, readOnly: !editable),
            )),
      )));
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = (await tester.runAsync(() => boundary.toImage()))!;
      final bytes = await tester
          .runAsync(() => image.toByteData(format: ui.ImageByteFormat.rawRgba));
      // Штрих остаётся на y=200 при любой высоте холста.
      final offset = (200 * image.width + 100) * 4;
      expect(bytes!.getUint8(offset), 244);
      expect(bytes.getUint8(offset + 1), 67);
      expect(bytes.getUint8(offset + 3), 255);
      image.dispose();
    }

    await check(400);
    await check(300, editable: true);
    await check(500);
  });

  testWidgets('Новый штрих после роста холста не меняет старые координаты',
      (tester) async {
    NoteDrawing? changed;
    await tester.pumpWidget(MaterialApp(
        home: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
          width: 200,
          height: 500,
          child: NoteDrawingCanvas(
            drawing: original,
            readOnly: false,
            onChanged: (value) => changed = value,
          )),
    )));
    final origin = tester.getTopLeft(find.byType(NoteDrawingCanvas));
    final gesture = await tester.startGesture(origin + const Offset(50, 450));
    await gesture.moveBy(const Offset(30, 0));
    await gesture.up();
    expect(changed, isNotNull);
    final restored = NoteDrawing.decode(changed!.encode());
    final height = 200 / restored.canvasAspectRatio;
    expect(restored.strokes.first.points.first.y * height, closeTo(200, 0.001));
    expect(restored.strokes.last.points.first.y * height, closeTo(450, 0.001));

    // Ластик использует ту же систему координат после изменения высоты.
    await tester.pumpWidget(MaterialApp(
        home: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
          width: 200,
          height: 350,
          child: NoteDrawingCanvas(
            drawing: restored,
            readOnly: false,
            tool: DrawingTool.eraser,
            onChanged: (value) => changed = value,
          )),
    )));
    final eraser = await tester.startGesture(origin + const Offset(40, 200));
    await eraser.moveBy(const Offset(2, 0));
    await eraser.up();
    expect(changed!.strokes, hasLength(1));
    expect(
        changed!.strokes.single.points.first.y * height, closeTo(450, 0.001));
  });
}
