import 'dart:typed_data';
import 'dart:ui';

enum EditorLayerType { text, rectangle, ellipse, image }

class EditorLayer {
  const EditorLayer({
    required this.id,
    required this.type,
    this.name = 'Calque',
    this.position = Offset.zero,
    this.size = const Size(240, 120),
    this.color = const Color(0xFF172033),
    this.text = '',
    this.fontSize = 48,
    this.imageBytes,
    this.visible = true,
  });

  final String id;
  final EditorLayerType type;
  final String name;
  final Offset position;
  final Size size;
  final Color color;
  final String text;
  final double fontSize;
  final Uint8List? imageBytes;
  final bool visible;

  EditorLayer copyWith({
    String? id,
    String? name,
    Offset? position,
    Size? size,
    Color? color,
    String? text,
    double? fontSize,
    Uint8List? imageBytes,
    bool? visible,
  }) {
    return EditorLayer(
      id: id ?? this.id,
      type: type,
      name: name ?? this.name,
      position: position ?? this.position,
      size: size ?? this.size,
      color: color ?? this.color,
      text: text ?? this.text,
      fontSize: fontSize ?? this.fontSize,
      imageBytes: imageBytes ?? this.imageBytes,
      visible: visible ?? this.visible,
    );
  }
}

class EditorDocument {
  const EditorDocument({
    this.size = const Size(1080, 1080),
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.layers = const [],
  });

  final Size size;
  final Color backgroundColor;
  final List<EditorLayer> layers;

  EditorDocument copyWith({
    Size? size,
    Color? backgroundColor,
    List<EditorLayer>? layers,
  }) {
    return EditorDocument(
      size: size ?? this.size,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      layers: layers ?? this.layers,
    );
  }
}

class EditorTemplate {
  const EditorTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.document,
  });

  final String id;
  final String name;
  final String description;
  final EditorDocument document;
}
