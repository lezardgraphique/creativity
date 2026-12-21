import 'dart:convert';
import 'dart:ui';

import 'package:creativity/src/models/ai_design.dart';
import 'package:creativity/src/models/editor_models.dart';
import 'package:creativity/src/services/mistral_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const size = Size(1080, 1080);

  test('convertit une proposition Mistral en calques dans le cadre', () {
    final document = parseAiDesign({
      'backgroundColor': '#0B0B14',
      'layers': [
        {
          'type': 'text',
          'name': 'Titre',
          'x': 900,
          'y': -40,
          'width': 600,
          'height': 200,
          'color': '#FF2D95',
          'text': 'NUIT NÉON',
          'fontSize': 400,
        },
        {'type': 'ellipse', 'color': 'pas une couleur'},
        {'type': 'triangle'},
        {'type': 'text', 'text': '   '},
      ],
    }, size);

    expect(document.backgroundColor, const Color(0xFF0B0B14));
    expect(document.layers, hasLength(2));
    final title = document.layers.first;
    expect(title.type, EditorLayerType.text);
    expect(title.position, const Offset(480, 0));
    expect(title.fontSize, 240);
    expect(title.color, const Color(0xFFFF2D95));
    expect(document.layers.last.color, const Color(0xFFFF2D95));
  });

  test('lit les couleurs hexadécimales', () {
    expect(parseHexColor('#0fF'), const Color(0xFF00FFFF));
    expect(parseHexColor('80FF2D95'), const Color(0x80FF2D95));
    expect(parseHexColor('#12'), isNull);
    expect(parseHexColor(12), isNull);
  });

  test('le service relaie le message d’erreur de la fonction', () async {
    final service = MistralService(
      endpoint: Uri.parse('https://exemple.test/mistral'),
      client: MockClient((request) async {
        expect(jsonDecode(request.body)['mode'], 'design');
        return http.Response(
          jsonEncode({'error': 'Clé API manquante.'}),
          503,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    await expectLater(
      service.generateDesign('affiche', size),
      throwsA(
        isA<MistralException>().having(
          (e) => e.message,
          'message',
          'Clé API manquante.',
        ),
      ),
    );
  });

  test('le service renvoie le texte réécrit', () async {
    final service = MistralService(
      endpoint: Uri.parse('https://exemple.test/mistral'),
      client: MockClient(
        (request) async => http.Response(
          jsonEncode({
            'mode': 'rewrite',
            'result': {'text': 'Plus fort'},
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
    );
    expect(await service.rewriteText('Votre texte', ''), 'Plus fort');
  });
}
