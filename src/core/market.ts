import { Dec } from './decimal';

export type Kind = 'currency' | 'gold' | 'coin' | 'ounce';

/** Everything ZARIX tracks. Symbols were verified against the live Iran Market registry. */
export const INSTRUMENTS = {
  usd: { kind: 'currency', fa: 'دلار آمریکا', symbol: 'USD_IRR_FREE', unit: 'هر دلار' },
  eur: { kind: 'currency', fa: 'یورو', symbol: 'EUR_IRR_FREE', unit: 'هر یورو' },
  try: { kind: 'currency', fa: 'لیر ترکیه', symbol: 'TRY_IRR_FREE', unit: 'هر لیر' },
  gold18: { kind: 'gold', fa: 'طلای ۱۸ عیار', symbol: 'GOLD_18K_IRR', unit: 'هر گرم' },
  gold24: { kind: 'gold', fa: 'طلای ۲۴ عیار', symbol: 'GOLD_24K_IRR', unit: 'هر گرم' },
  mesghal: { kind: 'gold', fa: 'مثقال آبشده', symbol: 'GOLD_MESGHAL_IRR', unit: 'هر مثقال' },
  xau: { kind: 'ounce', fa: 'انس جهانی طلا', symbol: 'XAU_USD', unit: 'هر انس تروا' },
  emami: { kind: 'coin', fa: 'سکه امامی', symbol: 'COIN_EMAMI_IRR', unit: 'هر عدد' },
  bahar: { kind: 'coin', fa: 'سکه بهار آزادی', symbol: 'COIN_BAHAR_IRR', unit: 'هر عدد' },
  half: { kind: 'coin', fa: 'نیم سکه', symbol: 'COIN_HALF_IRR', unit: 'هر عدد' },
  quarter: { kind: 'coin', fa: 'ربع سکه', symbol: 'COIN_QUARTER_IRR', unit: 'هر عدد' },
  grami: { kind: 'coin', fa: 'سکه گرمی', symbol: 'COIN_GRAMI_IRR', unit: 'هر عدد' },
} as const satisfies Record<string, { kind: Kind; fa: string; symbol: string; unit: string }>;

export type Id = keyof typeof INSTRUMENTS;
export const IDS = Object.keys(INSTRUMENTS) as Id[];

export interface Quote {
  id: Id;
  /** Toman, except the ounce which is in US dollars. */
  price: Dec;
  changePct: Dec | null;
  marketTime: number;
  fetchedAt: number;
  source: string;
  providerStale: boolean;
  fromCache: boolean;
  needsReview: boolean;
}
export type Quotes = Partial<Record<Id, Quote>>;

export type Freshness = 'current' | 'delayed' | 'cached' | 'stale' | 'unavailable';
export const FRESHNESS_FA: Record<Freshness, string> = {
  current: 'به‌روز', delayed: 'آخرین نرخ بازار', cached: 'ذخیره‌شده', stale: 'قدیمی', unavailable: 'ناموجود',
};
const HOUR = 3_600_000;

export function freshness(q: Quote | undefined, now: number): Freshness {
  if (!q) return 'unavailable';
  const age = now - q.marketTime;
  if (q.providerStale || age > 72 * HOUR) return 'stale';
  if (q.fromCache) return 'cached';
  return age > HOUR ? 'delayed' : 'current';
}

export const isValidPrice = (p: Dec, t: number, now: number) => p.sign > 0 && t <= now + 600_000;
export const differsTooMuch = (a: Dec, b: Dec) => a.sub(b).abs().mul(Dec.int(100)).cmp(b.mul(Dec.int(3))) > 0;

export interface Provider {
  id: string;
  name: string;
  url: string;
  fetch(now: number): Promise<Quote[]>;
}
export class NotConfigured extends Error {}
export class BadResponse extends Error {}

export type Fetcher = (url: string) => Promise<string>;

export const httpsFetch: Fetcher = async (url) => {
  if (!url.startsWith('https://')) throw new Error('HTTPS only');
  const res = await fetch(url, { signal: AbortSignal.timeout(30_000) });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  const body = await res.text();
  if (body.length > 8_000_000) throw new BadResponse('Response too large');
  return body;
};

export const IRAN_MARKET_BASE = 'https://raw.githubusercontent.com/iran-market/iran-market.github.io/main/data';

