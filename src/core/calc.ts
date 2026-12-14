import { Dec } from './decimal';
import { INSTRUMENTS, type Id, type Quote, type Quotes } from './market';

export const MONEY = {
  toman: { fa: 'تومان', decimals: 0 },
  rial: { fa: 'ریال', decimals: 0 },
  usd: { fa: 'دلار', decimals: 2 },
  eur: { fa: 'یورو', decimals: 2 },
  try: { fa: 'لیر', decimals: 2 },
} as const;
export type Money = keyof typeof MONEY;
export const MONIES = Object.keys(MONEY) as Money[];
export type WeightUnit = 'gram' | 'mesghal';
export const GRAMS_PER_MESGHAL = Dec.parse('4.6083');

export class MissingPrice extends Error {
  constructor(public id: Id) {
    super(`قیمت «${INSTRUMENTS[id].fa}» در دسترس نیست؛ این محاسبه فعلاً ممکن نیست.`);
  }
}
export class InvalidInput extends Error {}

/** A result together with the prices it was computed from. */
export interface Calc<T> { value: T; used: Quote[] }

export interface Jewelry { raw: Dec; making: Dec; profit: Dec; tax: Dec; total: Dec }

const LIMIT = Dec.parse('1000000000000000000');
const HUNDRED = Dec.int(100);

/** All money maths in ZARIX. Full precision is kept; rounding happens only when formatting. */
export function engine(quotes: Quotes) {
  function need(id: Id, used: Set<Quote>): Quote {
    const q = quotes[id];
    if (!q) throw new MissingPrice(id);
    used.add(q);
    return q;
  }
  function check(...values: Dec[]) {
    for (const v of values) {
      if (v.sign < 0) throw new InvalidInput('عدد منفی پذیرفته نیست');
      if (v.cmp(LIMIT) > 0) throw new InvalidInput('عدد خیلی بزرگ است');
    }
  }
  const tomanPer = (m: Money, used: Set<Quote>) =>
    m === 'toman' ? Dec.int(1) : m === 'rial' ? Dec.parse('0.1') : need(m, used).price;
  const conv = (amount: Dec, from: Money, to: Money, used: Set<Quote>) =>
    from === to ? amount : amount.mulDiv(tomanPer(from, used), tomanPer(to, used));

  /** Source price per gram. Karats other than 18/24 are derived from 18K. */
  function gramPrice(karat: number, used: Set<Quote>): Dec {
    if (karat === 24) return need('gold24', used).price;
    if (!Number.isInteger(karat) || karat < 1 || karat > 24) throw new InvalidInput('عیار باید بین ۱ تا ۲۴ باشد');
    const g18 = need('gold18', used).price;
    return karat === 18 ? g18 : g18.mulDiv(Dec.int(karat), Dec.int(18));
  }
  const done = <T,>(value: T, used: Set<Quote>): Calc<T> => ({ value, used: [...used] });

  return {
    convert(amount: Dec, from: Money, to: Money) {
      check(amount);
      const u = new Set<Quote>();
      return done(conv(amount, from, to, u), u);
    },
    gramsFor(budget: Dec, currency: Money, karat: number) {
      check(budget);
      const u = new Set<Quote>();
      const toman = conv(budget, currency, 'toman', u);
      const price = gramPrice(karat, u);
      return done({ grams: toman.div(price), toman, price }, u);
    },
    goldValue(weight: Dec, unit: WeightUnit, karat: number) {
      check(weight);
      const u = new Set<Quote>();
      const grams = unit === 'gram' ? weight : weight.mul(GRAMS_PER_MESGHAL);
      return done(grams.mul(gramPrice(karat, u)), u);
    },
    unitPrice(id: Id) {
      const u = new Set<Quote>();
      const q = need(id, u);
      const usd = need('usd', u).price;
      return done(
        INSTRUMENTS[id].kind === 'ounce'
          ? { toman: q.price.mul(usd), usd: q.price }
          : { toman: q.price, usd: q.price.div(usd) },
        u,
      );
    },
    /** `taxOnAll` false applies tax to making fee plus profit only. */
    jewelry(i: { grams: Dec; karat: number; makingPct: Dec; profitPct: Dec; taxPct: Dec; taxOnAll?: boolean }) {
      check(i.grams, i.makingPct, i.profitPct, i.taxPct);
      if ([i.makingPct, i.profitPct, i.taxPct].some((p) => p.cmp(Dec.int(500)) > 0))
        throw new InvalidInput('درصد واردشده غیرمنطقی است');
      const u = new Set<Quote>();
      const raw = i.grams.mul(gramPrice(i.karat, u));
      const making = raw.mulDiv(i.makingPct, HUNDRED);
      const profit = raw.add(making).mulDiv(i.profitPct, HUNDRED);
      const base = i.taxOnAll ? raw.add(making).add(profit) : making.add(profit);
      const tax = base.mulDiv(i.taxPct, HUNDRED);
      return done<Jewelry>({ raw, making, profit, tax, total: raw.add(making).add(profit).add(tax) }, u);
    },
  };
}
