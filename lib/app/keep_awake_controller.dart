import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'settings_controller.dart';

abstract interface class KeepAwakePlatform {
  Future<void> toggle({required bool enable});
}

class WakelockKeepAwakePlatform implements KeepAwakePlatform {
  @override
  Future<void> toggle({required bool enable}) =>
      WakelockPlus.toggle(enable: enable);
}

class KeepAwakeController {
  KeepAwakeController({required this.platform, required this.settingEnabled});

  final KeepAwakePlatform platform;
  final Set<Object> _holders = {};
  bool settingEnabled;
  bool _appIsResumed = true;
  bool _applied = false;
  Future<void> _pending = Future<void>.value();

  bool get shouldBeAwake =>
      settingEnabled && _appIsResumed && _holders.isNotEmpty;

  void acquire(Object holder) {
    if (_holders.add(holder)) _scheduleReconcile();
  }

  void release(Object holder) {
    if (_holders.remove(holder)) _scheduleReconcile();
  }

  void setSettingEnabled(bool enabled) {
    if (settingEnabled == enabled) return;
    settingEnabled = enabled;
    _scheduleReconcile();
  }

  void didChangeLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (_appIsResumed == resumed) return;
    _appIsResumed = resumed;
    _scheduleReconcile();
  }

  void _scheduleReconcile() {
    _pending = _pending.then((_) async {
      final desired = shouldBeAwake;
      if (desired == _applied) return;
      try {
        await platform.toggle(enable: desired);
        _applied = desired;
      } catch (_) {}
    });
  }
}

final keepAwakePlatformProvider = Provider<KeepAwakePlatform>(
  (ref) => WakelockKeepAwakePlatform(),
);

final keepAwakeControllerProvider = Provider<KeepAwakeController>((ref) {
  final controller = KeepAwakeController(
    platform: ref.watch(keepAwakePlatformProvider),
    settingEnabled: ref.read(settingsControllerProvider).keepScreenAwake,
  );
  ref.listen(settingsControllerProvider, (previous, next) {
    controller.setSettingEnabled(next.keepScreenAwake);
  });
  return controller;
});

class KeepAwakeScope extends ConsumerStatefulWidget {
  const KeepAwakeScope({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<KeepAwakeScope> createState() => _KeepAwakeScopeState();
}

class _KeepAwakeScopeState extends ConsumerState<KeepAwakeScope> {
  final Object _holder = Object();
  late final KeepAwakeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(keepAwakeControllerProvider);
    _controller.acquire(_holder);
  }

  @override
  void dispose() {
    _controller.release(_holder);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
