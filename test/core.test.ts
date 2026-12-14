import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { engine, InvalidInput, MissingPrice } from '../src/core/calc';
import { Dec } from '../src/core/decimal';
import { faNumber, toJalali } from '../src/core/format';
import { parseHistory, resample } from '../src/core/history';
import { BadResponse, freshness, IDS, mapIranMarket, nerkhAra, refreshMarket, type Id, type Provider, type Quote, type Store } from '../src/core/market';

const d = (s: string) => Dec.parse(s);
const now = Date.UTC(2026, 11, 13, 17);
const q = (id: Id, price: string, extra: Partial<Quote> = {}): Quote => ({
  id, price: d(price), changePct: null, marketTime: now, fetchedAt: now,
  source: 'a', providerStale: false, fromCache: false, needsReview: false, ...extra,
});
// Round numbers for hand-checkable expectations (test data only).
const e = engine({
  usd: q('usd', '100000'), eur: q('eur', '110000'), try: q('try', '2000'),
  gold18: q('gold18', '9000000'), gold24: q('gold24', '12000000'), xau: q('xau', '4000'),
});
const provider = (id: string, quotes: () => Quote[]): Provider => ({ id, name: id, url: '', fetch: async () => quotes() });
const down = provider('down', () => { throw new Error('offline'); });
const memory = (): Store => {
  const m = new Map<string, string>();
  return { getItem: (k) => m.get(k) ?? null, setItem: (k, v) => void m.set(k, v) };
};

describe('decimal', () => {
  it('is exact', () => {
    expect(d('0.1').add(d('0.2')).toString()).toBe('0.3');
    expect(d('-2.5').round(0).toString()).toBe('-3');
    expect(d('1.9999').truncate(3).toString()).toBe('1.999');
  });
  it('parses Persian input and rejects junk', () => {
    expect(Dec.tryParse('۵۰٬۰۰۰٬۰۰۰')?.toString()).toBe('50000000');
    expect(Dec.tryParse('۳٫۵')?.toString()).toBe('3.5');
    for (const bad of ['', '.', 'abc', '1.2.3']) expect(Dec.tryParse(bad)).toBeNull();
  });
});

describe('calculator', () => {
  it('converts currencies through toman', () => {
    expect(e.convert(d('5000'), 'try', 'usd').value.toString()).toBe('100');
    expect(e.convert(d('1000'), 'eur', 'toman').value.toString()).toBe('110000000');
    expect(e.convert(d('100'), 'usd', 'rial').value.toString()).toBe('100000000');
    expect(e.convert(d('10'), 'usd', 'eur').value.round(2).toString()).toBe('9.09');
    expect(e.convert(d('25'), 'rial', 'toman').used).toHaveLength(0);
  });
  it('computes gold weight and value', () => {
    expect(e.gramsFor(d('90000000'), 'toman', 18).value.grams.toString()).toBe('10');
    expect(e.gramsFor(d('1000'), 'usd', 24).value.grams.truncate(3).toString()).toBe('8.333');
    expect(e.goldValue(d('1'), 'gram', 21).value.toString()).toBe('10500000');
    expect(e.goldValue(d('1'), 'mesghal', 18).value.toString()).toBe('41474700');
  });
  it('keeps ounce and gram apart', () => {
    expect(e.unitPrice('gold18').value.usd.toString()).toBe('90');
    expect(e.unitPrice('xau').value.toman.toString()).toBe('400000000');
  });
  it('breaks down a jewelry estimate', () => {
    const r = e.jewelry({ grams: d('10'), karat: 18, makingPct: d('10'), profitPct: d('7'), taxPct: d('10') }).value;
    expect([r.raw, r.making, r.profit, r.tax, r.total].map(String)).toEqual(['90000000', '9000000', '6930000', '1593000', '107523000']);
  });
  it('rejects missing prices and negative input', () => {
    expect(() => e.unitPrice('emami')).toThrow(MissingPrice);
    expect(() => e.convert(d('-1'), 'usd', 'toman')).toThrow(InvalidInput);
  });
});

describe('market data', () => {
  const fixture = readFileSync(new URL('./fixtures/iranmarket_latest.json', import.meta.url), 'utf8');
  it('parses the real Iran Market sample', () => {
    const list = mapIranMarket(fixture, Date.now() + 1e10);
    expect(list).toHaveLength(IDS.length);
  });
  it('respects the unit field', () => {
    const body = (currency: string) => JSON.stringify({ data: { categories: { c: [
      { symbol: 'USD_IRR_FREE', price: 1000, currency, unit: 'unit', timestamp: '2026-12-13T16:00:00Z' }] } } });
    expect(mapIranMarket(body('IRR'), now)[0]!.price.toString()).toBe('100');
    expect(mapIranMarket(body('IRT'), now)[0]!.price.toString()).toBe('1000');
    expect(mapIranMarket(body('GBP'), now)).toHaveLength(0);
    expect(() => mapIranMarket('<html>', now)).toThrow(BadResponse);
  });
  it('labels freshness', () => {
    expect(freshness(undefined, now)).toBe('unavailable');
    expect(freshness(q('usd', '1'), now)).toBe('current');
    expect(freshness(q('usd', '1', { marketTime: now - 5 * 3.6e6 }), now)).toBe('delayed');
    expect(freshness(q('usd', '1', { providerStale: true }), now)).toBe('stale');
  });
  it('prefers primary, fills gaps, flags large differences', async () => {
    const s = await refreshMarket(
      provider('a', () => [q('usd', '100000')]),
      provider('b', () => [q('usd', '110000', { source: 'b' }), q('eur', '1', { source: 'b' })]), memory(), now);
    expect(s.quotes.usd).toMatchObject({ source: 'a', needsReview: true });
    expect(s.quotes.eur?.source).toBe('b');
    expect(s.quotes.gold18).toBeUndefined();
  });
  it('falls back when primary is missing', async () => {
    const s = await refreshMarket(nerkhAra, provider('b', () => [q('usd', '5', { source: 'b' })]), memory(), now);
    expect(s.quotes.usd?.source).toBe('b');
    expect(s.statuses[0]!.state).toBe('notConfigured');
  });
  it('serves cache offline and marks it', async () => {
    const store = memory();
    await refreshMarket(provider('a', () => [q('usd', '7')]), down, store, now);
    const s = await refreshMarket(down, down, store, now);
    expect(s.quotes.usd?.price.toString()).toBe('7');
    expect(freshness(s.quotes.usd, now)).toBe('cached');
  });
});

describe('dates, format, history', () => {
  it('formats in Persian', () => {
    expect(faNumber(d('25572500'))).toBe('۲۵٬۵۷۲٬۵۰۰');
    expect(faNumber(d('1.2349'), 3, true)).toBe('۱٫۲۳۴');
  });
  it('converts to Jalali', () => {
    expect(toJalali(2026, 12, 14)).toEqual({ year: 1405, month: 9, day: 23 });
    expect(toJalali(2025, 3, 20)).toEqual({ year: 1403, month: 12, day: 30 });
  });
  it('resamples keeping only real closes', () => {
    const points = parseHistory(JSON.stringify({ data: Array.from({ length: 100 }, (_, i) =>
      ({ t: new Date(Date.UTC(2026, 0, 1, 12) + i * 864e5).toISOString(), close: i + 1 })) }));
    expect(resample(points, 'daily')).toHaveLength(30);
    expect(resample(points, 'weekly').at(-1)!.close).toBe(100);
    expect(resample(points, 'monthly')).toHaveLength(4);
  });
});
