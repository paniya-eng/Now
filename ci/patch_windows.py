"""تنظیمات ویندوز بعد از `flutter create`:
نام برنامه، اندازهٔ پنجره، آیکون کنار ساعت (Tray)، مخفی شدن با ×، تک‌نمونه بودن برنامه و ویجت دسکتاپ (فرایند جدا)."""
import os
import re


def rd(p):
    return open(p, encoding='utf-8').read()


def wr(p, s):
    open(p, 'w', encoding='utf-8').write(s)


TITLE = 'L"Now / \\u0627\\u0644\\u0622\\u0646"'

# ---------- نام فایل اجرایی ----------
cm = 'windows/CMakeLists.txt'
if os.path.exists(cm):
    s = rd(cm)
    s = re.sub(r'set\(BINARY_NAME\s+"[^"]*"\)', 'set(BINARY_NAME "Now")', s, count=1)
    wr(cm, s)
    print('binary name -> Now')

rc = 'windows/runner/Runner.rc'
if os.path.exists(rc):
    s = rd(rc)
    s = s.replace('now_app.exe', 'Now.exe').replace('"now_app"', '"Now"')
    wr(rc, s)

# ---------- main.cpp: عنوان، اندازه، تک‌نمونه بودن، حالت ویجت ----------
MAIN_PROLOGUE = r'''
  // Now فقط یک بار اجرا می‌شود؛ اجرای دوم همان پنجرهٔ باز را نشان می‌دهد. ویجت هم یک فرایند جداست (--widget).
  bool now_is_widget = wcsstr(::GetCommandLineW(), L"--widget") != nullptr;
  bool now_background = wcsstr(::GetCommandLineW(), L"--background") != nullptr;
  HANDLE now_mutex = ::CreateMutexW(nullptr, TRUE, now_is_widget ? L"Local\\NowWidgetInstance" : L"Local\\NowMainInstance");
  if (now_mutex != nullptr && ::GetLastError() == ERROR_ALREADY_EXISTS) {
    if (!now_is_widget) {
      HWND existing = ::FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", __TITLE__);
      if (existing != nullptr) {
        ::PostMessageW(existing, WM_APP + 7, 0, 0);
      }
    }
    return EXIT_SUCCESS;
  }
  g_now_widget_mode = now_is_widget;
  g_now_start_hidden = now_background && !now_is_widget;
'''.replace('__TITLE__', TITLE)

mp = 'windows/runner/main.cpp'
if os.path.exists(mp):
    s = rd(mp)
    s = s.replace('L"now_app"', TITLE)
    s = re.sub(r'size\(1280,\s*720\)', 'size(360, 780)', s)
    m_main = re.search(r'wWinMain\([^)]*\)\s*\{\n', s)
    m_decl = re.search(r'\nint APIENTRY wWinMain', s)
    m_create = re.search(r'window\.Create\((L"[^"]*"),\s*origin,\s*size\)', s)
    if m_main and m_decl and m_create:
        new_create = ('window.Create(now_is_widget ? L"Now Widget" : %s, origin, '
                      'now_is_widget ? Win32Window::Size(330, 148) : size)' % m_create.group(1))
        edits = [
            (m_decl.start(), m_decl.start(), '\nextern bool g_now_widget_mode;\nextern bool g_now_start_hidden;\n'),
            (m_main.end(), m_main.end(), MAIN_PROLOGUE),
            (m_create.start(), m_create.end(), new_create),
        ]
        for start, end, text in sorted(edits, key=lambda e: e[0], reverse=True):
            s = s[:start] + text + s[end:]
        print('main.cpp patched (single instance + widget mode)')
    else:
        print('WARNING: main.cpp template not recognised; title/size only')
    wr(mp, s)

# ---------- flutter_window.cpp: Tray، مخفی شدن با ×، ویجت ----------
INCLUDES = r'''#include <shellapi.h>

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <string>

#include "resource.h"
'''