export function mapIranMarket(body: string, now: number): Quote[] {
  let root: any;
  try { root = JSON.parse(body); } catch { throw new BadResponse('Not JSON'); }
  const categories = root?.data?.categories;
  if (!categories || typeof categories !== 'object') throw new BadResponse('Unexpected structure');

  const bySymbol = new Map<string, any>();
  for (const list of Object.values(categories)) {
    if (Array.isArray(list)) for (const item of list) bySymbol.set(item?.symbol, item);
  }

  const out: Quote[] = [];
  for (const id of IDS) {
    const { symbol, kind } = INSTRUMENTS[id];
    const m = bySymbol.get(symbol);
    if (!m || typeof m.price !== 'number') continue;
    let price = Dec.tryParse(m.price);
    const time = Date.parse(m.timestamp);
    const size = Dec.tryParse(m.unit_size ?? 1);
    if (!price || Number.isNaN(time) || !size || size.sign <= 0) continue;
    // Never assume the unit: convert rial to toman, reject anything unknown.
    if (kind === 'ounce') {
      if (m.currency !== 'USD' || m.unit !== 'troy_ounce') continue;
    } else if (m.currency === 'IRR') price = price.div(Dec.int(10));
    else if (m.currency !== 'IRT') continue;
    price = price.div(size);
    if (!isValidPrice(price, time, now)) continue;
    out.push({
      id, price,
      changePct: typeof m.change_pct === 'number' ? Dec.tryParse(m.change_pct) : null,
      marketTime: time, fetchedAt: now, source: 'iranmarket',
      providerStale: m.stale === true, fromCache: false,
      needsReview: Array.isArray(m.quality) && m.quality.includes('spike'),
    });
  }
  return out;
}

export const iranMarket = (fetcher: Fetcher = httpsFetch): Provider => ({
  id: 'iranmarket',
  name: 'Iran Market (TGJU)',
  url: 'https://github.com/iran-market/iran-market.github.io',
  fetch: async (now) => mapIranMarket(await fetcher(`${IRAN_MARKET_BASE}/latest-toman.json`), now),
});

/**
 * Primary source. Deliberately not implemented until a real response from
 * https://nerkhara.com/api/v1/latest.json has been inspected: field names are never guessed.
 */
export const nerkhAra: Provider = {
  id: 'nerkhara',
  name: 'NerkhAra',
  url: 'https://nerkhara.com',
  fetch: async () => { throw new NotConfigured(); },
};

export interface Store {
  getItem(k: string): string | null;
  setItem(k: string, v: string): void;
}
const CACHE_KEY = 'zarix.quotes.v1';

export function loadCache(store: Store): Quotes {
  const out: Quotes = {};
  try {
    for (const j of JSON.parse(store.getItem(CACHE_KEY) ?? '[]')) {
      const price = Dec.tryParse(j.price);
      if (!(j.id in INSTRUMENTS) || !price || price.sign <= 0 || !j.marketTime) continue;
      out[j.id as Id] = { ...j, price, changePct: Dec.tryParse(j.changePct), fromCache: true };
    }
  } catch { /* a corrupt cache is the same as no cache */ }
  return out;
}

export function saveCache(store: Store, quotes: Quotes) {
  try {
    store.setItem(CACHE_KEY, JSON.stringify(Object.values(quotes).map((q) => ({
      ...q, price: q.price.toString(), changePct: q.changePct?.toString() ?? null,
    }))));
  } catch { /* storage full or blocked: the app still works online */ }
}

export type SourceState = 'ok' | 'failed' | 'notConfigured';
export interface SourceStatus { id: string; name: string; state: SourceState; count: number; message?: string }
export interface Snapshot { quotes: Quotes; statuses: SourceStatus[] }

async function run(p: Provider, now: number): Promise<{ quotes: Quotes; status: SourceStatus }> {
  const fail = (state: SourceState, message: string) =>
    ({ quotes: {}, status: { id: p.id, name: p.name, state, count: 0, message } });
  try {
    const list = await p.fetch(now);
    if (!list.length) return fail('failed', 'داده‌ی قابل استفاده‌ای دریافت نشد');
    return {
      quotes: Object.fromEntries(list.map((q) => [q.id, q])),
      status: { id: p.id, name: p.name, state: 'ok', count: list.length },
    };
  } catch (e) {
    if (e instanceof NotConfigured) return fail('notConfigured', 'هنوز فعال نشده است');
    if (e instanceof BadResponse) return fail('failed', 'پاسخ سرویس نامعتبر بود');
    return fail('failed', 'ارتباط با سرویس برقرار نشد');
  }
}

/** Primary wins while usable. A quote comes whole from one source; values are never averaged. */
function select(a: Quote | undefined, b: Quote | undefined, now: number): Quote | undefined {
  if (!a || !b) return a ?? b;
  if (freshness(a, now) !== 'stale') return a;
  if (freshness(b, now) !== 'stale') return b;
  return b.marketTime > a.marketTime ? b : a;
}

export async function refreshMarket(primary: Provider, secondary: Provider, store: Store, now = Date.now()): Promise<Snapshot> {
  const [first, second] = await Promise.all([run(primary, now), run(secondary, now)]);
  const old = loadCache(store);
  const quotes: Quotes = {};
  for (const id of IDS) {
    const a = first.quotes[id], b = second.quotes[id];
    const chosen = select(a, b, now);
    if (chosen) quotes[id] = a && b && differsTooMuch(a.price, b.price) ? { ...chosen, needsReview: true } : chosen;
    else if (old[id]) quotes[id] = old[id];
  }
  if (first.status.count || second.status.count) saveCache(store, quotes);
  return { quotes, statuses: [first.status, second.status] };
}
