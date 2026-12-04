import 'dart:io' show Platform;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'app_state.dart';
import 'fmt.dart';
import 'strings.dart';
import 'ui.dart';

// ---------- پردازش تصویر (در isolate جدا تا برنامه کند نشود) ----------
Uint8List _prepare(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return bytes;
  var o = img.bakeOrientation(decoded);
  const maxSide = 1800;
  if (o.width > maxSide || o.height > maxSide) {
    o = o.width >= o.height ? img.copyResize(o, width: maxSide) : img.copyResize(o, height: maxSide);
  }
  return Uint8List.fromList(img.encodeJpg(o, quality: 90));
}

class _CropJob {
  _CropJob(this.bytes, this.x, this.y, this.w, this.h);
  final Uint8List bytes;
  final int x, y, w, h;
}

Uint8List _cropJob(_CropJob j) {
  final im = img.decodeJpg(j.bytes);
  if (im == null) return j.bytes;
  final c = img.copyCrop(im, x: j.x, y: j.y, width: j.w, height: j.h);
  return Uint8List.fromList(img.encodeJpg(c, quality: 88));
}

/// انتخاب عکس برای گزارش: عکس معمولی یا عکس برش‌خورده (برای مدارک)
class ReportImageField extends StatefulWidget {
  const ReportImageField({super.key, required this.onChanged});
  final ValueChanged<String?> onChanged;
  @override
  State<ReportImageField> createState() => _ReportImageFieldState();
}

class _ReportImageFieldState extends State<ReportImageField> {
  String? _img;
  bool _crop = false;
  bool _busy = false;

  Future<void> _pick(ImageSource src) async {
    setState(() => _busy = true);
    try {
      final x = await ImagePicker().pickImage(source: src, maxWidth: 2200, imageQuality: 92);
      if (x == null) return;
      String? name;
      if (_crop) {
        final raw = await x.readAsBytes();
        final prepared = await compute(_prepare, raw);
        if (!mounted) return;
        final cropped = await Navigator.push<Uint8List>(
          context,
          MaterialPageRoute<Uint8List>(fullscreenDialog: true, builder: (_) => CropPage(prepared)),
        );
        if (cropped == null) return;
        name = await app.saveImageBytes(cropped);
      } else {
        name = await app.saveImage(x);
      }
      if (name == null) return;
      if (_img != null) app.deleteImageFile(_img!);
      if (mounted) setState(() => _img = name);
      widget.onChanged(name);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _remove() {
    if (_img != null) app.deleteImageFile(_img!);
    setState(() => _img = null);
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (_img != null)
        Row(children: [
          ImageThumb(_img!, size: 84),
          const Spacer(),
          IconButton(onPressed: _remove, icon: AppIcon('trash-2', color: Colors.red.shade400)),
        ])
      else ...[
        OptionChips<bool>(
          options: [(false, tr('report_image_normal')), (true, tr('report_image_crop'))],
          value: _crop,
          onSelected: (v) => setState(() => _crop = v),
        ),
        const SizedBox(height: 8),
        Row(children: [
          if (Platform.isAndroid) ...[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _pick(ImageSource.camera),
                icon: AppIcon('camera', size: 18, color: context.accent),
                label: Text(tr('take_photo')),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _busy ? null : () => _pick(ImageSource.gallery),
              icon: AppIcon('image', size: 18, color: context.accent),
              label: Text(Platform.isAndroid ? tr('from_gallery') : tr('from_file')),
            ),
          ),
        ]),
      ],
      if (_busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
    ]);
  }
}

/// پنجرهٔ کوچک ثبت گزارش: «ثبت گزارش» یا «بستن» (N دقیقه بعد دوباره می‌آید)
class ReportDialog extends StatefulWidget {
  const ReportDialog(this.id, {super.key});
  final String id;
  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final TextEditingController _c = TextEditingController();
  String? _img;
  bool _saved = false;

  @override
  void dispose() {
    _c.dispose();
    if (!_saved && _img != null) app.deleteImageFile(_img!);
    super.dispose();
  }

  bool get _canSave => _c.text.trim().isNotEmpty || _img != null;

  void _save() {
    app.addLog(widget.id, 'report', _c.text.trim(), _img);
    app.reportSaved(widget.id);
    _saved = true;
    Navigator.pop(context, 'saved');
  }

  void _later() {
    app.scheduleReport(widget.id); // N دقیقهٔ دیگر دوباره می‌آید
    Navigator.pop(context, 'later');
  }