GLOBALS = r'''
bool g_now_widget_mode = false;
bool g_now_start_hidden = false;
static bool g_close_hides = true;
static bool g_widget_rtl = true;
static NOTIFYICONDATAW g_nid = {};
static bool g_tray_added = false;
static UINT g_taskbar_created_msg = 0;
static std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> g_now_channel;
static const UINT kNowTrayMsg = WM_APP + 1;
static const UINT kNowShowMsg = WM_APP + 7;
static const int kWidgetW = 330;
static const int kWidgetH = 148;
static const int kWidgetGap = 8;
static const int kWidgetRadius = 24;

static void NowShowWindow(HWND h) {
  ShowWindow(h, SW_SHOW);
  if (IsIconic(h)) {
    ShowWindow(h, SW_RESTORE);
  }
  SetForegroundWindow(h);
}

static void NowAddTray(HWND h) {
  ZeroMemory(&g_nid, sizeof(g_nid));
  g_nid.cbSize = sizeof(g_nid);
  g_nid.hWnd = h;
  g_nid.uID = 1;
  g_nid.uFlags = NIF_ICON | NIF_MESSAGE | NIF_TIP;
  g_nid.uCallbackMessage = kNowTrayMsg;
  g_nid.hIcon = LoadIconW(GetModuleHandleW(nullptr), MAKEINTRESOURCEW(IDI_APP_ICON));
  lstrcpynW(g_nid.szTip, L"Now / \u0627\u0644\u0622\u0646", 128);
  g_tray_added = Shell_NotifyIconW(NIM_ADD, &g_nid) != FALSE;
}

static void NowRemoveTray() {
  if (g_tray_added) {
    Shell_NotifyIconW(NIM_DELETE, &g_nid);
    g_tray_added = false;
  }
}

static void NowTrayMenu(HWND h) {
  HMENU menu = CreatePopupMenu();
  AppendMenuW(menu, MF_STRING, 1, L"Show / \u0646\u0645\u0627\u06cc\u0634");
  AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  AppendMenuW(menu, MF_STRING, 2, L"Quit / \u062e\u0631\u0648\u062c");
  POINT pt;
  GetCursorPos(&pt);
  SetForegroundWindow(h);
  int cmd = TrackPopupMenu(menu, TPM_RETURNCMD | TPM_RIGHTBUTTON, pt.x, pt.y, 0, h, nullptr);
  PostMessageW(h, WM_NULL, 0, 0);
  DestroyMenu(menu);
  if (cmd == 1) {
    NowShowWindow(h);
  } else if (cmd == 2) {
    g_close_hides = false;
    DestroyWindow(h);
  }
}

// شکل پنجرهٔ ویجت = دو مستطیل گرد (کارت تاریخ و کارت ساعت)؛ بیرون از آن‌ها کاملاً نامرئی است
static void NowApplyWidgetShape(HWND h) {
  double scale = FlutterDesktopGetDpiForHWND(h) / 96.0;
  int w = static_cast<int>(kWidgetW * scale);
  int ht = static_cast<int>(kWidgetH * scale);
  int gap = static_cast<int>(kWidgetGap * scale);
  int r = static_cast<int>(kWidgetRadius * 2 * scale);
  double total = kWidgetW - kWidgetGap;
  int date_w = static_cast<int>(total * 5.0 / 11.0 * scale);
  int clock_w = static_cast<int>(total * 6.0 / 11.0 * scale);
  int w1 = g_widget_rtl ? clock_w : date_w;  // کارت سمت چپ
  int x2 = w1 + gap;                         // کارت سمت راست
  HRGN a = CreateRoundRectRgn(0, 0, w1 + 1, ht + 1, r, r);
  HRGN b = CreateRoundRectRgn(x2, 0, w + 1, ht + 1, r, r);
  CombineRgn(a, a, b, RGN_OR);
  DeleteObject(b);
  SetWindowRgn(h, a, TRUE);
}

static void NowSetupWidgetWindow(HWND h, int px, int py, bool has_pos) {
  DWORD st = static_cast<DWORD>(GetWindowLongPtr(h, GWL_STYLE));
  st &= ~(WS_CAPTION | WS_THICKFRAME | WS_SYSMENU | WS_MINIMIZEBOX | WS_MAXIMIZEBOX);
  st |= WS_POPUP;
  SetWindowLongPtr(h, GWL_STYLE, static_cast<LONG_PTR>(st));
  DWORD ex = static_cast<DWORD>(GetWindowLongPtr(h, GWL_EXSTYLE));
  ex |= (WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE);
  SetWindowLongPtr(h, GWL_EXSTYLE, static_cast<LONG_PTR>(ex));
  double scale = FlutterDesktopGetDpiForHWND(h) / 96.0;
  int w = static_cast<int>(kWidgetW * scale);
  int ht = static_cast<int>(kWidgetH * scale);
  int x = px;
  int y = py;
  if (!has_pos) {
    RECT wa;
    SystemParametersInfo(SPI_GETWORKAREA, 0, &wa, 0);
    int margin = static_cast<int>(20 * scale);
    x = wa.right - w - margin;
    y = wa.top + margin;
  }
  SetWindowPos(h, HWND_BOTTOM, x, y, w, ht, SWP_NOACTIVATE | SWP_FRAMECHANGED | SWP_SHOWWINDOW);
  NowApplyWidgetShape(h);
}
'''

