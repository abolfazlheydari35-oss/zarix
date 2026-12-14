import type { ComponentChildren } from 'preact';
import { useLayoutEffect, useRef } from 'preact/hooks';
import { Dec, normalizeDigits } from '../core/decimal';
import { faDigits, faNumber, faPercent, jalaliDateTime } from '../core/format';
import { freshness, FRESHNESS_FA, INSTRUMENTS, type Id, type Quote } from '../core/market';
import { money, offline, store, unitName, useStore } from './store';

export function Change({ value }: { value: Dec | null | undefined }) {
  if (!value) return null;
  const s = value.round(2).sign;
  return <span class={`change ${s > 0 ? 'up' : s < 0 ? 'down' : ''}`}>{faPercent(value)}</span>;
}

export const sourceName = (id: string) => (id === 'nerkhara' ? 'NerkhAra' : 'Iran Market');

/** Freshness, market time and source of a displayed value. */
export function Meta({ quote }: { quote: Quote | undefined }) {
  const { now } = useStore();
  const f = freshness(quote, now);
  return (
    <div class={`meta ${f}`}>
      <i />
      <span>
        {quote ? `${FRESHNESS_FA[f]}، ${jalaliDateTime(quote.marketTime)} از ${sourceName(quote.source)}` : FRESHNESS_FA[f]}
        {quote?.needsReview && <b>، نیازمند بررسی</b>}
      </span>
    </div>
  );
}

export function priceText(q: Quote | undefined) {
  if (!q) return '—';
  return INSTRUMENTS[q.id].kind === 'ounce' ? faNumber(q.price, 2) : money(q.price);
}
export const priceUnit = (id: Id) => (INSTRUMENTS[id].kind === 'ounce' ? 'دلار' : unitName());

/** One market line. Opens the chart of that instrument. */
export function Row({ id, lead }: { id: Id; lead: ComponentChildren }) {
  const { market, now } = useStore();
  const q = market.quotes[id];
  const f = freshness(q, now);
  return (
    <button class="row" onClick={() => store.set({ tab: 'chart', chartId: id })}>
      <span class="lead">{lead}</span>
      <span class="name">
        {INSTRUMENTS[id].fa}
        <small class={`meta ${f}`} title={FRESHNESS_FA[f]}>
          <i />
          {q ? `${f === 'cached' || f === 'stale' ? FRESHNESS_FA[f] + '، ' : ''}${jalaliDateTime(q.marketTime).replace('ساعت ', '')}، ${sourceName(q.source)}` : FRESHNESS_FA[f]}
          {q?.needsReview && <b>، بررسی شود</b>}
        </small>
      </span>
      <span class="value">
        <strong>{priceText(q)}</strong>
        <small><Change value={q?.changePct} /> {q ? priceUnit(id) : ''}</small>
      </span>
    </button>
  );
}

export function Notice() {
  const { market, loading } = useStore();
  const empty = Object.keys(market.quotes).length === 0;
  if (offline(market))
    return (
      <div class="notice" role="alert">
        {empty ? 'قیمتی دریافت نشد. اینترنت را بررسی کنید و دوباره تلاش کنید.' : 'ارتباط برقرار نیست. قیمت‌های ذخیره‌شده را می‌بینید که زنده نیستند.'}
        <button onClick={() => store.refresh(true)}>تلاش دوباره</button>
      </div>
    );
  return empty && loading ? <div class="notice">در حال دریافت قیمت‌ها…</div> : null;
}

export function Source() {
  const used = new Set(Object.values(useStore().market.quotes).map((q) => q.source));
  return (
    <p class="source">
      {used.has('nerkhara') && <a href="https://nerkhara.com" target="_blank" rel="noreferrer">منبع داده: NerkhAra</a>}
      {used.has('iranmarket') && (
        <a href="https://github.com/iran-market/iran-market.github.io" target="_blank" rel="noreferrer">منبع داده: Iran Market (TGJU)</a>
      )}
    </p>
  );
}

export function Segments<T extends string | number>({ options, value, onChange, label, wrap }:
  { options: [T, ComponentChildren][]; value: T; onChange: (v: T) => void; label: string; wrap?: boolean }) {
  return (
    <div class={wrap ? 'chips' : 'segments'} role="radiogroup" aria-label={label}>
      {options.map(([v, text]) => (
        <button role="radio" aria-checked={v === value} onClick={() => onChange(v)}>{text}</button>
      ))}
    </div>
  );
}

const display = (raw: string) => {
  const [int = '', frac] = raw.split('.');
  return faDigits(int.replace(/\B(?=(\d{3})+(?!\d))/g, '٬')) + (frac === undefined ? '' : '٫' + faDigits(frac));
};
const clean = (s: string) => {
  const t = normalizeDigits(s.replace(/\//g, '.')).replace(/[^\d.]/g, '');
  const dot = t.indexOf('.');
  return (dot < 0 ? t : t.slice(0, dot + 1) + t.slice(dot + 1).replace(/\./g, '')).slice(0, 18);
};

/** Numeric field that shows Persian digits with separators while typing. `value` is plain Latin. */
export function Amount({ label, value, onChange, suffix, large }:
  { label: string; value: string; onChange: (v: string) => void; suffix?: string; large?: boolean }) {
  const ref = useRef<HTMLInputElement>(null);
  const caret = useRef<number | null>(null);
  useLayoutEffect(() => {
    const el = ref.current;
    if (!el || caret.current === null) return;
    // Put the caret after the same number of typed characters as before formatting.
    let seen = 0, at = 0;
    while (at < el.value.length && seen < caret.current) if (el.value[at++] !== '٬') seen++;
    el.setSelectionRange(at, at);
    caret.current = null;
  });
  return (
    <label class={`amount ${large ? 'large' : ''}`}>
      <span>{label}</span>
      <div>
        <input ref={ref} inputMode="decimal" autocomplete="off" dir="ltr" placeholder="۰" value={display(value)}
          onInput={(e) => {
            const el = e.currentTarget;
            const next = clean(el.value);
            caret.current = clean(el.value.slice(0, el.selectionStart ?? el.value.length)).length;
            el.value = display(next);
            onChange(next);
          }} />
        {suffix && <em>{suffix}</em>}
      </div>
    </label>
  );
}
