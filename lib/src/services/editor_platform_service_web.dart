import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/services.dart' show MethodChannel, PlatformException;
import 'package:web/web.dart' as web;

class EditorPlatformService {
  EditorPlatformService({MethodChannel? channel});

  static const int _maxImageBytes = 20 * 1024 * 1024;

  Future<Uint8List?> pickImage() {
    final completer = Completer<Uint8List?>();
    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = 'image/*'
      ..style.display = 'none';
    var completed = false;
    late final JSFunction onFocus;

    void cleanup() {
      input.onchange = null;
      input.oncancel = null;
      web.window.removeEventListener('focus', onFocus);
      input.remove();
    }

    void complete(Uint8List? bytes) {
      if (completed) return;
      completed = true;
      cleanup();
      completer.complete(bytes);
    }

    void fail(String message) {
      if (completed) return;
      completed = true;
      cleanup();
      completer.completeError(
        PlatformException(code: 'image_picker_error', message: message),
      );
    }

    Future<void> readFile(web.File file) async {
      if (file.size > _maxImageBytes) {
        fail('Image trop lourde (20 Mo maximum).');
        return;
      }
      try {
        final buffer = await file.arrayBuffer().toDart;
        complete(buffer.toDart.asUint8List());
      } catch (_) {
        fail('Impossible de lire cette image.');
      }
    }

    input.onchange = ((web.Event _) {
      final file = input.files?.item(0);
      if (file == null) {
        complete(null);
      } else {
        readFile(file);
      }
    }).toJS;
    input.oncancel = ((web.Event _) => complete(null)).toJS;
    onFocus = (() {
      Timer(const Duration(milliseconds: 1200), () {
        if (!completed && (input.files?.length ?? 0) == 0) {
          complete(null);
        }
      });
    }).toJS;

    web.document.body?.appendChild(input);
    web.window.addEventListener('focus', onFocus);
    input.click();
    return completer.future;
  }

  Future<void> sharePng(Uint8List bytes) {
    return Future<void>.sync(() {
      final parts = <JSAny>[bytes.toJS].toJS;
      final blob = web.Blob(parts, web.BlobPropertyBag(type: 'image/png'));
      final url = web.URL.createObjectURL(blob);
      final anchor = web.HTMLAnchorElement()
        ..href = url
        ..download = 'creativity-${DateTime.now().millisecondsSinceEpoch}.png'
        ..style.display = 'none';
      web.document.body?.appendChild(anchor);
      anchor.click();
      anchor.remove();
      Timer(const Duration(seconds: 10), () => web.URL.revokeObjectURL(url));
    });
  }
}