CHANNEL = r'''
  g_now_channel = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(), "now/window",
      &flutter::StandardMethodCodec::GetInstance());
  HWND now_hwnd = GetHandle();
  g_now_channel->SetMethodCallHandler(
      [now_hwnd](const flutter::MethodCall<flutter::EncodableValue>& call,
                 std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        const std::string& m = call.method_name();
        if (m == "closeMode") {
          const bool* v = std::get_if<bool>(call.arguments());
          if (v) g_close_hides = *v;
          result->Success();
        } else if (m == "restore") {
          NowShowWindow(now_hwnd);
          result->Success();
        } else if (m == "quit") {
          g_close_hides = false;
          DestroyWindow(now_hwnd);
          result->Success();
        } else if (m == "widgetInit") {
          const flutter::EncodableList* list = std::get_if<flutter::EncodableList>(call.arguments());
          if (list && list->size() >= 4) {
            g_widget_rtl = std::get<int>((*list)[0]) != 0;
            int px = std::get<int>((*list)[1]);
            int py = std::get<int>((*list)[2]);
            bool has_pos = std::get<int>((*list)[3]) != 0;
            NowSetupWidgetWindow(now_hwnd, px, py, has_pos);
          }
          result->Success();
        } else if (m == "widgetDrag") {
          ReleaseCapture();
          SendMessage(now_hwnd, WM_NCLBUTTONDOWN, HTCAPTION, 0);
          RECT rc;
          GetWindowRect(now_hwnd, &rc);
          flutter::EncodableList out;
          out.push_back(flutter::EncodableValue(static_cast<int>(rc.left)));
          out.push_back(flutter::EncodableValue(static_cast<int>(rc.top)));
          result->Success(flutter::EncodableValue(out));
        } else {
          result->NotImplemented();
        }
      });
  if (!g_now_widget_mode) {
    g_taskbar_created_msg = RegisterWindowMessageW(L"TaskbarCreated");
    NowAddTray(now_hwnd);
  }
'''

HANDLER = r'''
  if (message == kNowShowMsg && !g_now_widget_mode) {
    NowShowWindow(hwnd);
    return 0;
  }
  if (g_now_widget_mode) {
    if (message == WM_WINDOWPOSCHANGING) {
      WINDOWPOS* wp = reinterpret_cast<WINDOWPOS*>(lparam);
      wp->hwndInsertAfter = HWND_BOTTOM;
      wp->flags &= ~SWP_NOZORDER;
    } else if (message == WM_MOUSEACTIVATE) {
      return MA_NOACTIVATE;
    }
  } else {
    if (message == kNowTrayMsg) {
      UINT ev = LOWORD(lparam);
      if (ev == WM_LBUTTONUP || ev == WM_LBUTTONDBLCLK) {
        NowShowWindow(hwnd);
      } else if (ev == WM_RBUTTONUP) {
        NowTrayMenu(hwnd);
      }
      return 0;
    }
    if (g_taskbar_created_msg != 0 && message == g_taskbar_created_msg) {
      NowAddTray(hwnd);
      return 0;
    }
    if (message == WM_CLOSE && g_close_hides) {
      ShowWindow(hwnd, SW_HIDE);
      return 0;
    }
  }
'''

SHOW_CB = r'''if (!g_now_start_hidden) {
      if (g_now_widget_mode) {
        ShowWindow(GetHandle(), SW_SHOWNOACTIVATE);
      } else {
        this->Show();
      }
    }'''


def patch_cpp(src):
    """اگر الگوی قالب پیدا نشد، None برمی‌گرداند (برنامه بدون این قابلیت‌ها ساخته می‌شود)."""
    m_inc = re.search(r'#include "flutter_window.h"\n', src)
    m_ctor = re.search(r'\nFlutterWindow::FlutterWindow\(', src)
    m_child = re.search(r'SetChildContent\([^;]*\);\n', src)
    m_msg = re.search(r'FlutterWindow::MessageHandler\([^)]*\)\s*noexcept\s*\{\n', src)
    m_dest = re.search(r'void FlutterWindow::OnDestroy\(\)\s*\{\n', src)
    m_show = re.search(r'this->Show\(\);', src)
    if not (m_inc and m_ctor and m_child and m_msg and m_dest and m_show):
        return None
    out = src
    # از انتها به ابتدا درج می‌کنیم تا جایگاه‌ها جابه‌جا نشوند
    edits = [
        (m_inc.end(), m_inc.end(), INCLUDES),
        (m_ctor.start(), m_ctor.start(), '\n' + GLOBALS),
        (m_show.start(), m_show.end(), SHOW_CB),
        (m_child.end(), m_child.end(), CHANNEL),
        (m_dest.end(), m_dest.end(), '  NowRemoveTray();\n'),
        (m_msg.end(), m_msg.end(), HANDLER),
    ]
    for start, end, text in sorted(edits, key=lambda e: e[0], reverse=True):
        out = out[:start] + text + out[end:]
    return out


fw = 'windows/runner/flutter_window.cpp'
if os.path.exists(fw):
    patched = patch_cpp(rd(fw))
    if patched is None:
        print('WARNING: flutter_window.cpp template not recognised; skipping native window features')
    else:
        wr(fw, patched)
        print('native window features added (tray, hide on close, widget)')
