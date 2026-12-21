import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../models/editor_models.dart';
import '../models/editor_templates.dart';
import '../services/editor_platform_service.dart';

class EditorController extends ChangeNotifier {
  EditorController({
    EditorPlatformService? platformService,
    EditorDocument? initialDocument,
  }) : _platformService = platformService ?? EditorPlatformService(),
       _document = initialDocument ?? EditorTemplates.blank.document;

  final EditorPlatformService _platformService;
  EditorDocument _document;
  String? _selectedLayerId;
  int _nextLayerId = 1;

  EditorDocument get document => _document;
  List<EditorLayer> get layers => List.unmodifiable(_document.layers);
  String? get selectedLayerId => _selectedLayerId;

  EditorLayer? get selectedLayer {
    final id = _selectedLayerId;
    if (id == null) return null;
    for (final layer in _document.layers) {
      if (layer.id == id) return layer;
    }
    return null;
  }

  int get selectedIndex {
    final id = _selectedLayerId;
    if (id == null) return -1;
    return _document.layers.indexWhere((layer) => layer.id == id);
  }

  bool get canMoveSelectedUp {
    final index = selectedIndex;
    return index >= 0 && index < _document.layers.length - 1;
  }

  bool get canMoveSelectedDown => selectedIndex > 0;

  void selectLayer(String? id) {
    if (id != null && !_document.layers.any((layer) => layer.id == id)) {
      return;
    }
    if (_selectedLayerId == id) return;
    _selectedLayerId = id;
    notifyListeners();
  }

  void addText() {
    final size = Size(
      _document.size.width * 0.72,
      _document.size.height * 0.18,
    );
    _addLayer(
      EditorLayer(
        id: _createId(),
        type: EditorLayerType.text,
        name: 'Texte',
        position: _centeredPosition(size),
        size: size,
        text: 'Votre texte',
        fontSize: (_document.size.width * 0.06).clamp(32.0, 120.0).toDouble(),
        color: const Color(0xFF172033),
      ),
    );
  }

  void addShape(EditorLayerType type) {
    assert(
      type == EditorLayerType.rectangle || type == EditorLayerType.ellipse,
    );
    final side = _document.size.shortestSide * 0.36;
    final size = Size(side, side);
    _addLayer(
      EditorLayer(
        id: _createId(),
        type: type,
        name: type == EditorLayerType.ellipse ? 'Ellipse' : 'Rectangle',
        position: _centeredPosition(size),
        size: size,
        color: const Color(0xFFFF6B57),
      ),
    );
  }

  Future<bool> addImage() async {
    final bytes = await _platformService.pickImage();
    if (bytes == null || bytes.isEmpty) return false;
    final side = _document.size.shortestSide * 0.52;
    final size = Size(side, side);
    _addLayer(
      EditorLayer(
        id: _createId(),
        type: EditorLayerType.image,
        name: 'Image',
        position: _centeredPosition(size),
        size: size,
        imageBytes: bytes,
      ),
    );
    return true;
  }

  void updateLayer(
    String id, {
    Offset? position,
    Size? size,
    Color? color,
    String? text,
    double? fontSize,
    String? name,
    bool? visible,
  }) {
    final index = _document.layers.indexWhere((layer) => layer.id == id);
    if (index == -1) return;
    final current = _document.layers[index];
    final requestedSize = size ?? current.size;
    final width = requestedSize.width
        .clamp(32.0, _document.size.width)
        .toDouble();
    final height = requestedSize.height
        .clamp(32.0, _document.size.height)
        .toDouble();
    final updatedSize = Size(width, height);
    final requestedPosition = position ?? current.position;
    final x = requestedPosition.dx
        .clamp(0.0, _document.size.width - width)
        .toDouble();
    final y = requestedPosition.dy
        .clamp(0.0, _document.size.height - height)
        .toDouble();
    final updated = current.copyWith(
      position: Offset(x, y),
      size: updatedSize,
      color: color,
      text: text,
      fontSize: fontSize?.clamp(8.0, 240.0).toDouble(),
      name: name,
      visible: visible,
    );
    final updatedLayers = List<EditorLayer>.of(_document.layers);
    updatedLayers[index] = updated;
    _document = _document.copyWith(layers: List.unmodifiable(updatedLayers));
    notifyListeners();
  }

  void moveSelected(int offset) {
    final index = selectedIndex;
    if (index == -1) return;
    final destination = (index + offset)
        .clamp(0, _document.layers.length - 1)
        .toInt();
    if (destination == index) return;
    final updatedLayers = List<EditorLayer>.of(_document.layers);
    final layer = updatedLayers.removeAt(index);
    updatedLayers.insert(destination, layer);
    _document = _document.copyWith(layers: List.unmodifiable(updatedLayers));
    notifyListeners();
  }

  void deleteSelected() {
    final index = selectedIndex;
    if (index == -1) return;
    final updatedLayers = List<EditorLayer>.of(_document.layers)
      ..removeAt(index);
    _document = _document.copyWith(layers: List.unmodifiable(updatedLayers));
    _selectedLayerId = null;
    notifyListeners();
  }

  void toggleLayerVisibility(String id) {
    final index = _document.layers.indexWhere((layer) => layer.id == id);
    if (index == -1) return;
    final layer = _document.layers[index];
    updateLayer(id, visible: !layer.visible);
  }

  void setBackgroundColor(Color color) {
    _document = _document.copyWith(backgroundColor: color);
    notifyListeners();
  }

  void applyTemplate(EditorTemplate template) => applyDocument(template.document);

  /// Remplace le document (modèle ou proposition de l'assistant).
  void applyDocument(EditorDocument document) {
    final updatedLayers = document.layers
        .map((layer) => layer.copyWith(id: _createId()))
        .toList();
    _document = EditorDocument(
      size: document.size,
      backgroundColor: document.backgroundColor,
      layers: List.unmodifiable(updatedLayers),
    );
    _selectedLayerId = null;
    notifyListeners();
  }

  String _createId() => 'layer-${_nextLayerId++}';

  Offset _centeredPosition(Size size) {
    return Offset(
      (_document.size.width - size.width) / 2,
      (_document.size.height - size.height) / 2,
    );
  }

  void _addLayer(EditorLayer layer) {
    _document = _document.copyWith(
      layers: List.unmodifiable([..._document.layers, layer]),
    );
    _selectedLayerId = layer.id;
    notifyListeners();
  }
}
