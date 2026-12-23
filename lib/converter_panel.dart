import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_state.dart';
import 'calendars.dart';
import 'fmt.dart';
import 'jalali.dart';
import 'strings.dart';
import 'ui.dart';

/// تبدیل تاریخ بین شمسی، میلادی و قمری + فاصله تا امروز و اضافه/کم کردن روز
class ConverterPanel extends StatefulWidget {
  const ConverterPanel({super.key, required this.selected});
  final Jalali selected;
  @override
  State<ConverterPanel> createState() => _ConverterPanelState();
}

class _ConverterPanelState extends State<ConverterPanel> {
  int _src = 0; // 0 شمسی، 1 میلادی، 2 قمری
  int _y = 1405, _m = 1, _d = 1;
  int _add = 0;
  int _gen = 0; // با تغییر برنامه‌ای مقدار، اسپینرها دوباره ساخته می‌شوند

  @override
  void initState() {
    super.initState();
    _setFromJdn(jalaliToJdn(Jalali.now()), 0);
  }

  (int, int) _yearRange(int src) => switch (src) {
        0 => (1300, 1600),
        1 => (1900, 2200),
        _ => (1300, 1700),
      };

  void _setFromJdn(int jdn, int src) {
    switch (src) {
      case 0:
        {
          final j = jdnToJalali(jdn);
          _y = j.year;
          _m = j.month;
          _d = j.day;
        }
      case 1:
        {
          final g = jdnToGregorian(jdn);
          _y = g.year;
          _m = g.month;
          _d = g.day;
        }
      default:
        {
          final h = jdnToHijri(jdn, offset: app.hijriOffset);
          _y = h.year;
          _m = h.month;
          _d = h.day;
        }
    }
    final (lo, hi) = _yearRange(src);
    _y = math.max(lo, math.min(hi, _y));
  }

  int get _jdn {
    switch (_src) {
      case 0:
        {
          final len = Jalali.monthLengthOf(_y, _m);
          return jalaliToJdn(Jalali(_y, _m, math.min(_d, len)));
        }
      case 1:
        {
          final len = DateTime.utc(_y, _m + 1, 0).day;
          return gregorianToJdn(_y, _m, math.min(_d, len));
        }
      default:
        {
          final len = hijriMonthLength(_y, _m, offset: app.hijriOffset);
          return hijriToJdn(_y, _m, math.min(_d, len), offset: app.hijriOffset);
        }
    }
  }

  void _changeSource(int src) {
    final jdn = _jdn;
    setState(() {
      _src = src;
      _setFromJdn(jdn, src);
      _gen++;
    });
  }

  String _monthName() {
    switch (_src) {
      case 0:
        return Tr.jMonth(_m);
      case 1:
        return Tr.gMonth(_m);
      default:
        return (Tr.fa ? hijriMonthsFa : hijriMonthsEn)[_m - 1];
    }
  }

  String _hijriText(HijriDate h) =>
      '${nd(h.day)} ${(Tr.fa ? hijriMonthsFa : hijriMonthsEn)[h.month - 1]} ${nd(h.year)} ${tr('hijri_suffix')}';

  String _full(int jdn, {bool weekday = true}) {
    final j = jdnToJalali(jdn);
    final g = jdnToGregorian(jdn);
    final h = jdnToHijri(jdn, offset: app.hijriOffset);
    return '${weekday ? '${j.weekdayName}  ' : ''}${jFull(j).replaceFirst('${j.weekdayName} ', '').replaceFirst('${j.weekdayName}, ', '')}\n${gFull(g)}\n${_hijriText(h)}';
  }

  String _distance(int diff) {
    if (diff == 0) return tr('same_day');
    return '${nd(diff.abs())} ${diff > 0 ? tr('days_after') : tr('days_before')}';
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 70, child: Text(label, style: TextStyle(color: context.sub, fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final jdn = _jdn;
        final j = jdnToJalali(jdn);
        final g = jdnToGregorian(jdn);
        final h = jdnToHijri(jdn, offset: app.hijriOffset);
        final (lo, hi) = _yearRange(_src);
        final todayJdn = jalaliToJdn(Jalali.now());
        final selJdn = jalaliToJdn(widget.selected);
        final shifted = jdn + _add;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          OptionChips<int>(
            options: [(0, tr('cal_jalali')), (1, tr('cal_gregorian')), (2, tr('cal_hijri'))],
            value: _src,
            onSelected: _changeSource,
          ),
          const SizedBox(height: 12),
          Ltr(
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              NumberSpinner(key: ValueKey('y$_gen'), min: lo, max: hi, value: _y, wrap: false, pad: 4, width: 104, fontSize: 26, onChanged: (v) => setState(() => _y = v)),
              NumberSpinner(key: ValueKey('m$_gen'), min: 1, max: 12, value: _m, pad: 2, width: 76, onChanged: (v) => setState(() => _m = v)),
              NumberSpinner(key: ValueKey('d$_gen'), min: 1, max: 31, value: _d, pad: 2, width: 76, onChanged: (v) => setState(() => _d = v)),
            ]),
          ),
          const SizedBox(height: 4),
          Center(child: Text(_monthName(), style: TextStyle(color: context.sub, fontWeight: FontWeight.w600))),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() {
                _setFromJdn(selJdn, _src);
                _gen++;
              }),
              icon: const AppIcon('calendar-days', size: 18),
              label: Text(tr('from_selected')),
            ),
          ),
          const Divider(height: 20),
          _row(tr('cal_jalali'), '${j.weekdayName}  ${nd(j.day)} ${j.monthName} ${nd(j.year)}'),
          _row(tr('cal_gregorian'), gFull(g)),
          _row(tr('cal_hijri'), _hijriText(h)),
          const Divider(height: 20),
          Text(tr('hijri_fix'), style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          OptionChips<int>(
            options: [for (final o in const [-2, -1, 0, 1, 2]) (o, nd(o > 0 ? '+$o' : '$o'))],
            value: app.hijriOffset,
            onSelected: (v) {
              final keep = _jdn;
              app.setHijriOffset(v);
              if (_src == 2) setState(() { _setFromJdn(keep, 2); _gen++; });
            },
          ),
          const SizedBox(height: 6),
          Text(tr('hijri_note'), style: TextStyle(fontSize: 12, color: context.sub)),
          const Divider(height: 20),
          _row(tr('days_to_today'), _distance(jdn - todayJdn)),
          _row(tr('days_to_selected'), _distance(jdn - selJdn)),
          const Divider(height: 20),
          Text(tr('add_days'), style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(children: [
            Ltr(child: NumberSpinner(min: -36500, max: 36500, value: _add, wrap: false, pad: 1, width: 110, fontSize: 24, onChanged: (v) => setState(() => _add = v))),
            const SizedBox(width: 12),
            Expanded(child: Text(_add == 0 ? '' : _full(shifted), style: const TextStyle(fontWeight: FontWeight.bold, height: 1.5))),
          ]),
        ]);
      },
    );
  }
}
