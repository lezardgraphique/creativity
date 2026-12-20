import 'dart:ui' as ui;

import 'package:creativity/main.dart';
import 'package:creativity/src/widgets/document_content.dart';
import 'package:creativity/src/widgets/editor_canvas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('ajoute un calque et applique un modèle sur grand écran', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const CreativityApp());
    await tester.pump();

    expect(find.text('Creativity'), findsOneWidget);
    await tester.tap(find.text('Texte'));
    await tester.pump();

    var content = tester.widget<DocumentContent>(find.byType(DocumentContent));
    expect(content.document.layers, hasLength(1));
    expect(content.selectedLayerId, content.document.layers.single.id);

    await tester.tap(find.text('Modèles'));
    await tester.pumpAndSettle();
    expect(find.text('Choisir un modèle'), findsOneWidget);

    final post = find.text('Post créatif');
    await tester.ensureVisible(post);
    await tester.pumpAndSettle();
    await tester.tap(post);
    await tester.pumpAndSettle();

    content = tester.widget<DocumentContent>(find.byType(DocumentContent));
    expect(content.document.layers, hasLength(4));
    expect(content.document.size, const Size(1080, 1080));
  });

  testWidgets('affiche les outils et les réglages sur écran étroit', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const CreativityApp());
    await tester.pump();

    expect(find.byType(FloatingActionButton), findsOneWidget);
    await tester.tap(find.text('Texte'));
    await tester.pump();
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();

    expect(find.text('Réglages du calque'), findsOneWidget);
    expect(find.text('Taille du texte : 65'), findsOneWidget);
  });

  testWidgets('capture un PNG à la taille logique du document', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const CreativityApp());
    await tester.pump();

    final canvas = tester.state<EditorCanvasState>(find.byType(EditorCanvas));
    final capture = canvas.capturePng();
    await tester.pump();
    final bytes = await tester.runAsync(() => capture);
    await tester.pump();

    expect(bytes, isNotNull);
    expect(bytes!.take(8), orderedEquals([137, 80, 78, 71, 13, 10, 26, 10]));

    await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 1080);
      expect(frame.image.height, 1080);
      frame.image.dispose();
    });
  });
}
