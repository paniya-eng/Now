// متن‌های برنامه به دو زبان فارسی و انگلیسی
class Tr {
  static String lang = 'fa';
  static bool get fa => lang == 'fa';
  static String t(String k) => (fa ? _fa : _en)[k] ?? k;

  static String nd(Object n) {
    final s = n.toString();
    if (!fa) return s;
    const p = '۰۱۲۳۴۵۶۷۸۹';
    final b = StringBuffer();
    for (final c in s.codeUnits) {
      b.write(c >= 48 && c <= 57 ? p[c - 48] : String.fromCharCode(c));
    }
    return b.toString();
  }

  static const _jmFa = ['فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور', 'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'];
  static const _jmEn = ['Farvardin', 'Ordibehesht', 'Khordad', 'Tir', 'Mordad', 'Shahrivar', 'Mehr', 'Aban', 'Azar', 'Dey', 'Bahman', 'Esfand'];
  static const _wdFa = ['شنبه', 'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه'];
  static const _wdEn = ['Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  static const _wsFa = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];
  static const _wsEn = ['Sa', 'Su', 'Mo', 'Tu', 'We', 'Th', 'Fr'];
  static const _gmFa = ['ژانویه', 'فوریه', 'مارس', 'آوریل', 'مه', 'ژوئن', 'ژوئیه', 'اوت', 'سپتامبر', 'اکتبر', 'نوامبر', 'دسامبر'];
  static const _gmEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  static String jMonth(int m) => (fa ? _jmFa : _jmEn)[m - 1];
  static String weekday(int i) => (fa ? _wdFa : _wdEn)[i];
  static String weekdayShort(int i) => (fa ? _wsFa : _wsEn)[i];
  static String gMonth(int m) => (fa ? _gmFa : _gmEn)[m - 1];

  static const _fa = {
    'home': 'خانه', 'calendar': 'تقویم', 'clock': 'ساعت', 'search': 'جستجو', 'profile': 'پروفایل',
    'new_reminder': 'یادآوری جدید', 'edit_reminder': 'ویرایش یادآوری', 'reminders': 'یادآوری‌ها',
    'no_reminders_today': 'برای امروز یادآوری‌ای نیست', 'no_reminders_day': 'برای این روز یادآوری‌ای نیست',
    'occasions': 'مناسبت‌ها', 'no_occasion': 'امروز مناسبت ثبت‌شده‌ای نیست', 'no_occasion_day': 'مناسبتی برای این روز ثبت نشده',
    'holiday': 'تعطیل', 'archive': 'بایگانی', 'archive_empty': 'بایگانی خالی است', 'delete_all': 'حذف همه',
    'confirm_delete_all': 'همهٔ موارد بایگانی حذف شود؟', 'done_moved': 'به بایگانی رفت', 'undo': 'بازگردانی',
    'title_hint': 'عنوان یادآوری', 'date': 'تاریخ', 'time': 'ساعت', 'save': 'ذخیره', 'cancel': 'انصراف',
    'delete': 'حذف', 'ok': 'تأیید', 'add_reminder': 'افزودن یادآوری', 'add_occasion': 'افزودن مناسبت',
    'occasion_title': 'عنوان مناسبت', 'repeat_yearly': 'تکرار هر سال', 'my_occasions': 'مناسبت‌های من',
    'world_clock': 'ساعت جهانی', 'add_city': 'افزودن شهر', 'choose_city': 'انتخاب شهر', 'max_cities': 'حداکثر ۳ شهر',
    'timer': 'تایمر', 'stopwatch': 'کورنومتر', 'start': 'شروع', 'pause': 'توقف', 'resume': 'ادامه',
    'reset': 'ریست', 'lap': 'دور', 'laps': 'دورها', 'hours': 'ساعت', 'minutes': 'دقیقه', 'seconds': 'ثانیه',
    'timer_done': 'زمان تایمر تمام شد', 'search_hint': 'جستجو در یادآوری‌ها و مناسبت‌ها',
    'search_empty': 'عبارتی را بنویس تا بین یادآوری‌ها و مناسبت‌ها جستجو کنم', 'no_results': 'نتیجه‌ای پیدا نشد',
    'sec_reminders': 'یادآوری‌ها', 'sec_archived': 'بایگانی', 'sec_my_occ': 'مناسبت‌های من', 'sec_builtin': 'مناسبت‌های تقویم',
    'language': 'زبان', 'appearance': 'ظاهر', 'theme': 'حالت نمایش', 'light': 'روشن', 'dark': 'تاریک', 'system': 'خودکار',
    'color': 'رنگ', 'font': 'فونت', 'font_app': 'فونت برنامه', 'font_system': 'فونت سیستم', 'font_size': 'اندازهٔ متن',
    'small': 'کوچک', 'normal': 'متوسط', 'large': 'بزرگ', 'clock_settings': 'ساعت', 'h24': 'نمایش ۲۴ ساعته',
    'show_seconds': 'نمایش ثانیه', 'reminder_settings': 'تنظیمات یادآوری', 'silent_after': 'توقف خودکار زنگ بعد از',
    'snooze_len': 'مدت تعویق (Snooze)', 'never': 'هرگز', 'min_unit': 'دقیقه',
    'reminder_note': 'زنگ هشدار با اعلان سیستم هم کار می‌کند؛ در اندروید حتی وقتی برنامه بسته است. در ویندوز برنامه باید در کنار ساعت (Tray) در حال اجرا باشد.',
    'about': 'دربارهٔ برنامه', 'version': 'نسخه', 'credits': 'آیکون‌ها: Lucide (ISC) • مناسبت‌های جهانی: سازمان ملل، یونسکو و WHO (un.org/en/observances) • فونت: پوشهٔ fonts',
    'today': 'امروز', 'tomorrow': 'فردا', 'yesterday': 'دیروز', 'am': 'ق.ظ', 'pm': 'ب.ظ',
    'note_hint': 'توضیحات (اختیاری)', 'category': 'دسته‌بندی (اختیاری)', 'no_category': 'بدون دسته', 'new_category': 'دستهٔ جدید',
    'edit_category': 'ویرایش دسته', 'cat_name': 'نام دسته', 'cat_color': 'رنگ', 'categories': 'دسته‌بندی‌ها', 'cat_deleted': 'دستهٔ حذف‌شده',
    'cat_active': 'فعال', 'cat_archived': 'بایگانی', 'no_categories': 'هنوز دسته‌ای نساخته‌ای',
    'confirm_delete_cat': 'این دسته حذف شود؟ یادآوری‌های فعال بدون دسته می‌شوند و روی یادآوری‌های بایگانی‌شده نام این دسته باقی می‌ماند.',
    'repeat': 'تکرار', 'rep_none': 'بدون تکرار', 'every': 'هر', 'image': 'تصویر (اختیاری)', 'take_photo': 'عکس گرفتن',
    'from_gallery': 'انتخاب از گالری', 'from_file': 'انتخاب تصویر', 'replace': 'تغییر', 'remove': 'حذف',
    'hold_hint': 'برای تغییر سریع، دکمه‌های ▲ ▼ را نگه دار یا چرخ ماوس را بچرخان',
    'notify_before': 'یادآوری زودتر از موعد', 'lead_note': 'در لحظهٔ موعد هم یادآوری می‌شود. می‌توانی چند گزینه را هم‌زمان انتخاب کنی. هشدار زودتر هم با همین روش (برنامه باز یا در پس‌زمینه) نمایش داده می‌شود.',
    'sec_categories': 'دسته‌بندی‌ها', 'add_in_category': 'افزودن یادآوری در این دسته', 'manage_categories': 'مدیریت دسته‌بندی‌ها',
    'alarm_sound': 'صدای زنگ', 'add_sound': 'افزودن صدای دلخواه', 'sound_bell': 'زنگ', 'sound_chime': 'ملودی ملایم',
    'sound_beep': 'بوق دیجیتال', 'sound_melody': 'ملودی بیدارباش', 'sound_hint': 'فایل صوتی دلخواهت (mp3 ،wav و...) را اضافه کن؛ یک نسخه از آن داخل برنامه ذخیره می‌شود.',
    'snooze_word': 'تعویق', 'dismiss': 'بستن', 'mark_done': 'انجام شد',
    'sync_title': 'همگام‌سازی ویندوز و موبایل', 'sync_hint': 'برای همگام‌سازی ابتدا یک سرور همگام‌سازی راه بینداز (پوشهٔ server)، آدرسش را وارد کن و با شمارهٔ موبایلت وارد حساب شو. بعد در ویندوز و موبایل با همان حساب وارد شو.',
    'sync_url': 'آدرس سرور (مثلاً 192.168.1.5:8787)', 'sync_key': 'کلید همگام‌سازی (حداقل ۸ نویسه)', 'sync_auto': 'همگام‌سازی خودکار',
    'sync_now': 'همگام‌سازی همین حالا', 'sync_save': 'ذخیره و همگام‌سازی', 'sync_never': 'هنوز همگام‌سازی نشده', 'sync_last': 'آخرین همگام‌سازی',
    'sync_running': 'در حال همگام‌سازی...', 'sync_err_auth': 'کلید پذیرفته نشد', 'sync_err_net': 'اتصال به سرور برقرار نشد', 'sync_err_other': 'خطا',
    'clock_title': 'ساعت برنامه', 'clock_set': 'تنظیم ساعت', 'clock_reset': 'برگشت به ساعت دستگاه',
    'clock_note': 'فقط ساعت و تاریخ داخل برنامه و زمان هشدارها تغییر می‌کند؛ ساعت خود گوشی یا ویندوز عوض نمی‌شود.',
    'desktop_group': 'ویندوز', 'run_startup': 'اجرا با روشن شدن ویندوز', 'close_tray': 'دکمهٔ × پنجره را کوچک می‌کند و برنامه برای زنگ در پس‌زمینه می‌ماند',
    'widget_mode': 'نمایش ویجت روی دسکتاپ', 'tray_show': 'نمایش برنامه', 'tray_widget': 'ویجت دسکتاپ', 'tray_quit': 'خروج', 'widget_back': 'بازگشت به برنامه',
    'bg_title': 'زنگ وقتی گوشی قفل است',
    'bg_note': 'برای اینکه زنگ در حالت قفل و بسته بودن برنامه هم بخورد: دسترسی «اعلان‌ها» و «آلارم و یادآور دقیق» را به برنامه بده و باتری برنامه را روی «بدون محدودیت» بگذار. اگر صدای دلخواه انتخاب کرده باشی، در حالت قفل صدای «زنگ» پخش می‌شود.',
    'share': 'اشتراک‌گذاری',
    'test_alarm': 'اعلان آزمایشی (۱۰ ثانیه دیگر)', 'test_alarm_sent': 'اعلان آزمایشی برنامه‌ریزی شد؛ ۱۰ ثانیه دیگر ببین. می‌توانی برنامه را ببندی و گوشی را قفل کنی.',
    'account': 'حساب کاربری', 'login': 'ورود', 'register': 'ثبت‌نام', 'logout': 'خروج از حساب', 'phone': 'شماره موبایل', 'password': 'رمز عبور',
    'name': 'نام', 'otp_code': 'کد تأیید پیامکی', 'send_code': 'ارسال کد', 'not_logged_in': 'وارد حساب نشده‌ای',
    'login_for_sync': 'برای همگام‌سازی ابتدا وارد حساب کاربری شو', 'logged_as': 'وارد شده', 'change_photo': 'تغییر عکس', 'remove_photo': 'حذف عکس',
    'server_addr': 'آدرس سرور همگام‌سازی', 'server_first': 'آدرس سرور را وارد کن', 'err_phone': 'شمارهٔ موبایل درست نیست', 'err_pass': 'رمز عبور حداقل ۶ نویسه باشد',
    'err_exists': 'این شماره قبلاً ثبت‌نام کرده', 'err_login': 'شماره یا رمز اشتباه است', 'err_code': 'کد تأیید اشتباه یا منقضی است', 'err_wait': 'کمی صبر کن و دوباره امتحان کن',
    'otp_sent': 'کد تأیید با پیامک برایت فرستاده شد؛ آن را وارد کن و دوباره «ثبت‌نام» را بزن.', 'edit_name': 'ویرایش نام', 'confirm_logout': 'از حساب خارج می‌شوی؟',
    'settings': 'تنظیمات', 'about_us': 'دربارهٔ ما', 'profile_section': 'پروفایل', 'contact': 'ارتباط با ما', 'send_feedback': 'ارسال دیدگاه و پیشنهاد',
    'feedback_subject': 'دیدگاه دربارهٔ Now / الآن', 'email_copied': 'ایمیل کپی شد', 'copy_email': 'کپی ایمیل',
    'about_desc': 'Now / الآن: تقویم شمسی، ساعت، یادآوری هوشمند با زنگ و گزارش، دسته‌بندی، ویجت و همگام‌سازی ویندوز و موبایل.',
    'server_group': 'سرور همگام‌سازی', 'general_group': 'ظاهر و زبان',
    'followup': 'یادآوری پیگیری', 'followup_after': 'پنجرهٔ ثبت گزارش هر ... دقیقه (تا گزارش نوشته شود)', 'off': 'خاموش', 'followup_title': 'پیگیری یادآوری',
    'report_hint': 'گزارش (اختیاری)', 'save_report': 'ثبت گزارش', 'log_title': 'گزارش و گردش کار', 'log_created': 'ساخته شد', 'log_fired': 'یادآوری زد',
    'log_followup': 'یادآوری پیگیری', 'log_snooze': 'تعویق', 'log_done': 'انجام شد', 'log_report': 'گزارش', 'add_report': 'افزودن گزارش', 'no_log': 'هنوز موردی ثبت نشده',
    'custom_color': 'رنگ دلخواه', 'pick_color': 'انتخاب رنگ', 'exit_app': 'خروج کامل از برنامه',
    'close_min': 'دکمهٔ × پنجره را کوچک می‌کند و برنامه برای زنگ در پس‌زمینه می‌ماند',
    'widget_title': 'ویجت‌ها', 'widget_howto_android': 'ویجت اندروید: روی صفحهٔ اصلی گوشی انگشتت را نگه دار ← Widgets ← «Now / الآن» (دو مدل: سفید و شفاف) ← ویجت را روی صفحه بگذار.',
    'widget_howto_win': 'ویجت ویندوز: کلید زیر را روشن کن؛ فقط دو کارت تاریخ و ساعت کنار دسکتاپ (بالا-راست) می‌ماند، پشت برنامه‌ها. با کشیدن جابه‌جا می‌شود و با لمس آن، صفحهٔ اصلی برنامه باز می‌شود. برای اینکه با روشن شدن ویندوز بالا بیاید، «اجرا با روشن شدن ویندوز» را هم روشن کن.',
    'ask_report': 'درخواست ثبت گزارش برای این یادآوری', 'report_image_normal': 'عکس معمولی', 'report_image_crop': 'عکس برش‌خورده (مدرک)',
    'crop_title': 'برش تصویر', 'crop_apply': 'اعمال',
    'converter': 'تبدیل تاریخ', 'cal_jalali': 'شمسی', 'cal_gregorian': 'میلادی', 'cal_hijri': 'قمری', 'hijri_fix': 'تصحیح قمری (روز)',
    'hijri_note': 'تقویم قمری رسمی ایران به رؤیت هلال بستگی دارد و با محاسبه ممکن است ۱ تا ۲ روز فرق کند؛ در صورت نیاز تصحیح کن.',
    'from_selected': 'روز انتخاب‌شدهٔ تقویم', 'days_to_today': 'فاصله تا امروز', 'days_to_selected': 'فاصله تا روز انتخاب‌شده',
    'days_after': 'روز بعد', 'days_before': 'روز قبل', 'same_day': 'همان روز', 'add_days': 'اضافه یا کم کردن روز', 'day_word': 'روز', 'hijri_suffix': 'هـ.ق',
    'widget_enable': 'نمایش ویجت روی دسکتاپ (همیشه، پشت برنامه‌ها)',
    'select_date': 'انتخاب تاریخ', 'select_time': 'انتخاب ساعت', 'empty_title': 'عنوان را وارد کن',
  };

  static const _en = {
    'home': 'Home', 'calendar': 'Calendar', 'clock': 'Clock', 'search': 'Search', 'profile': 'Profile',
    'new_reminder': 'New reminder', 'edit_reminder': 'Edit reminder', 'reminders': 'Reminders',
    'no_reminders_today': 'No reminders for today', 'no_reminders_day': 'No reminders for this day',
    'occasions': 'Occasions', 'no_occasion': 'No occasions today', 'no_occasion_day': 'No occasions for this day',
    'holiday': 'Holiday', 'archive': 'Archive', 'archive_empty': 'Archive is empty', 'delete_all': 'Delete all',
    'confirm_delete_all': 'Delete everything in the archive?', 'done_moved': 'Moved to archive', 'undo': 'Undo',
    'title_hint': 'Reminder title', 'date': 'Date', 'time': 'Time', 'save': 'Save', 'cancel': 'Cancel',
    'delete': 'Delete', 'ok': 'OK', 'add_reminder': 'Add reminder', 'add_occasion': 'Add occasion',
    'occasion_title': 'Occasion title', 'repeat_yearly': 'Repeat every year', 'my_occasions': 'My occasions',
    'world_clock': 'World clock', 'add_city': 'Add city', 'choose_city': 'Choose a city', 'max_cities': 'Up to 3 cities',
    'timer': 'Timer', 'stopwatch': 'Stopwatch', 'start': 'Start', 'pause': 'Pause', 'resume': 'Resume',
    'reset': 'Reset', 'lap': 'Lap', 'laps': 'Laps', 'hours': 'Hours', 'minutes': 'Minutes', 'seconds': 'Seconds',
    'timer_done': "Time's up", 'search_hint': 'Search reminders and occasions',
    'search_empty': 'Type something to search reminders and occasions', 'no_results': 'No results',
    'sec_reminders': 'Reminders', 'sec_archived': 'Archive', 'sec_my_occ': 'My occasions', 'sec_builtin': 'Calendar occasions',
    'language': 'Language', 'appearance': 'Appearance', 'theme': 'Theme', 'light': 'Light', 'dark': 'Dark', 'system': 'System',
    'color': 'Color', 'font': 'Font', 'font_app': 'App font', 'font_system': 'System font', 'font_size': 'Text size',
    'small': 'Small', 'normal': 'Medium', 'large': 'Large', 'clock_settings': 'Clock', 'h24': '24-hour time',
    'show_seconds': 'Show seconds', 'reminder_settings': 'Reminder settings', 'silent_after': 'Silent after',
    'snooze_len': 'Snooze length', 'never': 'Never', 'min_unit': 'min',
    'reminder_note': 'Alarms also work through system notifications; on Android even when the app is closed. On Windows the app must keep running in the tray.',
    'about': 'About', 'version': 'Version', 'credits': 'Icons: Lucide (ISC) • Global days: UN, UNESCO, WHO (un.org/en/observances) • Font: see the fonts folder',
    'today': 'Today', 'tomorrow': 'Tomorrow', 'yesterday': 'Yesterday', 'am': 'AM', 'pm': 'PM',
    'note_hint': 'Notes (optional)', 'category': 'Category (optional)', 'no_category': 'No category', 'new_category': 'New category',
    'edit_category': 'Edit category', 'cat_name': 'Category name', 'cat_color': 'Color', 'categories': 'Categories', 'cat_deleted': 'deleted category',
    'cat_active': 'active', 'cat_archived': 'archived', 'no_categories': 'No categories yet',
    'confirm_delete_cat': 'Delete this category? Active reminders become uncategorized; archived reminders keep this category name as a label.',
    'repeat': 'Repeat', 'rep_none': 'No repeat', 'every': 'Every', 'image': 'Image (optional)', 'take_photo': 'Take photo',
    'from_gallery': 'Choose from gallery', 'from_file': 'Choose image', 'replace': 'Change', 'remove': 'Remove',
    'hold_hint': 'Hold the ▲ ▼ buttons for fast change, or use the mouse wheel',
    'notify_before': 'Remind me earlier', 'lead_note': 'You are always reminded at the exact time too. You can pick several options. Early alerts work the same way (app open or in the background).',
    'sec_categories': 'Categories', 'add_in_category': 'Add reminder in this category', 'manage_categories': 'Manage categories',
    'alarm_sound': 'Alarm sound', 'add_sound': 'Add your own sound', 'sound_bell': 'Bell', 'sound_chime': 'Soft chime',
    'sound_beep': 'Digital beep', 'sound_melody': 'Wake-up melody', 'sound_hint': 'Add your own audio file (mp3, wav, ...); a copy is stored inside the app.',
    'snooze_word': 'Snooze', 'dismiss': 'Dismiss', 'mark_done': 'Done',
    'sync_title': 'Windows & phone sync', 'sync_hint': 'To sync, run a sync server (server folder), enter its address and sign in with your mobile number. Then sign in with the same account on Windows and phone.',
    'sync_url': 'Server address (e.g. 192.168.1.5:8787)', 'sync_key': 'Sync key (at least 8 characters)', 'sync_auto': 'Automatic sync',
    'sync_now': 'Sync now', 'sync_save': 'Save and sync', 'sync_never': 'Not synced yet', 'sync_last': 'Last sync',
    'sync_running': 'Syncing...', 'sync_err_auth': 'Key was not accepted', 'sync_err_net': 'Could not reach the server', 'sync_err_other': 'Error',
    'clock_title': 'App clock', 'clock_set': 'Set time', 'clock_reset': 'Back to device time',
    'clock_note': 'Only the time and date inside the app and the alarm times change; the phone or Windows clock itself is untouched.',
    'desktop_group': 'Windows', 'run_startup': 'Start with Windows', 'close_tray': 'The × button minimizes the window and keeps the app running for alarms',
    'widget_mode': 'Show desktop widget', 'tray_show': 'Show app', 'tray_widget': 'Desktop widget', 'tray_quit': 'Quit', 'widget_back': 'Back to app',
    'bg_title': 'Alarm when the phone is locked',
    'bg_note': 'To ring while the phone is locked or the app is closed: allow Notifications and Alarms & reminders for the app, and set its battery usage to Unrestricted. If you picked a custom sound, the built-in Bell plays while locked.',
    'share': 'Share',
    'test_alarm': 'Test alarm (in 10 seconds)', 'test_alarm_sent': 'Test alarm scheduled; watch in 10 seconds. You can close the app and lock the phone.',
    'account': 'Account', 'login': 'Log in', 'register': 'Sign up', 'logout': 'Log out', 'phone': 'Mobile number', 'password': 'Password',
    'name': 'Name', 'otp_code': 'SMS verification code', 'send_code': 'Send code', 'not_logged_in': 'You are not signed in',
    'login_for_sync': 'Sign in to an account first to use sync', 'logged_as': 'Signed in', 'change_photo': 'Change photo', 'remove_photo': 'Remove photo',
    'server_addr': 'Sync server address', 'server_first': 'Enter the server address', 'err_phone': 'Invalid mobile number', 'err_pass': 'Password must be at least 6 characters',
    'err_exists': 'This number is already registered', 'err_login': 'Wrong number or password', 'err_code': 'Wrong or expired code', 'err_wait': 'Please wait a bit and try again',
    'otp_sent': 'A verification code was sent by SMS; enter it and tap Sign up again.', 'edit_name': 'Edit name', 'confirm_logout': 'Log out of your account?',
    'settings': 'Settings', 'about_us': 'About', 'profile_section': 'Profile', 'contact': 'Contact us', 'send_feedback': 'Send feedback or suggestions',
    'feedback_subject': 'Feedback about Now / الآن', 'email_copied': 'Email copied', 'copy_email': 'Copy email',
    'about_desc': 'Now / الآن: Jalali calendar, clock, smart reminders with alarm and reports, categories, widgets, and Windows–phone sync.',
    'server_group': 'Sync server', 'general_group': 'Look & language',
    'followup': 'Follow-up reminder', 'followup_after': 'Report window every ... minutes (until a report is written)', 'off': 'Off', 'followup_title': 'Reminder follow-up',
    'report_hint': 'Report (optional)', 'save_report': 'Save report', 'log_title': 'Report & workflow', 'log_created': 'Created', 'log_fired': 'Reminder rang',
    'log_followup': 'Follow-up reminder', 'log_snooze': 'Snoozed', 'log_done': 'Done', 'log_report': 'Report', 'add_report': 'Add report', 'no_log': 'Nothing recorded yet',
    'custom_color': 'Custom color', 'pick_color': 'Pick a color', 'exit_app': 'Quit app completely',
    'close_min': 'The × button minimizes the window and keeps the app running for alarms',
    'widget_title': 'Widgets', 'widget_howto_android': 'Android widget: long-press the home screen → Widgets → "Now / الآن" (two styles: white and transparent) → place it on the screen.',
    'widget_howto_win': 'Windows widget: turn the switch on; only the date and clock cards stay on the desktop (top-right), behind your apps. Drag to move it; tap it to open the main screen. Also turn on "Start with Windows" so it appears when Windows starts.',
    'ask_report': 'Ask for a report on this reminder', 'report_image_normal': 'Normal photo', 'report_image_crop': 'Cropped photo (document)',
    'crop_title': 'Crop image', 'crop_apply': 'Apply',
    'converter': 'Date converter', 'cal_jalali': 'Jalali', 'cal_gregorian': 'Gregorian', 'cal_hijri': 'Hijri', 'hijri_fix': 'Hijri correction (days)',
    'hijri_note': "Iran's official Hijri calendar depends on moon sighting, so the computed date can differ by 1–2 days; adjust if needed.",
    'from_selected': 'Calendar selected day', 'days_to_today': 'Distance to today', 'days_to_selected': 'Distance to selected day',
    'days_after': 'days after', 'days_before': 'days before', 'same_day': 'same day', 'add_days': 'Add or subtract days', 'day_word': 'days', 'hijri_suffix': 'AH',
    'widget_enable': 'Show desktop widget (always, behind apps)',
    'select_date': 'Select date', 'select_time': 'Select time', 'empty_title': 'Enter a title',
  };
}

String tr(String k) => Tr.t(k);
String nd(Object n) => Tr.nd(n);