  @override
  Widget build(BuildContext context) {
    final r = app.byId(widget.id);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              AppIcon('clipboard-list', size: 24, color: context.accent),
              const SizedBox(width: 10),
              Expanded(child: Text(tr('log_report'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            ]),
            if (r != null) ...[
              const SizedBox(height: 8),
              Text(r.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              Text(fmtStamp(r.time), style: TextStyle(fontSize: 12, color: context.sub)),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _c,
              autofocus: true,
              minLines: 3,
              maxLines: 6,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: tr('report_hint'),
                filled: true,
                fillColor: context.bg,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 10),
            ReportImageField(onChanged: (n) => setState(() => _img = n)),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: context.accent, foregroundColor: context.onAccent, minimumSize: const Size.fromHeight(48)),
              onPressed: _canSave ? _save : null,
              child: Text(tr('save_report'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 4),
            TextButton(onPressed: _later, child: Text(tr('dismiss'))),
          ]),
        ),
      ),
    );
  }
}

/// صفحهٔ برش تصویر (برای مدارک)
class CropPage extends StatefulWidget {
  const CropPage(this.bytes, {super.key});
  final Uint8List bytes;
  @override
  State<CropPage> createState() => _CropPageState();
}

class _CropPageState extends State<CropPage> {
  ui.Image? _im;
  Rect _crop = Rect.zero;
  Size _disp = Size.zero;
  double _scale = 1;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    decodeImageFromList(widget.bytes).then((i) {
      if (mounted) setState(() => _im = i);
    });
  }

  void _resize(int corner, Offset d) {
    var l = _crop.left, t = _crop.top, r = _crop.right, b = _crop.bottom;
    if (corner == 0 || corner == 2) {
      l = (l + d.dx).clamp(0.0, r - 40).toDouble();
    } else {
      r = (r + d.dx).clamp(l + 40, _disp.width).toDouble();
    }
    if (corner == 0 || corner == 1) {
      t = (t + d.dy).clamp(0.0, b - 40).toDouble();
    } else {
      b = (b + d.dy).clamp(t + 40, _disp.height).toDouble();
    }
    setState(() => _crop = Rect.fromLTRB(l, t, r, b));
  }

  void _move(Offset d) {
    final nl = (_crop.left + d.dx).clamp(0.0, _disp.width - _crop.width).toDouble();
    final nt = (_crop.top + d.dy).clamp(0.0, _disp.height - _crop.height).toDouble();
    setState(() => _crop = Rect.fromLTWH(nl, nt, _crop.width, _crop.height));
  }

  Future<void> _apply() async {
    final im = _im;
    if (im == null) return;
    setState(() => _busy = true);
    final x = (_crop.left / _scale).round().clamp(0, im.width - 1).toInt();
    final y = (_crop.top / _scale).round().clamp(0, im.height - 1).toInt();
    final w = (_crop.width / _scale).round().clamp(1, im.width - x).toInt();
    final h = (_crop.height / _scale).round().clamp(1, im.height - y).toInt();
    final out = await compute(_cropJob, _CropJob(widget.bytes, x, y, w, h));
    if (mounted) Navigator.pop(context, out);
  }

  Widget _handle(int corner, Offset pos) => Positioned(
        left: pos.dx - 22,
        top: pos.dy - 22,
        width: 44,
        height: 44,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanUpdate: (d) => _resize(corner, d.delta),
          child: Center(
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(color: context.accent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2.5)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(tr('crop_title')),
        actions: [
          TextButton(
            onPressed: (_im == null || _busy) ? null : _apply,
            child: _busy
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(tr('crop_apply'), style: TextStyle(color: context.accent, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
      body: LayoutBuilder(builder: (context, cons) {
        final im = _im;
        if (im == null) return const Center(child: CircularProgressIndicator());
        final iw = im.width.toDouble(), ih = im.height.toDouble();
        final scale = (cons.maxWidth / iw) < (cons.maxHeight / ih) ? cons.maxWidth / iw : cons.maxHeight / ih;
        final disp = Size(iw * scale, ih * scale);
        if (disp != _disp) {
          _disp = disp;
          _scale = scale;
          _crop = Rect.fromLTWH(disp.width * 0.08, disp.height * 0.08, disp.width * 0.84, disp.height * 0.84);
        }
        return Center(
          child: SizedBox(
            width: disp.width,
            height: disp.height,
            child: Stack(children: [
              Positioned.fill(child: Image.memory(widget.bytes, fit: BoxFit.fill)),
              Positioned.fill(child: CustomPaint(painter: _DimPainter(_crop))),
              Positioned.fromRect(
                rect: _crop,
                child: GestureDetector(behavior: HitTestBehavior.opaque, onPanUpdate: (d) => _move(d.delta), child: const SizedBox.expand()),
              ),
              _handle(0, _crop.topLeft),
              _handle(1, _crop.topRight),
              _handle(2, _crop.bottomLeft),
              _handle(3, _crop.bottomRight),
            ]),
          ),
        );
      }),
    );
  }
}

class _DimPainter extends CustomPainter {
  _DimPainter(this.r);
  final Rect r;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(r);
    canvas.drawPath(path, Paint()..color = Colors.black54);
    canvas.drawRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = Colors.white);
  }

  @override
  bool shouldRepaint(_DimPainter old) => old.r != r;
}
