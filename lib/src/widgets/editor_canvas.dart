import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/editor_controller.dart';
import '../models/editor_models.dart';
import 'document_content.dart';

class EditorCanvas extends StatefulWidget {
  const EditorCanvas({
    super.key,
    required this.controller,
    required this.document,
  });

  final EditorController controller;
  final EditorDocument document;

  @override
  State<EditorCanvas> createState() => EditorCanvasState();
}

class EditorCanvasState extends State<EditorCanvas> {
  final GlobalKey _repaintKey = GlobalKey();
  final TransformationController _transformationController =
      TransformationController();
  double _zoom = 1;
  bool _isCapturing = false;

  @override
  void didUpdateWidget(covariant EditorCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.document.size != widget.document.size) {
      _resetZoom();
    }
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  Future<Uint8List?> capturePng() async {
    final renderObject = _repaintKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) return null;
    setState(() => _isCapturing = true);
    ui.Image? image;
    try {
      await WidgetsBinding.instance.endOfFrame;
      image = await renderObject.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } finally {
      image?.dispose();
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final document = widget.document;
        final availableWidth = math.max(1.0, constraints.maxWidth - 32);
        final availableHeight = math.max(1.0, constraints.maxHeight - 32);
        final scale = math.min(
          availableWidth / document.size.width,
          availableHeight / document.size.height,
        );
        return Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0xFFE9EDF3),
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  minScale: 1,
                  maxScale: 6,
                  boundaryMargin: const EdgeInsets.all(120),
                  onInteractionEnd: (_) {
                    setState(() {
                      _zoom = _transformationController.value
                          .getMaxScaleOnAxis();
                    });
                  },
                  child: Center(
                    child: Container(
                      width: document.size.width * scale,
                      height: document.size.height * scale,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFFFFF),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x24000000),
                            blurRadius: 24,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: SizedBox(
                          width: document.size.width,
                          height: document.size.height,
                          child: RepaintBoundary(
                            key: _repaintKey,
                            child: DocumentContent(
                              document: document,
                              selectedLayerId:
                                  widget.controller.selectedLayerId,
                              coordinateScale: scale * _zoom,
                              interactive: true,
                              showSelection: !_isCapturing,
                              onSelect: widget.controller.selectLayer,
                              onMove: _moveLayer,
                              onResize: _resizeLayer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xE6FFFFFF),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(color: Color(0x1F000000), blurRadius: 12),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text('${_zoom.toStringAsFixed(1)}×'),
                    ),
                    IconButton(
                      tooltip: 'Réinitialiser le zoom',
                      onPressed: () => setState(_resetZoom),
                      icon: const Icon(Icons.fit_screen_outlined),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _moveLayer(String id, Offset delta) {
    final layer = _layerById(id);
    if (layer == null) return;
    widget.controller.updateLayer(id, position: layer.position + delta);
  }

  void _resizeLayer(String id, Offset position, Size size) {
    widget.controller.updateLayer(id, position: position, size: size);
  }

  EditorLayer? _layerById(String id) {
    for (final layer in widget.controller.document.layers) {
      if (layer.id == id) return layer;
    }
    return null;
  }

  void _resetZoom() {
    final matrix = _transformationController.value;
    matrix.setIdentity();
    _transformationController.value = matrix;
    _zoom = 1;
  }
}
