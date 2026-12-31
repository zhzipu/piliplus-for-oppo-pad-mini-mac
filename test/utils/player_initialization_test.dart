import 'dart:io';

import 'package:PiliPlus/pages/setting/models/play_settings.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('piliplus-player-test-');
    Hive.init(dir.path);
    GStorage.setting = await Hive.openBox('setting');
    GStorage.video = await Hive.openBox('video');
    GStorage.localCache = await Hive.openBox('localCache');
  });
  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('touch mode defaults off and only applies on macOS', () async {
    final key = macPlayerTouchSetting.setKey;
    expect(macPlayerTouchSetting.defaultVal, isFalse);
    expect(Pref.macPlayerTouchMode, isFalse);
    await GStorage.setting.put(key, true);
    expect(Pref.macPlayerTouchMode, Platform.isMacOS);
    await GStorage.setting.put(key, false);
    expect(Pref.macPlayerTouchMode, isFalse);
  });

  test(
    'overlay can check completion and handle taps before player creation',
    () async {
      final controller = PlPlayerController.getInstance();
      expect(controller.videoPlayerController, isNull);
      expect(controller.isCompleted, isFalse);
      await controller.onDoubleTapCenter();
    },
  );

  test(
    'a hold restores the prior speed even if controls lock mid-press',
    () async {
      final controller = PlPlayerController.getInstance();
      controller.playerStatus = .playing;
      await controller.setPlaybackSpeed(1.25);
      await controller.setLongPressStatus(true);
      expect(controller.longPressStatus.value, isTrue);
      expect(controller.playbackSpeed, 3.0);
      controller.controlsLock.value = true;
      await controller.setLongPressStatus(false);
      expect(controller.longPressStatus.value, isFalse);
      expect(controller.playbackSpeed, 1.25);
      controller.controlsLock.value = false;
      controller.playerStatus = .paused;
      await controller.setPlaybackSpeed(1.0);
    },
  );
}
