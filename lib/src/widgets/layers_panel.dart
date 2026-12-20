import 'package:material_ui/material_ui.dart';

import '../controllers/editor_controller.dart';
import '../models/editor_models.dart';

class LayersPanel extends StatelessWidget {
  const LayersPanel({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final layers = controller.layers.reversed.toList();
        return Material(
          color: const Color(0xFFFFFFFF),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Calques',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text('${layers.length}'),
                  ],
                ),
              ),
              Expanded(
                child: layers.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Ajoutez du texte, une forme ou une image pour créer votre premier calque.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF667085)),
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: layers.length,
                        itemBuilder: (context, index) {
                          final layer = layers[index];
                          final selected =
                              layer.id == controller.selectedLayerId;
                          return ListTile(
                            selected: selected,
                            selectedTileColor: const Color(0xFFEAF2FF),
                            leading: Icon(_iconForLayer(layer.type)),
                            title: Text(
                              layer.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(_labelForLayer(layer.type)),
                            onTap: () => controller.selectLayer(layer.id),
                            trailing: IconButton(
                              tooltip: layer.visible ? 'Masquer' : 'Afficher',
                              onPressed: () =>
                                  controller.toggleLayerVisibility(layer.id),
                              icon: Icon(
                                layer.visible
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _iconForLayer(EditorLayerType type) {
    switch (type) {
      case EditorLayerType.text:
        return Icons.text_fields;
      case EditorLayerType.rectangle:
        return Icons.crop_square;
      case EditorLayerType.ellipse:
        return Icons.circle_outlined;
      case EditorLayerType.image:
        return Icons.image_outlined;
    }
  }

  String _labelForLayer(EditorLayerType type) {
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
}
