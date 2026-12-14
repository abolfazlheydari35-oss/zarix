import { useState } from 'preact/hooks';
import { Dec } from '../../core/decimal';
import { faNumber, faPercent, jalaliDate } from '../../core/format';
import { RANGES, resample, type Range } from '../../core/history';
import { IDS, INSTRUMENTS, type Id } from '../../core/market';
import { Chart } from '../chart';
import { priceUnit, Segments, Source } from '../parts';
import { money, store, useHistory, useStore } from '../store';

export function Charts() {
  const { chartId: id } = useStore();
  const [range, setRange] = useState<Range>('daily');
  const [picked, setPicked] = useState<number | null>(null);
  const [attempt, setAttempt] = useState(0);
  const { data, error } = useHistory(id, attempt);
  const points = data ? resample(data.points, range) : [];
  const price = (n: number) => {
    const d = Dec.parse(n.toFixed(2));
    return INSTRUMENTS[id].kind === 'ounce' ? faNumber(d, 2) : money(d);
  };

  let body;
  if (error) body = <div class="box center">تاریخچه دریافت نشد.<button class="primary" onClick={() => setAttempt(attempt + 1)}>تلاش دوباره</button></div>;
  else if (!data) body = <div class="box center skeleton">در حال دریافت تاریخچه…</div>;
  else if (points.length < 2) body = <div class="box center">داده‌ی تاریخی کافی وجود ندارد.</div>;
  else {
    const i = Math.min(picked ?? points.length - 1, points.length - 1);
    const p = points[i]!;
    const closes = points.map((x) => x.close);
    const change = ((closes.at(-1)! - closes[0]!) / closes[0]!) * 100;
    body = (
      <>
        <div class="box">
          <div class="readout">
            <strong>{price(p.close)}</strong> <span>{priceUnit(id)}</span>
            <small>قیمت پایانی {jalaliDate(p.time)}</small>
          </div>
          <Chart points={points} selected={i} onSelect={setPicked} label={`نمودار ${INSTRUMENTS[id].fa}`} />
          <div class="axis" dir="ltr"><span dir="rtl">{jalaliDate(points[0]!.time)}</span><span dir="rtl">{jalaliDate(points.at(-1)!.time)}</span></div>
        </div>
        <dl class="stats">
          <div><dt>بیشترین</dt><dd>{price(Math.max(...closes))}</dd></div>
          <div><dt>کمترین</dt><dd>{price(Math.min(...closes))}</dd></div>
          <div><dt>تغییر دوره</dt><dd class={change > 0 ? 'up' : change < 0 ? 'down' : ''}>{faPercent(Dec.parse(change.toFixed(2)))}</dd></div>
        </dl>
        {data.fromCache && <p class="warn">تاریخچه‌ی ذخیره‌شده را می‌بینید.</p>}
      </>
    );
  }

  return (
    <>
      <select class="picker" aria-label="انتخاب نماد" value={id}
        onChange={(e) => { setPicked(null); store.set({ chartId: e.currentTarget.value as Id }); }}>
        {IDS.map((x) => <option value={x}>{INSTRUMENTS[x].fa}</option>)}
      </select>
      <Segments label="بازه" options={Object.entries(RANGES).map(([k, v]) => [k as Range, v.fa])} value={range}
        onChange={(r) => { setRange(r); setPicked(null); }} />
      {body}
      <p class="hint">داده‌ها پایانیِ روزانه‌اند، نه لحظه‌ای. در نمای هفتگی و ماهانه آخرین قیمت هر دوره نمایش داده می‌شود.</p>
      <Source />
    </>
  );
}
