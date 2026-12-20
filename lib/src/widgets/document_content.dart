import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/editor_models.dart';

typedef LayerSelectCallback = void Function(String id);
typedef LayerMoveCallback = void Function(String id, Offset delta);
typedef LayerResizeCallback = void Function(
  String id,
  Offset position,
  Size size,
);

class DocumentContent extends StatelessWidget {
  const DocumentContent({
    super.key,
    required this.document,
    this.selectedLayerId,
    this.coordinateScale = 1,
    this.interactive = false,
    this.showSelection = true,
    this.onSelect,
    this.onMove,
    this.onResize,
  });

  final EditorDocument document;
  final String? selectedLayerId;
  final double coordinateScale;
  final bool interactive;
  final bool showSelection;
  final LayerSelectCallback? onSelect;
  final LayerMoveCallback? onMove;
  final LayerResizeCallback? onResize;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.hardEdge,
      children: [
        ColoredBox(color: document.backgroundColor),
        for (final layer in document.layers)
          if (layer.visible)
            Positioned(
              left: layer.position.dx,
              top: layer.position.dy,
              width: layer.size.width,
              height: layer.size.height,
              child: EditorLayerView(
                key: ValueKey(layer.id),
                layer: layer,
                coordinateScale: coordinateScale,
                interactive: interactive,
                selected:
                    interactive && showSelection && selectedLayerId == layer.id,
                onTap: onSelect,
                onMove: onMove,
                onResize: onResize,
              ),
            ),
      ],
    );
  }
}

class EditorLayerView extends StatefulWidget {
  const EditorLayerView({
    super.key,
    required this.layer,
    required this.coordinateScale,
    required this.interactive,
    required this.selected,
    this.onTap,
    this.onMove,
    this.onResize,
  });

  final EditorLayer layer;
  final double coordinateScale;
  final bool interactive;
  final bool selected;
  final LayerSelectCallback? onTap;
  final LayerMoveCallback? onMove;
  final LayerResizeCallback? onResize;

  @override
  State<EditorLayerView> createState() => _EditorLayerViewState();
}

class _EditorLayerViewState extends State<EditorLayerView> {
  EditorLayer? _gestureStart;
  Offset _handleDelta = Offset.zero;

  @override
  void didUpdateWidget(covariant EditorLayerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.layer.id != widget.layer.id) {
      _gestureStart = null;
      _handleDelta = Offset.zero;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.interactive
                ? () => widget.onTap?.call(widget.layer.id)
                : null,
            onScaleStart: widget.interactive ? _handleScaleStart : null,
            onScaleUpdate: widget.interactive ? _handleScaleUpdate : null,
            onScaleEnd: widget.interactive ? _handleGestureEnd : null,
            child: _buildContent(),
          ),
        ),
        if (widget.selected) ..._buildSelection(),
      ],
    );
  }

  Widget _buildContent() {
    switch (widget.layer.type) {
      case EditorLayerType.rectangle:
        return ColoredBox(color: widget.layer.color);
      case EditorLayerType.ellipse:
        return ClipOval(child: ColoredBox(color: widget.layer.color));
      case EditorLayerType.image:
        final bytes = widget.layer.imageBytes;
        if (bytes == null) return const ColoredBox(color: Color(0xFFE4E7EC));
        return Image.memory(
          bytes,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(
                Icons.broken_image_outlined,
                color: Color(0xFF667085),
              ),
            );
          },
        );
      case EditorLayerType.text:
        return Padding(
          padding: EdgeInsets.all(widget.layer.fontSize * 0.06),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: widget.layer.size.width,
              child: Text(
                widget.layer.text,
                textAlign: TextAlign.center,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: widget.layer.color,
                  fontSize: widget.layer.fontSize,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              ),
            ),
          ),
        );
    }
  }

  List<Widget> _buildSelection() {
    final scale = widget.coordinateScale;
    final handleSize = 24 / scale;
    final offset = handleSize / 2;
    return [
      Positioned.fill(
        child: IgnorePointer(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(0xFF3984FF),
                width: 2 / scale,
              ),
            ),
          ),
        ),
      ),
      Positioned(
        left: -offset,
        top: -offset,
        width: handleSize,
        height: handleSize,
        child: _buildHandle(ResizeCorner.topLeft),
      ),
      Positioned(
        right: -offset,
        top: -offset,
        width: handleSize,
        height: handleSize,
        child: _buildHandle(ResizeCorner.topRight),
      ),
      Positioned(
        left: -offset,
        bottom: -offset,
        width: handleSize,
        height: handleSize,
        child: _buildHandle(ResizeCorner.bottomLeft),
      ),
      Positioned(
        right: -offset,
        bottom: -offset,
        width: handleSize,
        height: handleSize,
        child: _buildHandle(ResizeCorner.bottomRight),
      ),
    ];
  }

  Widget _buildHandle(ResizeCorner corner) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) {
        _gestureStart = widget.layer;
        _handleDelta = Offset.zero;
      },
      onPanUpdate: (details) => _handleResize(corner, details.delta),
      onPanEnd: (_) => _handleGestureEnd(),
      child: Container(
        margin: EdgeInsets.all(4 / widget.coordinateScale),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF3984FF),
            width: 2 / widget.coordinateScale,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x33000000),
              blurRadius: 4 / widget.coordinateScale,
            ),
          ],
        ),
      ),
    );
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _gestureStart = widget.layer;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    final start = _gestureStart;
    if (start == null) return;
    if (details.pointerCount > 1 && (details.scale - 1).abs() > 0.001) {
      final size = Size(
        start.size.width * details.scale,
        start.size.height * details.scale,
      );
      final center =
          start.position + Offset(start.size.width / 2, start.size.height / 2);
      final position = center - Offset(size.width / 2, size.height / 2);
      widget.onResize?.call(start.id, position, size);
    } else {
      widget.onMove?.call(
        start.id,
        details.focalPointDelta / widget.coordinateScale,
      );
    }
  }

  void _handleResize(ResizeCorner corner, Offset frameDelta) {
    final start = _gestureStart;
    if (start == null) return;
    _handleDelta += frameDelta;
    final delta = _handleDelta / widget.coordinateScale;
    var left = start.position.dx;
    var top = start.position.dy;
    var right = left + start.size.width;
    var bottom = top + start.size.height;
    switch (corner) {
      case ResizeCorner.topLeft:
        left += delta.dx;
        top += delta.dy;
      case ResizeCorner.topRight:
        top += delta.dy;
        right += delta.dx;
      case ResizeCorner.bottomLeft:
        left += delta.dx;
        bottom += delta.dy;
      case ResizeCorner.bottomRight:
        right += delta.dx;
        bottom += delta.dy;
    }
    widget.onResize?.call(
      start.id,
      Offset(left, top),
      Size(math.max(32, right - left), math.max(32, bottom - top)),
    );
  }

  void _handleGestureEnd([dynamic details]) {
    _gestureStart = null;
    _handleDelta = Offset.zero;
  }
}

enum ResizeCorner { topLeft, topRight, bottomLeft, bottomRight }
