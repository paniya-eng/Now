import 'dart:io';
import 'package:flutter/services.dart';
import 'app_state.dart';

/// ویندوز: آیکون کنار ساعت (Tray)، مخفی شدن با ×، اجرا با روشن شدن ویندوز و ویجت دسکتاپ (فرایند جدا).
/// کد بومی مربوطه با ci/patch_windows.py به پروژهٔ ویندوز اضافه می‌شود.
class Desktop {
  Desktop._();
  static final Desktop instance = Desktop._();
  static const MethodChannel _ch = MethodChannel('now/window');
  static const String widgetTitle = 'Now Widget';

  static bool get supported => Platform.isWindows;

  Future<void> _call(String method, [Object? args]) async {
    if (!supported) return;
    try {
      await _ch.invokeMethod<void>(method, args);
    } catch (_) {}
  }

  Future<void> init(List<String> args) async {
    if (!supported) return;
    await applyCloseMode();
    await ensureWidget();
  }

  /// true: دکمهٔ × پنجره را به کنار ساعت می‌برد (برنامه برای زنگ زنده می‌ماند)
  Future<void> applyCloseMode() => _call('closeMode', app.closeToTray);

  Future<void> showMain() => _call('restore');

  /// خروج کامل از برنامه
  Future<void> quit() async {
    await _call('quit');
    await Future<void>.delayed(const Duration(milliseconds: 600));
    exit(0);
  }

  // ---------------------------------------------------------------- ویجت
  String get _exeName => Platform.resolvedExecutable.split(Platform.pathSeparator).last;

  /// ویجت را (اگر فعال است) اجرا می‌کند؛ اگر از قبل اجرا باشد، نسخهٔ تکراری خودش بسته می‌شود
  Future<void> ensureWidget() async {
    if (!supported) return;
    try {
      if (app.widgetEnabled) {
        await Process.start(Platform.resolvedExecutable, ['--widget'], mode: ProcessStartMode.detached);
      } else {
        await killWidget();
      }
    } catch (_) {}
  }

  Future<void> killWidget() async {
    try {
      await Process.run('taskkill', ['/F', '/FI', 'WINDOWTITLE eq $widgetTitle', '/IM', _exeName]);
    } catch (_) {}
  }

  Future<void> setWidgetEnabled(bool v) async {
    app.setWidgetEnabled(v);
    await ensureWidget();
  }

  /// اجرا با روشن شدن ویندوز (ثبت در Registry کاربر)
  Future<void> applyStartup() async {
    if (!supported) return;
    const key = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
    try {
      if (app.autoStart) {
        await Process.run('reg', ['add', key, '/v', 'Now', '/t', 'REG_SZ', '/d', '"${Platform.resolvedExecutable}" --background', '/f']);
      } else {
        await Process.run('reg', ['delete', key, '/v', 'Now', '/f']);
      }
    } catch (_) {}
  }
}
