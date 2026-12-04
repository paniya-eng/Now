import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'app_state.dart';
import 'data.dart';
import 'fmt.dart';
import 'strings.dart';

/// اعلان‌های واقعی اندروید: حتی وقتی برنامه بسته یا گوشی قفل است زنگ می‌خورند
class Notifier {
  static final FlutterLocalNotificationsPlugin _fln = FlutterLocalNotificationsPlugin();
  static Timer? _debounce;
  static String _lastSig = '';
  static const _widgetChannel = MethodChannel('now/widget');

  /// آخرین خطای برنامه‌ریزی اعلان (برای نمایش در پروفایل)
  static final ValueNotifier<String> status = ValueNotifier<String>('');

  static bool get supported => Platform.isAndroid;

  static Future<void> init() async {
    if (!supported) return;
    try {
      await _fln.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
      final a = _fln.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await a?.requestNotificationsPermission();
      await a?.requestExactAlarmsPermission();
      app.addListener(_schedule);
      _schedule();
    } catch (e) {
      status.value = 'init: $e';
    }
  }

  static void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 900), _doSchedule);
  }

  static int _base(Reminder r) => (r.id.hashCode & 0x3fffff) * 16;

  static String _sound() => app.soundId.startsWith('custom:') ? 'bell' : app.soundId;

  static Future<void> _doSchedule() async {
    try {
      final active = app.reminders.where((r) => !r.done).toList();
      final sig = [
        for (final r in active) '${r.id}@${r.time.millisecondsSinceEpoch}:${r.title}:${r.askReport}',
        'R${app.reportDue}',
        'L${app.leads.toList()..sort()}', _sound(), 'S${app.silentAfter}', 'O${app.clockOffsetMin}', 'F${app.followUpMin}', Tr.lang,
        'A${app.accentValue}', 'H${app.h24}',
      ].join('|');
      if (sig == _lastSig) return;
      _lastSig = sig;
      try {
        await _widgetChannel.invokeMethod('refresh'); // ویجت اندروید با تغییر تنظیمات تازه شود
      } catch (_) {}

      await _fln.cancelAll();
      status.value = '';
      final off = Duration(minutes: app.clockOffsetMin);
      final nowReal = DateTime.now();
      final leads = app.leads.toList()..sort();
      for (final r in active) {
        final real = r.time.subtract(off);
        final base = _base(r);
        final body = r.note.isNotEmpty ? r.note : fmtTime(r.time);
        if (real.isAfter(nowReal)) _note(await _one(base, r.title, body, real));
        // اعلان‌های ثبت گزارش (وقتی هنوز زنگ نخورده، از N دقیقه بعد از موعد حساب می‌شود)
        if (app.followUpMin > 0 && r.askReport && !app.reportDue.containsKey(r.id)) {
          for (var k = 0; k < 6; k++) {
            final at = real.add(Duration(minutes: app.followUpMin * (k + 1)));
            if (at.isAfter(nowReal)) _note(await _oneReport(_reportId(r, k), r.title, at));
          }
        }
        var i = 0;
        for (final m in leads) {
          i++;
          if (i > 12) break;
          final at = real.subtract(Duration(minutes: m));
          if (at.isAfter(nowReal)) {
            _note(await _one(base + i, r.title, Tr.fa ? 'تا ${leadLabel(m)} دیگر' : 'In ${leadLabel(m)}', at));
          }
        }
      }
      // گزارش‌هایی که منتظر نوشتن‌اند (حتی اگر یادآوری انجام شده باشد)
      if (app.followUpMin > 0) {
        for (final e in app.reportDue.entries) {
          final r = app.byId(e.key);
          if (r == null || !r.askReport) continue;
          final first = DateTime.fromMillisecondsSinceEpoch(e.value).subtract(off);
          final start = first.isAfter(nowReal) ? first : nowReal.add(const Duration(minutes: 1));
          for (var k = 0; k < 6; k++) {
            _note(await _oneReport(_reportId(r, k), r.title, start.add(Duration(minutes: app.followUpMin * k))));
          }
        }
      }
    } catch (e) {
      status.value = '$e';
    }
  }

  static void _note(String? err) {
    if (err != null && status.value.isEmpty) status.value = err;
  }

  static Future<String?> _one(int id, String title, String body, DateTime when) async {
    final sound = _sound();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'now_alarm_$sound',
        Tr.fa ? 'هشدار یادآوری' : 'Reminder alarms',
        channelDescription: 'Reminder alarms',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(sound),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        enableVibration: true,
        visibility: NotificationVisibility.public,
        additionalFlags: Int32List.fromList(<int>[4]), // FLAG_INSISTENT: تکرار صدا تا بسته شدن
        timeoutAfter: app.silentAfter > 0 ? app.silentAfter * 60000 : null,
      ),
    );
    return _zoned(id, title, body, when, details);
  }

  static int _reportId(Reminder r, int k) => 0x20000000 + (r.id.hashCode & 0x3fffff) * 8 + k;

  /// اعلان ساده (بدون زنگ هشدار) برای نوشتن گزارش
  static Future<String?> _oneReport(int id, String title, DateTime when) {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'now_report',
        Tr.fa ? 'ثبت گزارش' : 'Report prompts',
        channelDescription: 'Reminders to write a report',
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
      ),
    );
    return _zoned(id, (Tr.fa ? 'ثبت گزارش: ' : 'Report: ') + title, Tr.fa ? 'برای نوشتن گزارش لمس کن' : 'Tap to write your report', when, details);
  }

  static Future<String?> _zoned(int id, String title, String body, DateTime when, NotificationDetails details) async {
    final at = tz.TZDateTime.fromMillisecondsSinceEpoch(tz.UTC, when.millisecondsSinceEpoch);
    try {
      await _fln.zonedSchedule(id, title, body, at, details, androidScheduleMode: AndroidScheduleMode.alarmClock);
      return null;
    } catch (e1) {
      try {
        await _fln.zonedSchedule(id, title, body, at, details, androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
        return null;
      } catch (e2) {
        return '$e1 | $e2';
      }
    }
  }

  /// اعلان آزمایشی ۱۰ ثانیه بعد؛ خطا (اگر باشد) برگردانده می‌شود
  static Future<String> test() async {
    if (!supported) return '';
    final err = await _one(999999, Tr.fa ? 'اعلان آزمایشی الآن' : 'Now test alarm', Tr.fa ? 'اگر این را می‌بینی اعلان‌ها کار می‌کنند' : 'If you see this, alarms work',
        DateTime.now().add(const Duration(seconds: 10)));
    return err ?? '';
  }

  /// وقتی هشدار داخل برنامه نمایش داده شد، اعلان مربوطه را بردار تا دوبار زنگ نزند
  static Future<void> dismiss(Reminder r) async {
    if (!supported) return;
    try {
      final base = _base(r);
      for (var i = 0; i <= 12; i++) {
        await _fln.cancel(base + i);
      }
    } catch (_) {}
  }
}
