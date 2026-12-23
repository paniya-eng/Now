import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'app_state.dart';
import 'fmt.dart';
import 'jalali.dart';
import 'strings.dart';
import 'ui.dart';

/// ویجت دسکتاپ ویندوز: فرایند جدا با پارامتر --widget. فقط دو کارت تاریخ و ساعت (پشت برنامه‌ها).
class WidgetApp extends StatefulWidget {
  const WidgetApp({super.key});
  @override
  State<WidgetApp> createState() => _WidgetAppState();
}

class _WidgetAppState extends State<WidgetApp> {
  static const MethodChannel _ch = MethodChannel('now/window');
  Timer? _poll;
  int _lastRtl = -1;
  int _px = 0, _py = 0;
  bool _hasPos = false;

  @override
  void initState() {
    super.initState();
    _loadPos().then((_) => _initNative());
    // تنظیمات تازهٔ برنامهٔ اصلی (زبان، رنگ، ساعت) هر چند ثانیه از دیسک خوانده می‌شود
    _poll = Timer.periodic(const Duration(seconds: 5), (_) => app.reloadFromDisk());
    app.addListener(_initNative);
  }

  @override
  void dispose() {
    app.removeListener(_initNative);
    _poll?.cancel();
    super.dispose();
  }

  Future<File> _posFile() async {
    final d = await getApplicationSupportDirectory();
    return File('${d.path}${Platform.pathSeparator}now_widget_pos.txt');
  }

  Future<void> _loadPos() async {
    try {
      final f = await _posFile();
      if (f.existsSync()) {
        final p = f.readAsStringSync().trim().split(',');
        _px = int.parse(p[0]);
        _py = int.parse(p[1]);
        _hasPos = true;
      }
    } catch (_) {}
  }

  Future<void> _initNative() async {
    final rtl = Tr.fa ? 1 : 0;
    if (rtl == _lastRtl) return;
    _lastRtl = rtl;
    try {
      await _ch.invokeMethod<void>('widgetInit', [rtl, _px, _py, _hasPos ? 1 : 0]);
    } catch (_) {}
  }

  Future<void> _drag() async {
    try {
      final r = await _ch.invokeMethod<List<dynamic>>('widgetDrag');
      if (r != null && r.length >= 2) {
        _px = r[0] as int;
        _py = r[1] as int;
        _hasPos = true;
        (await _posFile()).writeAsStringSync('$_px,$_py');
      }
    } catch (_) {}
  }

  Future<void> _openMain() async {
    try {
      await Process.start(Platform.resolvedExecutable, [], mode: ProcessStartMode.detached);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final accent = Color(app.accentValue);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Now Widget',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: accent),
            fontFamily: app.systemFont ? null : 'AppFont',
          ),
          builder: (context, child) => Directionality(textDirection: Tr.fa ? TextDirection.rtl : TextDirection.ltr, child: child!),
          home: Scaffold(
            backgroundColor: Colors.white,
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _openMain,
              onPanStart: (_) => _drag(),
              child: LiveTime(builder: (context, now) {
                final j = Jalali.fromDateTime(now);
                final holiday = j.weekdayIndex == 6;
                final dayColor = holiday ? Colors.red.shade400 : accent;
                return Row(children: [
                  Expanded(
                    flex: 5,
                    child: _card(Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(text: j.monthName, style: const TextStyle(color: Color(0xFF777777))),
                          const TextSpan(text: '  '),
                          TextSpan(text: j.weekdayName, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF111111))),
                        ]),
                        style: const TextStyle(fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                      Text(nd(j.day.toString().padLeft(2, '0')), style: TextStyle(fontSize: 64, height: 1.05, fontWeight: FontWeight.bold, color: dayColor)),
                      const SizedBox(height: 2),
                      Text(nd(j.year), style: const TextStyle(fontSize: 14, color: Color(0xFF777777))),
                    ])),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 6,
                    child: _card(Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                        Ltr(child: Text(fmtHM(now), style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w500, color: Color(0xFF111111)))),
                        const SizedBox(width: 4),
                        if (app.showSeconds)
                          Text(nd(now.second.toString().padLeft(2, '0')), style: TextStyle(fontSize: 16, color: accent, fontWeight: FontWeight.bold)),
                      ]),
                      const SizedBox(height: 6),
                      Text(gFull(now), style: const TextStyle(fontSize: 13, color: Color(0xFF777777))),
                    ])),
                  ),
                ]);
              }),
            ),
          ),
        );
      },
    );
  }

  Widget _card(Widget child) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: child,
      );
}
