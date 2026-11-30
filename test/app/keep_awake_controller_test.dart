import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/app/keep_awake_controller.dart';

class _FakeKeepAwakePlatform implements KeepAwakePlatform {
  final calls = <bool>[];

  @override
  Future<void> toggle({required bool enable}) async {
    calls.add(enable);
  }
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  group('KeepAwakeController', () {
    late _FakeKeepAwakePlatform platform;
    late KeepAwakeController controller;

    setUp(() {
      platform = _FakeKeepAwakePlatform();
      controller = KeepAwakeController(
        platform: platform,
        settingEnabled: true,
      );
    });

    test(
      'enables while a holder exists and disables after it is removed',
      () async {
        final holder = Object();
        controller.acquire(holder);
        await _flush();
        expect(platform.calls, [true]);

        controller.release(holder);
        await _flush();
        expect(platform.calls, [true, false]);
      },
    );

    test('setting changes apply immediately', () async {
      final holder = Object();
      controller.acquire(holder);
      await _flush();

      controller.setSettingEnabled(false);
      await _flush();
      expect(platform.calls, [true, false]);

      controller.setSettingEnabled(true);
      await _flush();
      expect(platform.calls, [true, false, true]);
    });

    test('pauses in background and reacquires on resume', () async {
      controller.acquire(Object());
      await _flush();

      controller.didChangeLifecycleState(AppLifecycleState.paused);
      await _flush();
      controller.didChangeLifecycleState(AppLifecycleState.resumed);
      await _flush();
      expect(platform.calls, [true, false, true]);
    });

    test('duplicate holder operations do not affect other holders', () async {
      final first = Object();
      final second = Object();
      controller.acquire(first);
      controller.acquire(first);
      controller.acquire(second);
      await _flush();
      expect(platform.calls, [true]);

      controller.release(first);
      controller.release(first);
      await _flush();
      expect(platform.calls, [true]);

      controller.release(second);
      await _flush();
      expect(platform.calls, [true, false]);
    });
  });
}
