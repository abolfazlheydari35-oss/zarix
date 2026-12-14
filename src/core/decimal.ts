/** Exact fixed-point number with 12 fractional digits, backed by BigInt. */
const SCALE = 12;
const ONE = 10n ** BigInt(SCALE);

/** Round half away from zero. */
function divRound(a: bigint, b: bigint): bigint {
  const abs = (x: bigint) => (x < 0n ? -x : x);
  let q = abs(a) / abs(b);
  if ((abs(a) % abs(b)) * 2n >= abs(b)) q += 1n;
  return a < 0n !== b < 0n ? -q : q;
}

/** Converts Persian/Arabic digits and separators to a plain Latin number string. */
export function normalizeDigits(input: string): string {
  return input
    .replace(/[۰-۹]/g, (c) => String(c.charCodeAt(0) - 0x06f0))
    .replace(/[٠-٩]/g, (c) => String(c.charCodeAt(0) - 0x0660))
    .replace(/٫/g, '.')
    .replace(/[٬,\s]/g, '');
}

export class Dec {
  private constructor(private readonly v: bigint) {}
  static readonly zero = new Dec(0n);

  static int(i: number): Dec {
    return new Dec(BigInt(i) * ONE);
  }

  /** Returns null for anything that is not a plain number. */
  static tryParse(input: unknown): Dec | null {
    if (typeof input !== 'string' && typeof input !== 'number') return null;
    const m = /^([+-])?(\d*)(?:\.(\d*))?(?:[eE]([+-]?\d{1,2}))?$/.exec(normalizeDigits(String(input)));
    if (!m) return null;
    const int = m[2] ?? '';
    const frac = m[3] ?? '';
    if (int.length + frac.length === 0 || int.length + frac.length > 40) return null;
    let v = BigInt(int + frac);
    const shift = SCALE - frac.length + Number(m[4] ?? 0);
    v = shift >= 0 ? v * 10n ** BigInt(shift) : divRound(v, 10n ** BigInt(-shift));
    return new Dec(m[1] === '-' ? -v : v);
  }

  static parse(s: string | number): Dec {
    const d = Dec.tryParse(s);
    if (!d) throw new Error(`Bad number: ${s}`);
    return d;
  }

  add(o: Dec) { return new Dec(this.v + o.v); }
  sub(o: Dec) { return new Dec(this.v - o.v); }
  mul(o: Dec) { return new Dec(divRound(this.v * o.v, ONE)); }
  div(o: Dec) {
    if (o.v === 0n) throw new Error('Division by zero');
    return new Dec(divRound(this.v * ONE, o.v));
  }
  /** Multiply then divide with a single rounding step. */
  mulDiv(m: Dec, d: Dec) {
    if (d.v === 0n) throw new Error('Division by zero');
    return new Dec(divRound(this.v * m.v, d.v));
  }
  cmp(o: Dec): number { return this.v === o.v ? 0 : this.v > o.v ? 1 : -1; }
  get sign(): number { return this.v === 0n ? 0 : this.v > 0n ? 1 : -1; }
  abs() { return new Dec(this.v < 0n ? -this.v : this.v); }

  round(places: number) {
    const f = 10n ** BigInt(SCALE - places);
    return new Dec(divRound(this.v, f) * f);
  }
  /** Rounds toward zero; used for "how much can I buy". */
  truncate(places: number) {
    const f = 10n ** BigInt(SCALE - places);
    return new Dec((this.v / f) * f);
  }
  /** Only for drawing, never for money arithmetic. */
  toNumber(): number { return Number(this.toString()); }

  toString(): string {
    const s = (this.v < 0n ? -this.v : this.v).toString().padStart(SCALE + 1, '0');
    const i = s.slice(0, -SCALE);
    const f = s.slice(-SCALE).replace(/0+$/, '');
    return `${this.v < 0n ? '-' : ''}${i}${f ? '.' + f : ''}`;
  }
}
