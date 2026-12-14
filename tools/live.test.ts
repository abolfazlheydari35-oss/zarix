// Real HTTP check of the data sources: `npm run live`.
import { expect, it } from 'vitest';
import { fetchHistory } from '../src/core/history';
import { IDS, iranMarket, nerkhAra, refreshMarket } from '../src/core/market';

it('fetches every instrument and its history source', async () => {
  const snap = await refreshMarket(nerkhAra, iranMarket(), { getItem: () => null, setItem: () => {} });
  console.table(Object.values(snap.quotes).map((q) => ({ id: q.id, price: q.price.toString(), time: new Date(q.marketTime).toISOString() })));
  expect(Object.keys(snap.quotes)).toHaveLength(IDS.length);
  expect((await fetchHistory('usd')).length).toBeGreaterThan(100);
}, 60_000);
