import 'package:flutter/material.dart' hide Page;
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import '../widgets/widgets.dart';

const appVersion = '1.2.0';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    Widget toggle(
      String title,
      bool value,
      ValueChanged<bool> onChanged, [
      String? sub,
    ]) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: sub == null ? null : Muted(sub),
      value: value,
      onChanged: onChanged,
    );

    return Page(
      children: [
        Panel(
          child: Column(
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: Muted('رنگ‌بندی'),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in ZarixColors.all)
                    _Swatch(p, p.id == app.palette.id, () => app.setPalette(p)),
                ],
              ),
              toggle(
                'نمایش قیمت‌ها به ریال',
                app.showRial,
                app.setRial,
                'حسابگر زیورآلات و جزئیات محاسبه به تومان می‌مانند',
              ),
              toggle(
                'به‌روزرسانی خودکار',
                app.autoRefresh,
                app.setAuto,
                'هر ۱۰ دقیقه، فقط وقتی برنامه باز است',
              ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: app.loading
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final message = await app.refresh();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                message ?? 'درخواست به‌روزرسانی انجام شد',
                              ),
                            ),
                          );
                        },
                  icon: const Icon(Icons.refresh),
                  label: const Text('به‌روزرسانی دستی'),
                ),
              ),
            ],
          ),
        ),
        const Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('حریم خصوصی', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              Muted(
                'ZARIX حساب کاربری ندارد و اطلاعات شخصی جمع‌آوری نمی‌کند. فقط قیمت‌ها و '
                'تنظیمات روی گوشی ذخیره می‌شوند. برای دریافت قیمت به سرور منبع داده متصل می‌شود.',
              ),
            ],
          ),
        ),
        const Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'درباره ZARIX',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 6),
              Muted(
                'نمای بازار طلا، سکه و ارز و ماشین‌حساب مالی. اطلاعات صرفاً مرجع است و '
                'توصیه‌ی سرمایه‌گذاری نیست.',
              ),
              SizedBox(height: 6),
              Muted('نسخه ۱٫۲٫۰ · قلم Vazirmatn (مجوز OFL)'),
            ],
          ),
        ),
        // The only place that names the price sources.
        const SizedBox(height: 4),
        const _SourceNote(),
      ],
    );
  }
}

class _SourceNote extends StatelessWidget {
  const _SourceNote();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = ZarixColors.of(context);
    final small = TextStyle(color: c.muted, fontSize: 11, height: 1.7);
    return Column(
      children: [
        const Attribution(),
        for (final s in app.market.statuses)
          Text(
            '${s.name}: ${s.state == SourceState.ok ? 'فعال (${faDigits('${s.count}')} قیمت)' : s.messageFa}',
            textAlign: TextAlign.center,
            style: small,
          ),
        Text(
          'نرخ‌ها مرجع بازار آزاد هستند و لحظه‌ای نیستند؛ تاریخچه‌ی نمودار از Iran Market است.',
          textAlign: TextAlign.center,
          style: small,
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.palette, this.selected, this.onTap);
  final ZarixColors palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = ZarixColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 92,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? c.gold : c.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  gradient: LinearGradient(
                    colors: [palette.card, palette.glow, palette.gold],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(palette.nameFa, style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
