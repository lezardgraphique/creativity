import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/ai_design.dart';
import '../models/editor_models.dart';

class MistralException implements Exception {
  const MistralException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Appelle l'assistant Mistral via la fonction Netlify du site.
class MistralService {
  MistralService({http.Client? client, Uri? endpoint})
    : _client = client ?? http.Client(),
      _endpoint = endpoint ?? defaultEndpoint;

  /// Sur le Web, même origine que l'appli ; sur mobile, le site en ligne.
  static final Uri defaultEndpoint = kIsWeb
      ? Uri.parse('/.netlify/functions/mistral')
      : Uri.parse('https://creativate.netlify.app/.netlify/functions/mistral');

  final http.Client _client;
  final Uri _endpoint;

  Future<EditorDocument> generateDesign(String prompt, Size size) async {
    final result = await _call({
      'mode': 'design',
      'prompt': prompt,
      'width': size.width.round(),
      'height': size.height.round(),
    });
    final document = parseAiDesign(result, size);
    if (document.layers.isEmpty) {
      throw const MistralException(
        'Mistral n’a proposé aucun calque, reformule ta demande.',
      );
    }
    return document;
  }

  Future<String> rewriteText(String currentText, String instruction) async {
    final result = await _call({
      'mode': 'rewrite',
      'prompt':
          'Texte actuel : « $currentText »\nConsigne : ${instruction.isEmpty ? 'rends-le plus percutant' : instruction}',
    });
    final text = result['text'];
    if (text is! String || text.trim().isEmpty) {
      throw const MistralException('Mistral n’a pas proposé de texte.');
    }
    return text.trim();
  }

  Future<Map<String, dynamic>> _call(Map<String, Object> body) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            _endpoint,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 45));
    } catch (_) {
      throw const MistralException(
        'Impossible de joindre l’assistant. Vérifie ta connexion.',
      );
    }
    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      decoded = null;
    }
    if (response.statusCode != 200) {
      final error = decoded is Map ? decoded['error'] : null;
      throw MistralException(
        error is String ? error : 'L’assistant a répondu par une erreur.',
      );
    }
    final result = decoded is Map ? decoded['result'] : null;
    if (result is! Map<String, dynamic>) {
      throw const MistralException('Réponse de l’assistant illisible.');
    }
    return result;
  }

  void dispose() => _client.close();
}
