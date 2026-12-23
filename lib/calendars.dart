// تبدیل بین تقویم شمسی، میلادی و قمری (هجری) + محاسبهٔ فاصله و اضافه/کم کردن روز
import 'jalali.dart';

/// شمارهٔ روز ژولینی (JDN) از تاریخ میلادی
int gregorianToJdn(int y, int m, int d) {
  final days = DateTime.utc(y, m, d).difference(DateTime.utc(1970, 1, 1)).inDays;
  return days + 2440588;
}

DateTime jdnToGregorian(int jdn) => DateTime.utc(1970, 1, 1).add(Duration(days: jdn - 2440588));

const int _islamicEpoch = 1948440; // JDN اول محرم سال ۱ (روش جدولی/مدنی)

int _islamicToJdn(int y, int m, int d) =>
    d + ((29.5 * (m - 1)).ceil()) + (y - 1) * 354 + ((3 + 11 * y) ~/ 30) + _islamicEpoch - 1;

class HijriDate {
  const HijriDate(this.year, this.month, this.day);
  final int year, month, day;
}

/// تاریخ قمری (جدولی). [offset] تصحیح رؤیت هلال به روز است (مثلاً ۱- تا ۲+).
HijriDate jdnToHijri(int jdn, {int offset = 0}) {
  final j = jdn + offset;
  final year = ((30 * (j - _islamicEpoch) + 10646) ~/ 10631);
  var month = ((j - (29 + _islamicToJdn(year, 1, 1))) / 29.5).ceil() + 1;
  if (month > 12) month = 12;
  if (month < 1) month = 1;
  final day = j - _islamicToJdn(year, month, 1) + 1;
  return HijriDate(year, month, day);
}

int hijriToJdn(int y, int m, int d, {int offset = 0}) => _islamicToJdn(y, m, d) - offset;

int hijriMonthLength(int y, int m, {int offset = 0}) {
  final start = hijriToJdn(y, m, 1, offset: offset);
  final next = m == 12 ? hijriToJdn(y + 1, 1, 1, offset: offset) : hijriToJdn(y, m + 1, 1, offset: offset);
  return next - start;
}

int jalaliToJdn(Jalali j) {
  final g = j.toDateTime();
  return gregorianToJdn(g.year, g.month, g.day);
}

Jalali jdnToJalali(int jdn) => Jalali.fromDateTime(jdnToGregorian(jdn));

const hijriMonthsFa = ['محرم', 'صفر', 'ربیع‌الاول', 'ربیع‌الثانی', 'جمادی‌الاول', 'جمادی‌الثانی', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذی‌القعده', 'ذی‌الحجه'];
const hijriMonthsEn = ['Muharram', 'Safar', "Rabi' al-awwal", "Rabi' al-thani", 'Jumada al-awwal', 'Jumada al-thani', 'Rajab', "Sha'ban", 'Ramadan', 'Shawwal', "Dhu al-Qi'dah", 'Dhu al-Hijjah'];

/// روز هفته با شنبه=۰ ... جمعه=۶ از روی JDN
int weekdayIndexOfJdn(int jdn) => (jdn + 2) % 7;
