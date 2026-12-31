import 'package:PiliPlus/plugin/pl_player/utils/macos_video_output.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('piliplus/video_output');

  test('keeps the selected decoder when OpenGL is available', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'supportsVideoTexture');
      return true;
    });
    final config = await macOSVideoOutput('videotoolbox');
    expect(config.enableHardwareAcceleration, isTrue);
    expect(config.hwdec, 'videotoolbox');
  });

  test('uses copy-back decoding without an OpenGL texture', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => false);
    for (final entry in {
      'auto': 'auto-copy',
      'auto-safe': 'auto-copy',
      'videotoolbox': 'videotoolbox-copy',
      'videotoolbox-copy': 'videotoolbox-copy',
      'videotoolbox,videotoolbox-copy,auto': 'videotoolbox-copy,auto-copy',
    }.entries) {
      final config = await macOSVideoOutput(entry.key);
      expect(config.enableHardwareAcceleration, isFalse);
      expect(config.hwdec, entry.value);
    }
  });

  test(
    'software decoding bypasses the probe and explicitly disables hwdec',
    () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => fail('unexpected probe'),
      );
      for (final mode in [null, 'no']) {
        final config = await macOSVideoOutput(mode);
        expect(config.enableHardwareAcceleration, isFalse);
        expect(config.hwdec, 'no');
      }
    },
  );

  test('a missing or failed probe never enables OpenGL', () async {
    expect(
      (await macOSVideoOutput('auto')).enableHardwareAcceleration,
      isFalse,
    );
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'failed'),
    );
    expect(
      (await macOSVideoOutput('auto')).enableHardwareAcceleration,
      isFalse,
    );
  });
}
