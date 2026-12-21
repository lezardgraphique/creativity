import 'package:material_ui/material_ui.dart';

import '../controllers/editor_controller.dart';
import '../models/editor_models.dart';
import '../theme/neon_theme.dart';

const List<Color> editorColors = [
  Color(0xFF0B0B14),
  Color(0xFFFF2D95),
  Color(0xFF00E5FF),
  Color(0xFF9B5CFF),
  Color(0xFFF2F2FA),
  Color(0xFF172033),
  Color(0xFFFFFFFF),
  Color(0xFFFF6B57),
  Color(0xFF6C5CE7),
  Color(0xFF16A085),
  Color(0xFFF4B942),
  Color(0xFF3984FF),
  Color(0xFF667085),
];

class InspectorPanel extends StatelessWidget {
  const InspectorPanel({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final layer = controller.selectedLayer;
        return ColoredBox(
          color: Neon.surface,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                layer == null ? 'Document' : 'Réglages du calque',
                style: Neon.title(18),
              ),
              const SizedBox(height: 16),
              if (layer == null)
                ..._buildDocumentSettings()
              else
                ..._buildLayerSettings(layer),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildDocumentSettings() {
    return [
      Text(
        '${controller.document.size.width.round()} × ${controller.document.size.height.round()} px',
        style: const TextStyle(color: Neon.muted),
      ),
      const SizedBox(height: 20),
      const Text('Couleur d’arrière-plan'),
      const SizedBox(height: 12),
      ColorSwatches(
        selectedColor: controller.document.backgroundColor,
        onChanged: controller.setBackgroundColor,
      ),
      const SizedBox(height: 24),
      const Text(
        'Sélectionnez un élément sur le canvas pour modifier sa couleur, son texte ou sa taille.',
        style: TextStyle(color: Neon.muted, height: 1.4),
      ),
    ];
  }

  List<Widget> _buildLayerSettings(EditorLayer layer) {
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              layer.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const Text('Visible'),
          Switch(
            value: layer.visible,
            onChanged: (value) =>
                controller.updateLayer(layer.id, visible: value),
          ),
        ],
      ),
      if (layer.type == EditorLayerType.text) ...[
        const SizedBox(height: 16),
        TextFormField(
          key: ValueKey('text-${layer.id}'),
          initialValue: layer.text,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Texte',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => controller.updateLayer(layer.id, text: value),
        ),
        const SizedBox(height: 16),
        Text('Taille du texte : ${layer.fontSize.round()}'),
        Slider(
          value: layer.fontSize.clamp(8.0, 240.0),
          min: 8,
          max: 240,
          divisions: 29,
          label: layer.fontSize.round().toString(),
          onChanged: (value) =>
              controller.updateLayer(layer.id, fontSize: value),
        ),
      ],
      if (layer.type != EditorLayerType.image) ...[
        const SizedBox(height: 12),
        const Text('Couleur'),
        const SizedBox(height: 12),
        ColorSwatches(
          selectedColor: layer.color,
          onChanged: (color) => controller.updateLayer(layer.id, color: color),
        ),
      ],
      const SizedBox(height: 20),
      Text(
        'Taille : ${layer.size.width.round()} × ${layer.size.height.round()} px',
        style: const TextStyle(color: Neon.muted),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: controller.canMoveSelectedUp
                  ? () => controller.moveSelected(1)
                  : null,
              icon: const Icon(Icons.arrow_upward),
              label: const Text('Monter'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: controller.canMoveSelectedDown
                  ? () => controller.moveSelected(-1)
                  : null,
              icon: const Icon(Icons.arrow_downward),
              label: const Text('Descendre'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      TextButton.icon(
        onPressed: controller.deleteSelected,
        icon: const Icon(Icons.delete_outline, color: Neon.danger),
        label: const Text(
          'Supprimer le calque',
          style: TextStyle(color: Neon.danger),
        ),
      ),
    ];
  }
}

class ColorSwatches extends StatelessWidget {
  const ColorSwatches({
    super.key,
    required this.selectedColor,
    required this.onChanged,
  });

  final Color selectedColor;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final color in editorColors)
          Semantics(
            button: true,
            label: 'Couleur ${color.toARGB32().toRadixString(16)}',
            child: InkWell(
              onTap: () => onChanged(color),
              customBorder: const CircleBorder(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color == selectedColor ? Neon.pink : Neon.outline,
                    width: color == selectedColor ? 3 : 1,
                  ),
                  boxShadow: color == selectedColor
                      ? Neon.glow(Neon.pink, strength: 0.6)
                      : null,
                ),
                child: color == selectedColor
                    ? Icon(
                        Icons.check,
                        size: 20,
                        color: color.computeLuminance() > 0.45
                            ? const Color(0xFF172033)
                            : const Color(0xFFFFFFFF),
                      )
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
