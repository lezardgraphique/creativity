import 'dart:typed_data';
import 'dart:ui';

import 'package:creativity/src/controllers/editor_controller.dart';
import 'package:creativity/src/models/editor_models.dart';
import 'package:creativity/src/models/editor_templates.dart';
import 'package:creativity/src/services/editor_platform_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeEditorPlatformService platformService;
  late EditorController controller;

  setUp(() {
    platformService = FakeEditorPlatformService();
    controller = EditorController(platformService: platformService);
  });

  tearDown(() => controller.dispose());

  test('ajoute et modifie un calque texte sélectionné', () {
    controller.addText();

    final layer = controller.selectedLayer;
    expect(layer, isNotNull);
    expect(layer!.type, EditorLayerType.text);
    expect(controller.layers, hasLength(1));

    controller.updateLayer(
      layer.id,
      text: 'Bonjour',
      color: const Color(0xFFFF6B57),
    );

    expect(controller.selectedLayer?.text, 'Bonjour');
    expect(controller.selectedLayer?.color, const Color(0xFFFF6B57));
  });

  test('borne les dimensions et la position dans le document', () {
    controller.addShape(EditorLayerType.rectangle);
    final id = controller.selectedLayerId!;

    controller.updateLayer(
      id,
      position: const Offset(-100, 5000),
      size: const Size(1, 5000),
    );

    final layer = controller.selectedLayer!;
    expect(layer.size, const Size(32, 1080));
    expect(layer.position, const Offset(0, 0));
  });

  test('réorganise et supprime les calques', () {
    controller.addShape(EditorLayerType.rectangle);
    final rectangleId = controller.selectedLayerId!;
    controller.addShape(EditorLayerType.ellipse);
    final ellipseId = controller.selectedLayerId!;

    controller.moveSelected(-1);
    expect(controller.layers.first.id, ellipseId);
    expect(controller.layers.last.id, rectangleId);

    controller.moveSelected(1);
    expect(controller.layers.last.id, ellipseId);

    controller.deleteSelected();
    expect(controller.layers, hasLength(1));
    expect(controller.layers.single.id, rectangleId);
    expect(controller.selectedLayer, isNull);
  });

  test('masque un calque sans le supprimer', () {
    controller.addText();
    final id = controller.selectedLayerId!;

    controller.toggleLayerVisibility(id);

    expect(controller.layers.single.visible, isFalse);
    expect(controller.layers, hasLength(1));
  });

  test('applique un modèle avec des identifiants uniques', () {
    controller.applyTemplate(EditorTemplates.story);

    expect(controller.document.size, const Size(1080, 1920));
    expect(controller.layers, hasLength(4));
    expect(controller.selectedLayer, isNull);

    controller.addText();
    final ids = controller.layers.map((layer) => layer.id).toSet();
    expect(ids, hasLength(controller.layers.length));
  });

  test('gère l’annulation et l’ajout d’une image', () async {
    expect(await controller.addImage(), isFalse);
    expect(controller.layers, isEmpty);

    final bytes = Uint8List.fromList([1, 2, 3]);
    platformService.bytes = bytes;

    expect(await controller.addImage(), isTrue);
    expect(controller.selectedLayer?.type, EditorLayerType.image);
    expect(controller.selectedLayer?.imageBytes, same(bytes));
  });

  test('modifie la couleur du document', () {
    controller.setBackgroundColor(const Color(0xFF172033));
    expect(controller.document.backgroundColor, const Color(0xFF172033));
  });
}

class FakeEditorPlatformService extends EditorPlatformService {
  Uint8List? bytes;

  @override
  Future<Uint8List?> pickImage() async => bytes;
}
