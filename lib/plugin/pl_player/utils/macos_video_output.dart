import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart';

const _channel = MethodChannel('piliplus/video_output');

Future<bool> _supportsVideoTexture() async {
  try {
    return await _channel.invokeMethod<bool>('supportsVideoTexture') ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

Future<VideoControllerConfiguration> macOSVideoOutput(String? hwdec) async {
  // media_kit treats a null hwdec as "auto" even on the software renderer.
  if (hwdec == null || hwdec == 'no') {
    return const VideoControllerConfiguration(
      enableHardwareAcceleration: false,
      hwdec: 'no',
    );
  }
  if (await _supportsVideoTexture()) {
    return VideoControllerConfiguration(hwdec: hwdec);
  }

  // TextureSW can still display frames decoded by VideoToolbox if mpv
  // copies them to system memory. Keep the user's decoder priority order.
  final decoders = hwdec
      .split(',')
      .map(
        (decoder) => switch (decoder) {
          'auto' || 'auto-safe' => 'auto-copy',
          'videotoolbox' => 'videotoolbox-copy',
          _ => decoder,
        },
      );
  return VideoControllerConfiguration(
    enableHardwareAcceleration: false,
    hwdec: decoders.toSet().join(','),
  );
}
