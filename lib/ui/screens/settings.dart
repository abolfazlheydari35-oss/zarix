import 'package:flutter/material.dart' hide Page;
import 'package:zarix_core/zarix_core.dart';

import '../../app/state.dart';
import '../../app/theme.dart';
import '../widgets/widgets.dart';

const appVersion = '1.3.0';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    const divider = Divider(height: 1, indent: 70);

    Future<void> refresh() async {
      final messenger = ScaffoldMessenger.of(context);
      final message = await app.refresh();
      messenger.showSnackBar(
        SnackBar(content: Text(message ?? 'درخواست به‌روزرسانی انجام شد')),
      );
    }

    return Page(
      children: [
        const SectionTitle('ظاهر'),
        Panel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'رنگ‌بندی کارت‌ها',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Muted('فقط رنگ کارت‌ها عوض می‌شود', size: 12),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final p in ZarixColors.all)
                    _Swatch(p, p.id == app.palette.id, () => app.setPalette(p)),
                ],
              ),
            ],
          ),
        ),
        const SectionTitle('قیمت‌ها'),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SettingRow(
                icon: Icons.payments_outlined,
                title: 'نمایش قیمت‌ها به ریال',
                subtitle: 'حسابگر زیورآلات و جزئیات محاسبه به تومان می‌مانند',
                trailing: Switch(value: app.showRial, onChanged: app.setRial),
                onTap: () => app.setRial(!app.showRial),
              ),
              divider,
              SettingRow(
                icon: Icons.autorenew,
                title: 'به‌روزرسانی خودکار',
                subtitle: 'هر ۱۰ دقیقه، فقط وقتی برنامه باز است',
                trailing: Switch(value: app.autoRefresh, onChanged: app.setAuto),
                onTap: () => app.setAuto(!app.autoRefresh),
              ),
              divider,
              SettingRow(
                icon: Icons.refresh_rounded,
                title: 'به‌روزرسانی دستی',
                subtitle: 'دریافت دوباره‌ی قیمت‌ها',
                trailing: app.loading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_left),
                onTap: app.loading ? null : refresh,
              ),
            ],
          ),
        ),
        const SectionTitle('درباره'),
        const Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SettingRow(
                icon: Icons.lock_outline,
                title: 'حریم خصوصی',
                subtitle:
                    'حساب کاربری ندارد و اطلاعات شخصی جمع نمی‌کند. فقط قیمت‌ها و '
                    'تنظیمات روی گوشی ذخیره می‌شوند.',
              ),
              divider,
              SettingRow(
                icon: Icons.info_outline,
                title: 'ZARIX نسخه ۱٫۳٫۰',
                subtitle:
                    'نمای بازار طلا، سکه و ارز و ماشین‌حساب مالی؛ توصیه‌ی '
                    'سرمایه‌گذاری نیست. قلم Vazirmatn (مجوز OFL)',
              ),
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
      label: palette.nameFa,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 96,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? c.gold : c.text.withValues(alpha: 0.12),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                height: 36,
                alignment: AlignmentDirectional.topEnd,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    colors: [palette.card, palette.glow, palette.gold],
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check_circle, size: 16, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 5),
              Text(palette.nameFa, style: const TextStyle(fontSize: 11.5)),
            ],
          ),
        ),
      ),
    );
  }
}
