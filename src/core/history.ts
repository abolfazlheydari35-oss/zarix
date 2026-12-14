import { Dec } from './decimal';
import { BadResponse, httpsFetch, INSTRUMENTS, IRAN_MARKET_BASE, type Fetcher, type Id } from './market';
import { toJalali } from './format';

export interface Point { time: number; close: number }
export type Range = 'daily' | 'weekly' | 'monthly';
export const RANGES: Record<Range, { fa: string; max: number }> = {
  daily: { fa: 'روزانه', max: 30 },
  weekly: { fa: 'هفتگی', max: 26 },
  monthly: { fa: 'ماهانه', max: 24 },
};

export function parseHistory(body: string): Point[] {
  let data: unknown;
  try { data = JSON.parse(body)?.data; } catch { throw new BadResponse('Not JSON'); }
  if (!Array.isArray(data)) throw new BadResponse('Unexpected history structure');
  const out: Point[] = [];
  for (const e of data) {
    const time = Date.parse(e?.t);
    const close = typeof e?.close === 'number' ? Dec.tryParse(e.close) : null;
    if (!Number.isNaN(time) && close && close.sign > 0) out.push({ time, close: close.toNumber() });
  }
  return out.sort((a, b) => a.time - b.time);
}

export async function fetchHistory(id: Id, fetcher: Fetcher = httpsFetch) {
  return parseHistory(await fetcher(`${IRAN_MARKET_BASE}/history/${INSTRUMENTS[id].symbol}.json`));
}

/** Keeps the last real close of each period. Nothing is interpolated. */
export function resample(points: Point[], range: Range): Point[] {
  const buckets = new Map<string, Point>();
  for (const p of points) {
    const local = p.time + 3.5 * 3_600_000;
    const day = Math.floor(local / 86_400_000);
    let key: string;
    if (range === 'daily') key = String(day);
    // Iranian weeks start on Saturday; 1970-01-03 (day 2) was a Saturday.
    else if (range === 'weekly') key = String(Math.floor((day - 2) / 7));
    else {
      const d = new Date(local);
      const j = toJalali(d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate());
      key = `${j.year}-${j.month}`;
    }
    buckets.set(key, p);
  }
  return [...buckets.values()].slice(-RANGES[range].max);
}
