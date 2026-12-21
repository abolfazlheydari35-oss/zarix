import 'package:flutter/material.dart' hide Page;
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import '../widgets/instrument_icon.dart';
import '../widgets/widgets.dart';

/// Opens the page of one instrument: its price and its chart.
void openInstrument(BuildContext context, Instrument instrument) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => InstrumentScreen(instrument)),
  );
}

class InstrumentScreen extends StatefulWidget {
  const InstrumentScreen(this.instrument, {super.key});
  final Instrument instrument;
  @override
  State<InstrumentScreen> createState() => _InstrumentScreenState();
}

class _InstrumentScreenState extends State<InstrumentScreen> {
  ChartRange range = ChartRange.daily;
  Future<List<HistoryPoint>>? data;
  int? selected;

  Instrument get instrument => widget.instrument;

  void _load({bool force = false}) {
    selected = null;
    data = AppScope.of(context).history.load(instrument, force: force);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (data == null) _load();
    final inUsd = instrument.pricedInUsd;
    String price(Dec v) => inUsd ? faNumber(v, decimals: 2) : app.money(v);
    final unit = inUsd ? 'دلار' : app.moneyUnit;
    final q = app.market[instrument];

    return Backdrop(
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 64,
          leading: const BackButton(),
          title: Text(
            instrument.nameFa,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        ),
        body: Page(
          onRefresh: () => setState(() => _load(force: true)),
          children: [
            Panel(
              highlight: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      InstrumentIcon(instrument, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          instrument.nameFa,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ChangeBadge(q?.changePct),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      q == null ? '—' : price(q.price),
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        color: ZarixColors.of(context).surface.gold,
                      ),
                    ),
                  ),
                  Muted(
                    q == null
                        ? 'داده در دسترس نیست'
                        : '$unit · ${instrument.unitFa}',
                    size: 13,
                  ),
                  const SizedBox(height: 6),
                  QuoteMeta(q),
                ],
              ),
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
                final c = ZarixColors.of(context).surface;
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
              'داده‌ها پایانیِ روزانه هستند و قیمت لحظه‌ای نیستند. '
              'در نمای هفتگی و ماهانه آخرین قیمت هر دوره نمایش داده می‌شود.',
            ),
          ],
        ),
      ),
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
