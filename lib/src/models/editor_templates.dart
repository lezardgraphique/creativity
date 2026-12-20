import 'dart:ui';

import 'editor_models.dart';

abstract final class EditorTemplates {
  static const blank = EditorTemplate(
    id: 'blank',
    name: 'Document vierge',
    description: 'Un carré blanc pour commencer librement.',
    document: EditorDocument(),
  );

  static const post = EditorTemplate(
    id: 'post',
    name: 'Post créatif',
    description: 'Une composition carrée pour les réseaux sociaux.',
    document: EditorDocument(
      backgroundColor: Color(0xFFF6F1E8),
      layers: [
        EditorLayer(
          id: 'post-decoration',
          type: EditorLayerType.ellipse,
          name: 'Forme corail',
          position: Offset(680, 680),
          size: Size(520, 520),
          color: Color(0xFFFF6B57),
        ),
        EditorLayer(
          id: 'post-accent',
          type: EditorLayerType.rectangle,
          name: 'Accent',
          position: Offset(72, 72),
          size: Size(120, 16),
          color: Color(0xFF172033),
        ),
        EditorLayer(
          id: 'post-title',
          type: EditorLayerType.text,
          name: 'Titre',
          position: Offset(72, 280),
          size: Size(936, 260),
          text: 'VOTRE\nIDÉE',
          fontSize: 120,
          color: Color(0xFF172033),
        ),
        EditorLayer(
          id: 'post-subtitle',
          type: EditorLayerType.text,
          name: 'Signature',
          position: Offset(76, 790),
          size: Size(800, 100),
          text: 'CRÉEZ. PUBLIEZ. INSPIREZ.',
          fontSize: 38,
          color: Color(0xFF172033),
        ),
      ],
    ),
  );

  static const story = EditorTemplate(
    id: 'story',
    name: 'Story',
    description: 'Un format vertical 1080 × 1920.',
    document: EditorDocument(
      size: Size(1080, 1920),
      backgroundColor: Color(0xFF172033),
      layers: [
        EditorLayer(
          id: 'story-decoration',
          type: EditorLayerType.ellipse,
          name: 'Halo violet',
          position: Offset(-240, 1200),
          size: Size(1560, 1560),
          color: Color(0xFF6C5CE7),
        ),
        EditorLayer(
          id: 'story-accent',
          type: EditorLayerType.rectangle,
          name: 'Accent',
          position: Offset(80, 400),
          size: Size(240, 18),
          color: Color(0xFFFF6B57),
        ),
        EditorLayer(
          id: 'story-title',
          type: EditorLayerType.text,
          name: 'Titre',
          position: Offset(80, 180),
          size: Size(920, 160),
          text: 'VOTRE HISTOIRE',
          fontSize: 76,
          color: Color(0xFFFFFFFF),
        ),
        EditorLayer(
          id: 'story-message',
          type: EditorLayerType.text,
          name: 'Message',
          position: Offset(80, 700),
          size: Size(920, 400),
          text: 'Une idée.\nUn design.\nVous.',
          fontSize: 96,
          color: Color(0xFFFFFFFF),
        ),
      ],
    ),
  );

  static const presentation = EditorTemplate(
    id: 'presentation',
    name: 'Présentation',
    description: 'Une diapositive paysage 1920 × 1080.',
    document: EditorDocument(
      size: Size(1920, 1080),
      backgroundColor: Color(0xFFFFFFFF),
      layers: [
        EditorLayer(
          id: 'presentation-panel',
          type: EditorLayerType.rectangle,
          name: 'Panneau',
          position: Offset.zero,
          size: Size(640, 1080),
          color: Color(0xFF172033),
        ),
        EditorLayer(
          id: 'presentation-decoration',
          type: EditorLayerType.ellipse,
          name: 'Forme corail',
          position: Offset(460, 760),
          size: Size(420, 420),
          color: Color(0xFFFF6B57),
        ),
        EditorLayer(
          id: 'presentation-title',
          type: EditorLayerType.text,
          name: 'Titre',
          position: Offset(96, 180),
          size: Size(450, 240),
          text: 'VOTRE\nPROJET',
          fontSize: 88,
          color: Color(0xFFFFFFFF),
        ),
        EditorLayer(
          id: 'presentation-heading',
          type: EditorLayerType.text,
          name: 'Sujet',
          position: Offset(760, 300),
          size: Size(1000, 180),
          text: 'Présentation créative',
          fontSize: 80,
          color: Color(0xFF172033),
        ),
        EditorLayer(
          id: 'presentation-subtitle',
          type: EditorLayerType.text,
          name: 'Sous-titre',
          position: Offset(764, 520),
          size: Size(900, 80),
          text: 'Sous-titre ou message clé',
          fontSize: 36,
          color: Color(0xFF667085),
        ),
      ],
    ),
  );

  static const all = [blank, post, story, presentation];
}
