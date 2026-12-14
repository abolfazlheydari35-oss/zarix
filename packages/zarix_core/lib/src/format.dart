import 'decimal.dart';
import 'history.dart';

const _months = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

String faDigits(String s) => s.replaceAllMapped(
  RegExp(r'\d'),
  (m) => String.fromCharCode(0x06F0 + int.parse(m[0]!)),
);

/// Persian digits with thousands separators. [floor] truncates instead of
/// rounding.
String faNumber(Dec value, {int decimals = 0, bool floor = false}) {
  final v = floor ? value.truncate(decimals) : value.round(decimals);
  final parts = v.abs().toString().split('.');
  final grouped = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '٬',
  );
  final frac = parts.length > 1 ? '٫${parts[1]}' : '';
  // LRM keeps the minus sign on the left inside RTL text.
  return '${v.isNegative ? '‎−' : ''}${faDigits(grouped)}${faDigits(frac)}';
}

String faPercent(Dec v) {
  final r = v.round(2);
  final sign = r.isZero ? '' : (r.isNegative ? '−' : '+');
  return '‎$sign${faNumber(r.abs(), decimals: 2)}٪';
}

const _tehran = Duration(hours: 3, minutes: 30);

String jalaliDate(DateTime utc, {bool year = true}) {
  final d = utc.toUtc().add(_tehran);
  final j = toJalali(d.year, d.month, d.day);
  return faDigits(
    '${j.day} ${_months[j.month - 1]}${year ? ' ${j.year}' : ''}',
  );
}

String jalaliDateTime(DateTime utc) {
  final d = utc.toUtc().add(_tehran);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${jalaliDate(utc, year: false)}، ${faDigits('${two(d.hour)}:${two(d.minute)}')}';
}
