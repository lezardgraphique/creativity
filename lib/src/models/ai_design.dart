import 'dart:ui';

import 'editor_models.dart';

/// Transforme la réponse JSON de Mistral en document éditable.
///
/// Les valeurs sont vérifiées et ramenées dans le cadre du document :
/// une réponse incomplète donne quand même un document utilisable.
EditorDocument parseAiDesign(Map<String, dynamic> json, Size size) {
  final background =
      parseHexColor(json['backgroundColor']) ?? const Color(0xFF0B0B14);
  final rawLayers = json['layers'];
  final layers = <EditorLayer>[];
  if (rawLayers is List) {
    for (final raw in rawLayers.take(12)) {
      if (raw is! Map) continue;
      final layer = _parseLayer(raw, size, layers.length);
      if (layer != null) layers.add(layer);
    }
  }
  return EditorDocument(
    size: size,
    backgroundColor: background,
    layers: List.unmodifiable(layers),
  );
}

EditorLayer? _parseLayer(Map<dynamic, dynamic> raw, Size size, int index) {
  final type = switch (raw['type']) {
    'text' => EditorLayerType.text,
    'rectangle' => EditorLayerType.rectangle,
    'ellipse' => EditorLayerType.ellipse,
    _ => null,
  };
  if (type == null) return null;
  final text = raw['text'] is String ? (raw['text'] as String).trim() : '';
  if (type == EditorLayerType.text && text.isEmpty) return null;

  final width = _number(raw['width'], size.width * 0.5)
      .clamp(32.0, size.width)
      .toDouble();
  final height = _number(raw['height'], size.height * 0.2)
      .clamp(32.0, size.height)
      .toDouble();
  final x = _number(raw['x'], (size.width - width) / 2)
      .clamp(0.0, size.width - width)
      .toDouble();
  final y = _number(raw['y'], (size.height - height) / 2)
      .clamp(0.0, size.height - height)
      .toDouble();
  final name = raw['name'] is String && (raw['name'] as String).trim().isNotEmpty
      ? (raw['name'] as String).trim()
      : _defaultName(type);

  return EditorLayer(
    id: 'ai-$index',
    type: type,
    name: name,
    position: Offset(x, y),
    size: Size(width, height),
    color: parseHexColor(raw['color']) ?? const Color(0xFFFF2D95),
    text: text,
    fontSize: _number(raw['fontSize'], 48).clamp(8.0, 240.0).toDouble(),
  );
}

double _number(Object? value, double fallback) {
  if (value is num && value.isFinite) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

String _defaultName(EditorLayerType type) {
  switch (type) {
    case EditorLayerType.text:
      return 'Texte';
    case EditorLayerType.rectangle:
      return 'Rectangle';
    case EditorLayerType.ellipse:
      return 'Ellipse';
    case EditorLayerType.image:
      return 'Image';
  }
}

/// Lit une couleur « #RRGGBB » ou « #AARRGGBB ».
Color? parseHexColor(Object? value) {
  if (value is! String) return null;
  var hex = value.trim().replaceFirst('#', '');
  if (hex.length == 3) {
    hex = hex.split('').map((c) => '$c$c').join();
  }
  if (hex.length == 6) hex = 'FF$hex';
  if (hex.length != 8) return null;
  final parsed = int.tryParse(hex, radix: 16);
  return parsed == null ? null : Color(parsed);
}
