import 'package:material_ui/material_ui.dart';

import '../controllers/editor_controller.dart';
import '../models/editor_models.dart';
import '../models/editor_templates.dart';
import '../theme/neon_theme.dart';
import 'document_content.dart';
import 'neon_signature.dart';

class TemplateGallery extends StatelessWidget {
  const TemplateGallery({super.key, required this.controller, this.onSelected});

  final EditorController controller;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 900 ? 3 : (width >= 340 ? 2 : 1);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choisir un modèle', style: Neon.title(24)),
              const SizedBox(height: 8),
              const Text(
                'Le modèle remplace le document actuel. Vous pourrez modifier chaque calque.',
                style: TextStyle(color: Neon.muted, height: 1.4),
              ),
              const SizedBox(height: 20),
              GridView.count(
                crossAxisCount: columns,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: columns == 1 ? 1.15 : 0.74,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final template in EditorTemplates.all)
                    _TemplateCard(
                      template: template,
                      onTap: () {
                        controller.applyTemplate(template);
                        onSelected?.call();
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Center(child: NeonSignature()),
            ],
          ),
        );
      },
    );
  }
}

class _TemplateCard extends StatefulWidget {
  const _TemplateCard({required this.template, required this.onTap});

  final EditorTemplate template;
  final VoidCallback onTap;

  @override
  State<_TemplateCard> createState() => _TemplateCardState();
}

class _TemplateCardState extends State<_TemplateCard> {
  bool _highlighted = false;

  void _setHighlighted(bool value) {
    if (_highlighted != value) setState(() => _highlighted = value);
  }

  @override
  Widget build(BuildContext context) {
    final template = widget.template;
    final document = template.document;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: Neon.surfaceHigh,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _highlighted ? Neon.pink : Neon.outline,
          width: _highlighted ? 1.5 : 1,
        ),
        boxShadow: _highlighted ? Neon.glow(Neon.pink, strength: 0.7) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onHover: _setHighlighted,
          onHighlightChanged: _setHighlighted,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: Neon.background,
                  padding: const EdgeInsets.all(14),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: document.size.width,
                        height: document.size.height,
                        child: DocumentContent(document: document),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Neon.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      template.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Neon.muted,
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
