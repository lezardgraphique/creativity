import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/editor_controller.dart';
import '../models/editor_models.dart';
import '../models/editor_templates.dart';
import '../services/editor_platform_service.dart';
import '../services/mistral_service.dart';
import '../theme/neon_theme.dart';
import '../widgets/ai_assistant_sheet.dart';
import '../widgets/editor_canvas.dart';
import '../widgets/inspector_panel.dart';
import '../widgets/layers_panel.dart';
import '../widgets/neon_signature.dart';
import '../widgets/template_gallery.dart';

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final GlobalKey<EditorCanvasState> _canvasKey = GlobalKey();
  late final EditorPlatformService _platformService;
  late final EditorController _controller;
  final MistralService _mistral = MistralService();
  bool _isExporting = false;
  bool _isImporting = false;

  @override
  void initState() {
    super.initState();
    _platformService = EditorPlatformService();
    _controller = EditorController(platformService: _platformService);
  }

  @override
  void dispose() {
    _controller.dispose();
    _mistral.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1000;
            final busy = _isExporting || _isImporting;
            final tools = _EditorTools(
              axis: wide ? Axis.vertical : Axis.horizontal,
              busy: busy,
              onAddText: _controller.addText,
              onAddRectangle: () =>
                  _controller.addShape(EditorLayerType.rectangle),
              onAddEllipse: () => _controller.addShape(EditorLayerType.ellipse),
              onAddImage: _importImage,
              onShowTemplates: _showTemplates,
              onShowLayers: _showLayers,
              onShowAssistant: _showAssistant,
            );
            final canvas = EditorCanvas(
              key: _canvasKey,
              controller: _controller,
              document: _controller.document,
            );
            return Scaffold(
              appBar: AppBar(
                titleSpacing: 16,
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Neon.pink,
                        shape: BoxShape.circle,
                        boxShadow: Neon.glow(Neon.pink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text('Creativity'),
                  ],
                ),
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(1),
                  child: _NeonLine(),
                ),
                actions: [
                  IconButton(
                    tooltip: 'Nouveau document',
                    onPressed: busy ? null : _newDocument,
                    icon: const Icon(Icons.note_add_outlined),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: IconButton(
                      tooltip: 'Exporter en PNG',
                      onPressed: busy ? null : _exportPng,
                      icon: _isExporting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.ios_share_outlined),
                    ),
                  ),
                ],
              ),
              body: SafeArea(
                child: wide
                    ? Row(
                        children: [
                          tools,
                          const _NeonLine(vertical: true),
                          Expanded(child: canvas),
                          const VerticalDivider(width: 1),
                          SizedBox(
                            width: 320,
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 380,
                                  child: InspectorPanel(
                                    controller: _controller,
                                  ),
                                ),
                                const Divider(height: 1),
                                Expanded(
                                  child: LayersPanel(controller: _controller),
                                ),
                                const Divider(height: 1),
                                const NeonSignature(),
                              ],
                            ),
                          ),
                        ],
                      )
                    : canvas,
              ),
              bottomNavigationBar: wide
                  ? null
                  : SafeArea(
                      top: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [const _NeonLine(), tools],
                      ),
                    ),
              floatingActionButton: wide
                  ? null
                  : FloatingActionButton.extended(
                      onPressed: busy ? null : _showInspector,
                      icon: const Icon(Icons.tune),
                      label: const Text('Réglages'),
                    ),
            );
          },
        );
      },
    );
  }

  Future<void> _importImage() async {
    if (_isImporting) return;
    setState(() => _isImporting = true);
    try {
      await _controller.addImage();
    } on PlatformException catch (error) {
      _showMessage(error.message ?? 'Import de l’image impossible.');
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  Future<void> _exportPng() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final bytes = await _canvasKey.currentState?.capturePng();
      if (bytes == null) {
        throw StateError('Le canvas n’est pas prêt à être exporté.');
      }
      await _platformService.sharePng(bytes);
      _showMessage(
        kIsWeb ? 'Export PNG téléchargé.' : 'Export PNG prêt à être partagé.',
      );
    } on PlatformException catch (error) {
      _showMessage(error.message ?? 'Export PNG impossible.');
    } on StateError catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _newDocument() async {
    if (_controller.document.layers.isNotEmpty) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Créer un nouveau document ?'),
            content: const Text('Le document actuel sera remplacé.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Continuer'),
              ),
            ],
          );
        },
      );
      if (confirmed != true) return;
    }
    _controller.applyTemplate(EditorTemplates.blank);
  }

  Future<void> _showTemplates() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.86,
            child: TemplateGallery(
              controller: _controller,
              onSelected: () => Navigator.pop(context),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showLayers() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.55,
            child: LayersPanel(controller: _controller),
          ),
        );
      },
    );
  }

  Future<void> _showAssistant() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.86,
            child: AiAssistantSheet(
              controller: _controller,
              service: _mistral,
              onApplied: () {
                Navigator.pop(context);
                _showMessage('Proposition de Mistral appliquée.');
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _showInspector() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.66,
            child: InspectorPanel(controller: _controller),
          ),
        );
      },
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _EditorTools extends StatelessWidget {
  const _EditorTools({
    required this.axis,
    required this.busy,
    required this.onAddText,
    required this.onAddRectangle,
    required this.onAddEllipse,
    required this.onAddImage,
    required this.onShowTemplates,
    required this.onShowLayers,
    required this.onShowAssistant,
  });

  final Axis axis;
  final bool busy;
  final VoidCallback onAddText;
  final VoidCallback onAddRectangle;
  final VoidCallback onAddEllipse;
  final VoidCallback onAddImage;
  final VoidCallback onShowTemplates;
  final VoidCallback onShowLayers;
  final VoidCallback onShowAssistant;

  @override
  Widget build(BuildContext context) {
    final items = [
      _ToolItem('Mistral', Icons.auto_awesome, onShowAssistant, accent: true),
      _ToolItem('Texte', Icons.text_fields, onAddText),
      _ToolItem('Rectangle', Icons.crop_square, onAddRectangle),
      _ToolItem('Ellipse', Icons.circle_outlined, onAddEllipse),
      _ToolItem('Image', Icons.image_outlined, onAddImage),
      _ToolItem('Modèles', Icons.dashboard_outlined, onShowTemplates),
      _ToolItem('Calques', Icons.layers_outlined, onShowLayers),
    ];
    final vertical = axis == Axis.vertical;
    return Container(
      width: vertical ? 92 : null,
      height: vertical ? null : 84,
      color: Neon.surface,
      child: ListView.builder(
        scrollDirection: axis,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _ToolButton(item: item, enabled: !busy);
        },
      ),
    );
  }
}

