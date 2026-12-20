import 'package:creativity/src/services/editor_platform_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const channel = MethodChannel('fr.lezardgraphique.creativity/editor');
  late List<MethodCall> calls;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method == 'pickImage') {
            return Uint8List.fromList([4, 5, 6]);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('échange les images et les PNG avec le canal natif', () async {
    final service = EditorPlatformService(channel: channel);

    final image = await service.pickImage();
    final png = Uint8List.fromList([7, 8, 9]);
    await service.sharePng(png);

    expect(image, Uint8List.fromList([4, 5, 6]));
    expect(calls.map((call) => call.method), ['pickImage', 'sharePng']);
    expect(calls[1].arguments['bytes'], png);
  });
}
