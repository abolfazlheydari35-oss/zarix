/// Exact fixed-point number with 12 fractional digits, backed by [BigInt].
class Dec implements Comparable<Dec> {
  const Dec._(this._v);
  final BigInt _v;

  static const int scale = 12;
  static final BigInt _one = BigInt.from(10).pow(scale);
  static final Dec zero = Dec._(BigInt.zero);

  factory Dec.fromInt(int i) => Dec._(BigInt.from(i) * _one);

  /// Accepts Latin, Persian and Arabic digits, decimal separators, and
  /// correctly grouped thousands separators.
  ///
  /// A comma is treated as a thousands separator only when every group after
  /// it contains exactly three digits. Otherwise, a single comma is treated
  /// as a decimal separator. A single slash is also accepted as a decimal
  /// separator for common Persian numeric input (for example: ۳/۵).
  static Dec? tryParse(String? input) {
    if (input == null) return null;

    final b = StringBuffer();
    for (final r in input.trim().runes) {
      if (r >= 0x06F0 && r <= 0x06F9) {
        b.writeCharCode(r - 0x06F0 + 48);
      } else if (r >= 0x0660 && r <= 0x0669) {
        b.writeCharCode(r - 0x0660 + 48);
      } else if (r == 0x066B) {
        b.write('.');
      } else if (r == 0x066C) {
        b.write(',');
      } else {
        b.writeCharCode(r);
      }
    }

    var normalized = b.toString().replaceAll(RegExp(r'\s+'), '');
    if (normalized.isEmpty) return null;

    // Slash is supported only as an unambiguous, single decimal separator.
    if (normalized.contains('/')) {
      if (normalized.split('/').length != 2 ||
          normalized.contains('.') ||
          normalized.contains(',')) {
        return null;
      }
      normalized = normalized.replaceFirst('/', '.');
    }

    final hasComma = normalized.contains(',');
    if (hasComma) {
      final commaCount = ','.allMatches(normalized).length;
      final validGroupedInteger = RegExp(
        r'^[+-]?\d{1,3}(?:,\d{3})+(?:[eE][+-]?\d{1,2})?$',
      ).hasMatch(normalized);
      final validGroupedWithDotDecimal = RegExp(
        r'^[+-]?\d{1,3}(?:,\d{3})+\.\d*(?:[eE][+-]?\d{1,2})?$',
      ).hasMatch(normalized);

      if (validGroupedInteger || validGroupedWithDotDecimal) {
        normalized = normalized.replaceAll(',', '');
      } else if (commaCount == 1 && !normalized.contains('.')) {
        // A lone comma that is not valid thousands grouping means decimal.
        normalized = normalized.replaceFirst(',', '.');
      } else {
        return null;
      }
    }

    final m = RegExp(r'^([+-])?(\d*)(?:\.(\d*))?(?:[eE]([+-]?\d{1,2}))?$')
        .firstMatch(normalized);
    if (m == null) return null;
    final intPart = m[2] ?? '';
    final frac = m[3] ?? '';
    if (intPart.isEmpty && frac.isEmpty) return null;
    if (intPart.length + frac.length > 40) return null;
    var v = BigInt.parse('$intPart$frac');
    final shift = scale - frac.length + int.parse(m[4] ?? '0');
    v = shift >= 0
        ? v * BigInt.from(10).pow(shift)
        : _divRound(v, BigInt.from(10).pow(-shift));
    return Dec._(m[1] == '-' ? -v : v);
  }

  static Dec parse(String s) =>
      tryParse(s) ?? (throw FormatException('Bad number: $s'));

  /// Round half away from zero.
  static BigInt _divRound(BigInt a, BigInt b) {
    final q = a.abs() ~/ b.abs();
    final r = a.abs().remainder(b.abs());
    final res = r * BigInt.two >= b.abs() ? q + BigInt.one : q;
    return (a.isNegative != b.isNegative) ? -res : res;
  }

  Dec operator +(Dec o) => Dec._(_v + o._v);
  Dec operator -(Dec o) => Dec._(_v - o._v);
  Dec operator -() => Dec._(-_v);
  Dec operator *(Dec o) => Dec._(_divRound(_v * o._v, _one));
  Dec operator /(Dec o) {
    if (o._v == BigInt.zero) throw StateError('Division by zero');
    return Dec._(_divRound(_v * _one, o._v));
  }

  /// Multiply then divide with a single rounding step.
  Dec mulDiv(Dec mul, Dec div) {
    if (div._v == BigInt.zero) throw StateError('Division by zero');
    return Dec._(_divRound(_v * mul._v, div._v));
  }

  bool operator <(Dec o) => _v < o._v;
  bool operator >(Dec o) => _v > o._v;
  bool operator <=(Dec o) => _v <= o._v;
  bool operator >=(Dec o) => _v >= o._v;
  bool get isZero => _v == BigInt.zero;
  bool get isNegative => _v.isNegative;
  Dec abs() => Dec._(_v.abs());

  Dec round(int places) {
    final f = BigInt.from(10).pow(scale - places);
    return Dec._(_divRound(_v, f) * f);
  }

  /// Rounds toward zero. Used for "how much can I buy" results.
  Dec truncate(int places) {
    final f = BigInt.from(10).pow(scale - places);
    return Dec._((_v ~/ f) * f);
  }

  /// Only for drawing charts, never for money arithmetic.
  double toDouble() => double.parse(toString());

  @override
  String toString() {
    final s = _v.abs().toString().padLeft(scale + 1, '0');
    final i = s.substring(0, s.length - scale);
    final f = s.substring(s.length - scale).replaceFirst(RegExp(r'0+$'), '');
    return '${_v.isNegative ? '-' : ''}$i${f.isEmpty ? '' : '.$f'}';
  }

  @override
  int compareTo(Dec other) => _v.compareTo(other._v);
  @override
  bool operator ==(Object other) => other is Dec && other._v == _v;
  @override
  int get hashCode => _v.hashCode;
}
