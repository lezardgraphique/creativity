import 'package:flutter/services.dart';

class EditorPlatformService {
  EditorPlatformService({MethodChannel? channel})
    : _channel =
          channel ??
          const MethodChannel('fr.lezardgraphique.creativity/editor');

  final MethodChannel _channel;

  Future<Uint8List?> pickImage() async {
    return _channel.invokeMethod<Uint8List>('pickImage');
  }

  Future<void> sharePng(Uint8List bytes) async {
    await _channel.invokeMethod<void>('sharePng', {'bytes': bytes});
  }
}
