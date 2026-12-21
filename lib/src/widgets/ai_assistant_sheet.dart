import 'package:material_ui/material_ui.dart';

import '../controllers/editor_controller.dart';
import '../models/editor_models.dart';
import '../services/mistral_service.dart';
import '../theme/neon_theme.dart';
import 'document_content.dart';

/// Panneau de l'assistant Mistral : créer un visuel ou réécrire un texte.
class AiAssistantSheet extends StatefulWidget {
  const AiAssistantSheet({
    super.key,
    required this.controller,
    required this.service,
    this.onApplied,
  });

  final EditorController controller;
  final MistralService service;
  final VoidCallback? onApplied;

  @override
  State<AiAssistantSheet> createState() => _AiAssistantSheetState();
}

enum _AiMode { design, rewrite }

class _AiAssistantSheetState extends State<AiAssistantSheet> {
  static const _designIdeas = [
    'Affiche soirée électro néon',
    'Post promo -20 % ce week-end',
    'Annonce d’expo photo',
    'Citation inspirante minimaliste',
  ];
  static const _rewriteIdeas = [
    'Plus percutant',
    'Plus court',
    'Ton humoristique',
    'En anglais',
  ];

  final TextEditingController _promptController = TextEditingController();
  late _AiMode _mode;
  bool _loading = false;
  String? _error;
  EditorDocument? _proposal;
  String? _rewrittenText;

  EditorLayer? get _textLayer {
    final layer = widget.controller.selectedLayer;
    return layer?.type == EditorLayerType.text ? layer : null;
  }

  @override
  void initState() {
    super.initState();
    _mode = _textLayer != null ? _AiMode.rewrite : _AiMode.design;
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    if (_loading) return;
    final prompt = _promptController.text.trim();
    if (_mode == _AiMode.design && prompt.isEmpty) {
      setState(() => _error = 'Décris le visuel que tu veux obtenir.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _proposal = null;
      _rewrittenText = null;
    });
    try {
      if (_mode == _AiMode.design) {
        final document = await widget.service.generateDesign(
          prompt,
          widget.controller.document.size,
        );
        if (mounted) setState(() => _proposal = document);
      } else {
        final layer = _textLayer;
        if (layer == null) return;
        final text = await widget.service.rewriteText(layer.text, prompt);
        if (mounted) setState(() => _rewrittenText = text);
      }
    } on MistralException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _apply() {
    final proposal = _proposal;
    final text = _rewrittenText;
    final layer = _textLayer;
    if (proposal != null) {
      widget.controller.applyDocument(proposal);
    } else if (text != null && layer != null) {
      widget.controller.updateLayer(layer.id, text: text);
    } else {
      return;
    }
    widget.onApplied?.call();
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _textLayer != null;
    final ideas = _mode == _AiMode.design ? _designIdeas : _rewriteIdeas;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, color: Neon.pink),
            const SizedBox(width: 10),
            Expanded(child: Text('Assistant Mistral', style: Neon.title(22))),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Décris ton idée, Mistral propose une mise en page ou un texte que tu peux ensuite retoucher.',
          style: TextStyle(color: Neon.muted, height: 1.4),
        ),
        const SizedBox(height: 16),
        SegmentedButton<_AiMode>(
          segments: [
            const ButtonSegment(
              value: _AiMode.design,
              icon: Icon(Icons.dashboard_customize_outlined),
              label: Text('Créer un visuel'),
            ),
            ButtonSegment(
              value: _AiMode.rewrite,
              enabled: hasText,
              icon: const Icon(Icons.edit_note),
              label: const Text('Réécrire'),
            ),
          ],
          selected: {_mode},
          onSelectionChanged: (selection) => setState(() {
            _mode = selection.first;
            _error = null;
            _proposal = null;
            _rewrittenText = null;
          }),
        ),
        if (!hasText) ...[
          const SizedBox(height: 8),
          const Text(
            'Sélectionne un calque texte pour pouvoir le réécrire.',
            style: TextStyle(color: Neon.muted, fontSize: 12),
          ),
        ],
        if (_mode == _AiMode.design &&
            widget.controller.document.layers.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text(
            'La proposition remplacera le document actuel.',
            style: TextStyle(color: Neon.muted, fontSize: 12),
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _promptController,
          minLines: 2,
          maxLines: 4,
          maxLength: 600,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            hintText: _mode == _AiMode.design
                ? 'Ex. : affiche pour un concert de synthwave le 14 février'
                : 'Ex. : plus court et plus mystérieux',
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final idea in ideas)
              ActionChip(
                label: Text(idea),
                onPressed: _loading
                    ? null
                    : () {
                        _promptController.text = idea;
                        _run();
                      },
              ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _loading ? null : _run,
          icon: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.auto_awesome),
          label: Text(_loading ? 'Mistral réfléchit…' : 'Demander à Mistral'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: Neon.danger)),
        ],
        if (_proposal != null) ...[
          const SizedBox(height: 20),
          _ProposalPreview(document: _proposal!),
        ],
        if (_rewrittenText != null) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Neon.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Neon.cyan),
              boxShadow: Neon.glow(Neon.cyan, strength: 0.6),
            ),
            child: Text(
              _rewrittenText!,
              style: const TextStyle(fontSize: 18, height: 1.3),
            ),
          ),
        ],
        if (_proposal != null || _rewrittenText != null) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : _run,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Autre idée'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _loading ? null : _apply,
                  icon: const Icon(Icons.check),
                  label: const Text('Appliquer'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ProposalPreview extends StatelessWidget {
  const _ProposalPreview({required this.document});

  final EditorDocument document;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Neon.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Neon.outline),
      ),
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
    );
  }
}