class _ToolItem {
  const _ToolItem(this.label, this.icon, this.onTap, {this.accent = false});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool accent;
}

/// Fin filet lumineux rose → cyan qui sépare les zones.
class _NeonLine extends StatelessWidget {
  const _NeonLine({this.vertical = false});

  final bool vertical;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: vertical ? 1 : double.infinity,
      height: vertical ? double.infinity : 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
          end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
          colors: [
            Neon.pink.withValues(alpha: 0.8),
            Neon.violet.withValues(alpha: 0.5),
            Neon.cyan.withValues(alpha: 0.8),
          ],
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({required this.item, required this.enabled});

  final _ToolItem item;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final color = item.accent ? Neon.pink : Neon.cyan;
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Tooltip(
        message: item.label,
        child: InkWell(
          onTap: enabled ? item.onTap : null,
          borderRadius: BorderRadius.circular(14),
          splashColor: color.withValues(alpha: 0.2),
          child: Opacity(
            opacity: enabled ? 1 : 0.4,
            child: SizedBox(
              width: 70,
              height: 70,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: item.accent
                          ? Neon.pink.withValues(alpha: 0.16)
                          : Neon.background,
                      border: Border.all(
                        color: color.withValues(alpha: item.accent ? 0.9 : 0.35),
                      ),
                      boxShadow: item.accent
                          ? Neon.glow(Neon.pink, strength: 0.6)
                          : null,
                    ),
                    child: Icon(item.icon, size: 22, color: color),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: item.accent ? Neon.pink : Neon.text,
                      fontWeight: item.accent
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
