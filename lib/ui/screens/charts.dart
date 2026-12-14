import 'package:flutter/material.dart' hide Page;
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import '../widgets/widgets.dart';

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({super.key});
  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  Instrument instrument = Instrument.gold18;
  ChartRange range = ChartRange.daily;
  Future<List<HistoryPoint>>? data;
  int? selected;

  void _load({bool force = false}) {
    selected = null;
    data = AppScope.of(context).history.load(instrument, force: force);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    // Download history only once the chart tab is actually opened.
    if (app.tab != 4 && data == null) return const SizedBox.shrink();
    if (data == null) _load();
    final inUsd = instrument.pricedInUsd;
    String price(Dec v) => inUsd ? faNumber(v, decimals: 2) : app.money(v);
    final unit = inUsd ? 'دلار' : app.moneyUnit;

    return Page(
      onRefresh: () => setState(() => _load(force: true)),
      children: [
        Choices(
          values: Instrument.values,
          selected: instrument,
          label: (i) => i.nameFa,
          onSelected: (i) => setState(() {
            instrument = i;
            _load();
          }),
        ),
        Choices(
          values: ChartRange.values,
          selected: range,
          label: (r) => r.fa,
          onSelected: (r) => setState(() {
            range = r;
            selected = null;
          }),
        ),
        FutureBuilder<List<HistoryPoint>>(
          future: data,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Panel(
                child: SizedBox(
                  height: 260,
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            final points = snap.hasData
                ? HistoryRepository.resample(snap.data!, range)
                : <HistoryPoint>[];
            if (points.length < 2) {
              return Panel(
                child: Column(
                  children: [
                    Text(
                      snap.hasError
                          ? 'دریافت تاریخچه ممکن نشد.'
                          : 'داده‌ی تاریخی کافی وجود ندارد.',
                    ),
                    TextButton(
                      onPressed: () => setState(() => _load(force: true)),
                      child: const Text('تلاش دوباره'),
                    ),
                  ],
                ),
              );
            }
            final index = (selected ?? points.length - 1).clamp(
              0,
              points.length - 1,
            );
            final point = points[index];
            final c = ZarixColors.of(context);
            final values = [for (final p in points) p.close]..sort();
            return Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${price(point.close)} $unit',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: c.gold,
                    ),
                  ),
                  Muted('قیمت پایانی · ${jalaliDate(point.time)}'),
                  if (app.history.isOutdated(instrument))
                    const Muted(
                      'به‌روزرسانی تاریخچه ممکن نشد؛ داده‌ی قبلی نمایش داده می‌شود.',
                    ),
                  const SizedBox(height: 14),
                  Muted('بیشترین: ${price(values.last)}'),
                  LayoutBuilder(
                    builder: (context, box) {
                      void pick(Offset o) => setState(
                        () => selected =
                            (o.dx / box.maxWidth * (points.length - 1))
                                .round()
                                .clamp(0, points.length - 1),
                      );
                      return GestureDetector(
                        onTapDown: (d) => pick(d.localPosition),
                        onHorizontalDragUpdate: (d) => pick(d.localPosition),
                        child: CustomPaint(
                          size: Size(box.maxWidth, 220),
                          painter: _LinePainter(
                            [for (final p in points) p.close.toDouble()],
                            index,
                            c.gold,
                            c.border,
                          ),
                        ),
                      );
                    },
                  ),
                  Muted('کمترین: ${price(values.first)}'),
                  const SizedBox(height: 6),
                  // Time runs left to right on the chart.
                  Row(
                    textDirection: TextDirection.ltr,
                    children: [
                      Muted(jalaliDate(points.first.time)),
                      const Spacer(),
                      Muted(jalaliDate(points.last.time)),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const Muted(
          'داده‌ها پایانیِ روزانه‌ی Iran Market هستند و قیمت لحظه‌ای نیستند. '
          'در نمای هفتگی و ماهانه آخرین قیمت هر دوره نمایش داده می‌شود.',
        ),
        const Attribution(history: true),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values, this.selected, this.color, this.grid);
  final List<double> values;
  final int selected;
  final Color color, grid;

  @override
  void paint(Canvas canvas, Size size) {
    var min = values.first, max = values.first;
    for (final v in values) {
      if (v < min) min = v;
      if (v > max) max = v;
    }
    final span = max - min;
    Offset at(int i) => Offset(
      size.width * i / (values.length - 1),
      span == 0
          ? size.height / 2
          : 8 + (size.height - 16) * (1 - (values[i] - min) / span),
    );
    final line = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = 8 + (size.height - 16) * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    final s = at(selected);
    canvas.drawLine(Offset(s.dx, 0), Offset(s.dx, size.height), line);
    canvas.drawCircle(s, 4.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.selected != selected || old.values != values || old.color != color;
}
