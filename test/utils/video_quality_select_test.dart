import 'package:PiliPlus/models/common/video/base_quality.dart';
import 'package:PiliPlus/models/common/video/video_decode_type.dart';
import 'package:PiliPlus/models/video/play/url.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:flutter_test/flutter_test.dart';

PlayUrlModel _playUrl(List<VideoQuality> videoIds) => PlayUrlModel.fromJson({
  'dash': {
    'duration': 0,
    'video': [
      for (final id in videoIds)
        {
          'id': id.code,
          'codecs': VideoDecodeFormatType.AV1.codes.first,
        },
    ],
  },
  'accept_quality': [
    for (final id in videoIds) id.code,
  ],
  'support_formats': [
    for (final id in videoIds)
      {
        'quality': id.code,
        'codecs': VideoDecodeFormatType.AV1.codes,
      },
  ],
});

void main() {
  test('requests advertised 1080p60 and uses only returned streams', () {
    final data = _playUrl([VideoQuality.high1080, VideoQuality.high720]);
    data.acceptQuality!.insert(0, 116);
    expect(data.supplementalQuality(116), 116);
    expect(data.supplementalQuality(80), -1);
    final streams = data.dash!.video!;
    int select() => VideoUtils.findTargetVideo(
      streams,
      116,
      data.videoFormats,
      [.AV1],
    ).$1;
    expect(select(), 80);
    streams.merge(_playUrl([VideoQuality.high108060]).dash!.video);
    expect(select(), 116);
    expect(data.supplementalQuality(116), -1);
    expect(data.videoFormats.first.quality, 116);
  });

  test('unsorted DASH streams override incomplete quality metadata', () {
    final data = _playUrl([
      VideoQuality.high1080,
      VideoQuality.high108060,
      VideoQuality.super4K,
    ]);
    data.acceptQuality!.remove(116);
    data.supportFormats!.removeWhere((e) => e.quality == 116);
    final result = VideoUtils.findTargetVideo(
      data.dash!.video!,
      116,
      data.videoFormats,
      [.HEVC, .AV1],
    );
    expect(result.$1, 116);
    expect(result.$3, VideoDecodeFormatType.AV1);
  });

  test('find target quality', () {
    final playUrl = _playUrl(VideoQuality.values);
    final dash = playUrl.dash!;
    final preferQa = VideoQuality.high1080.code;
    final (
      int targetQuality,
      FormatItem targetFormat,
      VideoDecodeFormatType targetDecode,
      VideoItem targetVideo,
    ) = VideoUtils.findTargetVideo(
      dash.video!,
      preferQa,
      playUrl.supportFormats!,
      [.AV1],
    );
    expect(targetQuality, preferQa);
  });

  test('find closest quality', () {
    final playUrl = _playUrl(
      VideoQuality.values.toList()..remove(VideoQuality.high1080plus),
    );
    final dash = playUrl.dash!;
    final preferQa = VideoQuality.high1080plus.code;
    final (
      int targetQuality,
      FormatItem targetFormat,
      VideoDecodeFormatType targetDecode,
      VideoItem targetVideo,
    ) = VideoUtils.findTargetVideo(
      dash.video!,
      preferQa,
      playUrl.supportFormats!,
      [.AV1],
    );
    expect(targetQuality, VideoQuality.superResolution.code);
  });

  test('find closest quality', () {
    final playUrl = _playUrl([
      VideoQuality.dolbyVision,
      VideoQuality.high1080,
      VideoQuality.clear480,
    ]);
    final dash = playUrl.dash!;
    final preferQa = VideoQuality.speed240.code;
    final (
      int targetQuality,
      FormatItem targetFormat,
      VideoDecodeFormatType targetDecode,
      VideoItem targetVideo,
    ) = VideoUtils.findTargetVideo(
      dash.video!,
      preferQa,
      playUrl.supportFormats!,
      [.AV1],
    );
    expect(targetQuality, VideoQuality.clear480.code);
  });
}
