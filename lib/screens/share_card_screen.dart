import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import '../models/duaa_model.dart';
import '../ornament.dart';
import '../theme.dart';
import '../widgets.dart';

enum CardRatio {
  square('مربع 1:1', Size(360, 360)),
  story('ستوري 9:16', Size(360, 640)),
  wide('عريض 16:9', Size(640, 360));

  const CardRatio(this.label, this.size);

  final String label;

  /// المقاس المنطقي؛ يُصدَّر بثلاثة أضعافه (1080 بكسل للضلع الأقصر).
  final Size size;
}

class CardStyle {
  const CardStyle(this.name, this.colors, this.text, this.accent);

  final String name;
  final List<Color> colors;
  final Color text;
  final Color accent;
}

const _styles = [
  CardStyle('زمردي', [Color(0xFF1E4640), Color(0xFF0F2A26)], Colors.white, AppColors.gold),
  CardStyle('كريمي', [Color(0xFFFCF9F0), Color(0xFFEFE6D0)], Color(0xFF1E4640), Color(0xFF8C7035)),
  CardStyle('ليلي', [Color(0xFF1B2A4A), Color(0xFF0B1226)], Colors.white, Color(0xFFE0C27B)),
  CardStyle('عنابي', [Color(0xFF5A1F33), Color(0xFF2E0E19)], Colors.white, Color(0xFFE2C48A)),
];

class ShareCardScreen extends StatefulWidget {
  const ShareCardScreen({super.key, required this.duaa});

  final DuaaModel duaa;

  @override
  State<ShareCardScreen> createState() => _ShareCardScreenState();
}

class _ShareCardScreenState extends State<ShareCardScreen> {
  final _cardKey = GlobalKey();
  final _shareButtonKey = GlobalKey();
  CardRatio _ratio = CardRatio.square;
  CardStyle _style = _styles.first;
  bool _showSource = true;
  bool _busy = false;

  Future<Uint8List> _capture() async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary = _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on GalException catch (error) {
      _message(error.type == GalExceptionType.accessDenied
          ? 'اسمح للتطبيق بالوصول إلى الصور من الإعدادات'
          : 'تعذر حفظ الصورة');
    } catch (error) {
      debugPrint('$error');
      _message('حدث خطأ، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() => _run(() async {
        if (!await Gal.hasAccess() && !await Gal.requestAccess()) {
          _message('اسمح للتطبيق بالوصول إلى الصور من الإعدادات');
          return;
        }
        await Gal.putImageBytes(await _capture(), name: 'athar_${widget.duaa.id}');
        _message('تم حفظ الصورة');
      });

  /// تفتح قائمة المشاركة في النظام: واتساب، إنستغرام، فيسبوك وغيرها.
  Future<void> _share() => _run(() async {
        final bytes = await _capture();
        if (!mounted) return;
        // مطلوب لموضع نافذة المشاركة على iPad.
        final box = _shareButtonKey.currentContext!.findRenderObject()! as RenderBox;
        await SharePlus.instance.share(ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'image/png')],
          fileNameOverrides: ['athar_duaa.png'],
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ));
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بطاقة الدعاء')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _cardKey,
                      child: _DuaaCard(
                        duaa: widget.duaa,
                        ratio: _ratio,
                        style: _style,
                        showSource: _showSource,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SegmentedButton<CardRatio>(
              showSelectedIcon: false,
              segments: [
                for (final ratio in CardRatio.values)
                  ButtonSegment(value: ratio, label: Text(ratio.label)),
              ],
              selected: {_ratio},
              onSelectionChanged: (value) => setState(() => _ratio = value.first),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final style in _styles)
                  ChoiceChip(
                    avatar: CircleAvatar(backgroundColor: style.colors.first),
                    label: Text(style.name),
                    selected: style == _style,
                    onSelected: (_) => setState(() => _style = style),
                  ),
              ],
            ),
            SwitchListTile(
              title: const Text('إظهار المصدر'),
              value: _showSource,
              onChanged: (value) => setState(() => _showSource = value),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _save,
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('حفظ'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      key: _shareButtonKey,
                      onPressed: _busy ? null : _share,
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('مشاركة'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DuaaCard extends StatelessWidget {
  const _DuaaCard({
    required this.duaa,
    required this.ratio,
    required this.style,
    required this.showSource,
  });

  final DuaaModel duaa;
  final CardRatio ratio;
  final CardStyle style;
  final bool showSource;

  @override
  Widget build(BuildContext context) {
    // حجم خط ثابت مهما كان إعداد الجهاز، حتى تتطابق الصور المصدّرة.
    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: ratio.size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: style.colors,
            ),
          ),
          child: CustomPaint(
            painter: OrnamentPainter(style.accent),
            child: Container(
              margin: const EdgeInsets.all(14),
              padding: const EdgeInsets.all(20),
              decoration: ShapeDecoration(
                shape: IslamicBorder(
                    side: BorderSide(color: style.accent, width: 1.5), corner: 26),
              ),
              child: Column(
                children: [
                  Text(duaa.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: style.accent)),
                  Expanded(
                    child: LayoutBuilder(
                      // الأدعية الطويلة تُصغَّر تلقائياً لتبقى كاملة.
                      builder: (context, box) => Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: box.maxWidth,
                            child: Text(
                              duaa.text,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontFamily: duaa.fontFamily,
                                  fontSize: duaa.category == DuaaCategory.quran ? 28 : 23,
                                  height: 2,
                                  color: style.text),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (showSource)
                    Text(duaa.source,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: style.text.withValues(alpha: 0.75))),
                  const SizedBox(height: 8),
                  Text('أثر الدعاء',
                      style: TextStyle(fontSize: 13, color: style.accent)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
