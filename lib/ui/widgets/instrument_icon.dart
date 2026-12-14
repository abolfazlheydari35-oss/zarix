import 'dart:math';

import 'package:flutter/material.dart';
import 'package:zarix_core/zarix_core.dart';

import '../../app/theme.dart';

/// Flags for currencies and abstract badges for gold and coins. The badges are
/// symbols on purpose: they do not imitate the design of a real coin.
class InstrumentIcon extends StatelessWidget {
  const InstrumentIcon(this.instrument, {super.key, this.size = 40});
  final Instrument instrument;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(instrument, ZarixColors.of(context).gold),
    ),
  );
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.instrument, this.accent);
  final Instrument instrument;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s / 2);
    Paint fill(Color c) => Paint()..color = c;
    canvas.save();
    canvas.clipPath(Path()..addOval(Offset.zero & size));
    switch (instrument) {
      case Instrument.usd:
        canvas.drawRect(Offset.zero & size, fill(Colors.white));
        for (var i = 0; i < 7; i++) {
          canvas.drawRect(
            Rect.fromLTWH(0, s * i * 2 / 13, s, s / 13),
            fill(const Color(0xFFB22234)),
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(0, 0, s * 0.55, s * 7 / 13),
          fill(const Color(0xFF3C3B6E)),
        );
        for (var x = 1; x <= 3; x++) {
          for (var y = 1; y <= 3; y++) {
            canvas.drawPath(
              _star(Offset(s * 0.14 * x, s * 0.135 * y), s * 0.04),
              fill(Colors.white),
            );
          }
        }
      case Instrument.eur:
        canvas.drawRect(Offset.zero & size, fill(const Color(0xFF003399)));
        for (var i = 0; i < 12; i++) {
          final a = i * pi / 6;
          canvas.drawPath(
            _star(center + Offset(cos(a), sin(a)) * (s * 0.3), s * 0.06),
            fill(const Color(0xFFFFCC00)),
          );
        }
      case Instrument.tryLira:
        const red = Color(0xFFE30A17);
        canvas.drawRect(Offset.zero & size, fill(red));
        canvas.drawCircle(Offset(s * 0.40, s / 2), s * 0.24, fill(Colors.white));
        canvas.drawCircle(Offset(s * 0.47, s / 2), s * 0.19, fill(red));
        canvas.drawPath(
          _star(Offset(s * 0.68, s / 2), s * 0.12),
          fill(Colors.white),
        );
      default:
        canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF6E3B0), Color(0xFFC79A4B), Color(0xFF8C6728)],
            ).createShader(Offset.zero & size),
        );
        const ink = Color(0xFF3D2B0C);
        if (instrument.kind == InstrumentKind.gold) {
          // A gold bar.
          canvas.drawPath(
            Path()
              ..moveTo(s * 0.34, s * 0.36)
              ..lineTo(s * 0.66, s * 0.36)
              ..lineTo(s * 0.80, s * 0.66)
              ..lineTo(s * 0.20, s * 0.66)
              ..close(),
            fill(ink),
          );
        } else {
          final mark = switch (instrument) {
            Instrument.xau => 'oz',
            Instrument.coinEmami => 'ام',
            Instrument.coinBahar => 'بآ',
            Instrument.coinHalf => '½',
            Instrument.coinQuarter => '¼',
            _ => '۱گ',
          };
          canvas.drawCircle(
            center,
            s * 0.38,
            Paint()
              ..color = ink.withValues(alpha: 0.45)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2,
          );
          final text = TextPainter(
            text: TextSpan(
              text: mark,
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: s * 0.34,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            textDirection: TextDirection.rtl,
          )..layout();
          text.paint(canvas, center - Offset(text.width, text.height) / 2);
          text.dispose();
        }
    }
    canvas.restore();
    canvas.drawCircle(
      center,
      s / 2 - 0.5,
      Paint()
        ..color = accent.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  Path _star(Offset c, double r) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -pi / 2 + i * pi / 5;
      final p = c + Offset(cos(a), sin(a)) * (i.isEven ? r : r * 0.42);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.instrument != instrument || old.accent != accent;
}
