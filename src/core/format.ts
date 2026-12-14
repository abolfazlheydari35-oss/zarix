import { Dec } from './decimal';

const MONTHS = ['فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور', 'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'];

export const faDigits = (s: string | number) => String(s).replace(/\d/g, (d) => String.fromCharCode(0x06f0 + Number(d)));

/** Persian digits with thousands separators. `floor` truncates instead of rounding. */
export function faNumber(value: Dec, decimals = 0, floor = false): string {
  const v = floor ? value.truncate(decimals) : value.round(decimals);
  const [int, frac] = v.abs().toString().split('.');
  const grouped = int!.replace(/\B(?=(\d{3})+(?!\d))/g, '٬');
  // LRM keeps the minus sign on the left inside RTL text.
  return `${v.sign < 0 ? '‎−' : ''}${faDigits(grouped)}${frac ? '٫' + faDigits(frac) : ''}`;
}

export function faPercent(v: Dec): string {
  const r = v.round(2);
  return `‎${r.sign > 0 ? '+' : r.sign < 0 ? '−' : ''}${faNumber(r.abs(), 2)}٪`;
}

export function toJalali(gy: number, gm: number, gd: number) {
  const cumulative = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
  const gy2 = gm > 2 ? gy + 1 : gy;
  const div = (a: number, b: number) => Math.floor(a / b);
  let days = 355666 + 365 * gy + div(gy2 + 3, 4) - div(gy2 + 99, 100) + div(gy2 + 399, 400) + gd + cumulative[gm - 1]!;
  let year = -1595 + 33 * div(days, 12053);
  days %= 12053;
  year += 4 * div(days, 1461);
  days %= 1461;
  if (days > 365) {
    year += div(days - 1, 365);
    days = (days - 1) % 365;
  }
  const month = days < 186 ? 1 + div(days, 31) : 7 + div(days - 186, 30);
  const day = 1 + (days < 186 ? days % 31 : (days - 186) % 30);
  return { year, month, day };
}

const tehran = (t: number) => new Date(t + 3.5 * 3_600_000);

export function jalaliDate(t: number, withYear = true): string {
  const d = tehran(t);
  const j = toJalali(d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate());
  return faDigits(`${j.day} ${MONTHS[j.month - 1]}${withYear ? ' ' + j.year : ''}`);
}

export function jalaliDateTime(t: number): string {
  const d = tehran(t);
  const two = (n: number) => String(n).padStart(2, '0');
  return `${jalaliDate(t, false)}، ساعت ${faDigits(`${two(d.getUTCHours())}:${two(d.getUTCMinutes())}`)}`;
}
