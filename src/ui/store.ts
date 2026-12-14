import { useEffect, useState } from 'preact/hooks';
import { Dec } from '../core/decimal';
import { faDigits, faNumber } from '../core/format';
import { fetchHistory, type Point } from '../core/history';
import { iranMarket, loadCache, nerkhAra, refreshMarket, type Id, type Snapshot } from '../core/market';

export type Tab = 'home' | 'gold' | 'calc' | 'fx' | 'chart' | 'settings';

interface State {
  market: Snapshot;
  loading: boolean;
  dark: boolean;
  rial: boolean;
  auto: boolean;
  tab: Tab;
  mode: number;
  chartId: Id;
  toast: string;
  now: number;
}

const memory = new Map<string, string>();
/** localStorage that degrades to memory when blocked or full. */
export const storage = {
  getItem(k: string) {
    try { return localStorage.getItem(k) ?? memory.get(k) ?? null; } catch { return memory.get(k) ?? null; }
  },
  setItem(k: string, v: string) {
    memory.set(k, v);
    try { localStorage.setItem(k, v); } catch { /* kept in memory */ }
  },
};

const MANUAL_GAP = 60_000;
const AUTO_GAP = 600_000;
const listeners = new Set<() => void>();
let last = 0;
let toastTimer: ReturnType<typeof setTimeout> | undefined;

export const store = {
  state: {
    market: { quotes: loadCache(storage), statuses: [] },
    loading: false,
    dark: storage.getItem('zarix.dark') !== 'false',
    rial: storage.getItem('zarix.rial') === 'true',
    auto: storage.getItem('zarix.auto') !== 'false',
    tab: 'home',
    mode: 0,
    chartId: 'gold18',
    toast: '',
    now: Date.now(),
  } as State,

  set(patch: Partial<State>) {
    this.state = { ...this.state, ...patch };
    for (const k of ['dark', 'rial', 'auto'] as const) {
      if (k in patch) storage.setItem(`zarix.${k}`, String(patch[k]));
    }
    listeners.forEach((f) => f());
  },

  toast(message: string) {
    clearTimeout(toastTimer);
    this.set({ toast: message });
    toastTimer = setTimeout(() => this.set({ toast: '' }), 2800);
  },

  async refresh(manual = false) {
    if (this.state.loading) return;
    const wait = MANUAL_GAP - (Date.now() - last);
    if (wait > 0) {
      if (manual) this.toast(`${faDigits(Math.ceil(wait / 1000))} ثانیه دیگر دوباره امتحان کنید`);
      return;
    }
    last = Date.now();
    this.set({ loading: true });
    try {
      const market = await refreshMarket(nerkhAra, iranMarket(), storage, Date.now());
      this.set({ market, now: Date.now() });
      if (manual) this.toast(offline(market) ? 'ارتباط با منبع قیمت برقرار نشد' : 'قیمت‌ها دریافت شد');
    } finally {
      this.set({ loading: false });
    }
  },

  start() {
    const tick = () => {
      if (document.hidden) return;
      this.set({ now: Date.now() });
      if (this.state.auto && Date.now() - last >= AUTO_GAP) void this.refresh();
    };
    setInterval(tick, 60_000);
    document.addEventListener('visibilitychange', tick);
    void this.refresh();
  },
};

export const offline = (m: Snapshot) => m.statuses.length > 0 && m.statuses.every((s) => s.state !== 'ok');

export function useStore() {
  const [, force] = useState(0);
  useEffect(() => {
    const f = () => force((n) => n + 1);
    listeners.add(f);
    f();
    return () => void listeners.delete(f);
  }, []);
  return store.state;
}

/** Toman amount in the preferred unit. */
export const money = (toman: Dec) => faNumber(store.state.rial ? toman.mul(Dec.int(10)) : toman);
export const unitName = () => (store.state.rial ? 'ریال' : 'تومان');

export type History = { points: Point[]; savedAt: number; fromCache: boolean };
const HISTORY_TTL = 6 * 3_600_000;

export async function loadHistory(id: Id): Promise<History> {
  const key = `zarix.history.${id}`;
  let cached: History | null = null;
  try {
    const j = JSON.parse(storage.getItem(key) ?? 'null');
    if (j?.points?.length) cached = { ...j, fromCache: false };
  } catch { /* ignore a corrupt cache */ }
  if (cached && Date.now() - cached.savedAt < HISTORY_TTL) return cached;
  try {
    const fresh = { points: (await fetchHistory(id)).slice(-800), savedAt: Date.now() };
    storage.setItem(key, JSON.stringify(fresh));
    return { ...fresh, fromCache: false };
  } catch (e) {
    if (cached) return { ...cached, fromCache: true };
    throw e;
  }
}

export function useHistory(id: Id, attempt = 0) {
  const [state, setState] = useState<{ id: Id; data?: History; error?: boolean }>({ id });
  useEffect(() => {
    let live = true;
    setState({ id });
    loadHistory(id).then(
      (data) => live && setState({ id, data }),
      () => live && setState({ id, error: true }),
    );
    return () => void (live = false);
  }, [id, attempt]);
  return state.id === id ? state : { id };
}
