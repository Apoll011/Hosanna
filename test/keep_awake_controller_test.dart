import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/app/keep_awake_controller.dart';

class _FakeKeepAwakePlatform implements KeepAwakePlatform {
  final calls = <bool>[];

  @override
  Future<void> toggle({required bool enable}) async {
    calls.add(enable);
  }
}

Future<void> flushReconcile() => Future<void>.delayed(Duration.zero);

void main() {
  test('applies setting changes only while a holder is active', () async {
    final platform = _FakeKeepAwakePlatform();
    final controller = KeepAwakeController(
      platform: platform,
      settingEnabled: true,
    );
    final first = Object();
    final second = Object();

    controller.acquire(first);
    await flushReconcile();
    expect(platform.calls, [true]);

    controller.acquire(first);
    controller.acquire(second);
    controller.release(first);
    await flushReconcile();
    expect(platform.calls, [true]);

    controller.setSettingEnabled(false);
    await flushReconcile();
    expect(platform.calls, [true, false]);

    controller.release(second);
    controller.setSettingEnabled(true);
    await flushReconcile();
    expect(platform.calls, [true, false]);
  });

  test('pauses and resumes wake lock with app lifecycle', () async {
    final platform = _FakeKeepAwakePlatform();
    final controller = KeepAwakeController(
      platform: platform,
      settingEnabled: true,
    );

    controller.acquire(Object());
    await flushReconcile();
    controller.didChangeLifecycleState(AppLifecycleState.inactive);
    await flushReconcile();
    controller.didChangeLifecycleState(AppLifecycleState.resumed);
    await flushReconcile();

    expect(platform.calls, [true, false, true]);
  });

  testWidgets('releases its holder when its provider scope is disposed', (
    tester,
  ) async {
    final platform = _FakeKeepAwakePlatform();
    final controller = KeepAwakeController(
      platform: platform,
      settingEnabled: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [keepAwakeControllerProvider.overrideWithValue(controller)],
        child: const KeepAwakeScope(child: SizedBox.shrink()),
      ),
    );
    await tester.pump();
    expect(platform.calls, [true]);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(platform.calls, [true, false]);
  });
}
