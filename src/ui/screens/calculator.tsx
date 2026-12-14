import type { ComponentChildren } from 'preact';
import { useState } from 'preact/hooks';
import { engine, InvalidInput, MissingPrice, MONEY, MONIES, type Calc, type Money, type WeightUnit } from '../../core/calc';
import { Dec } from '../../core/decimal';
import { faDigits, faNumber } from '../../core/format';
import { freshness, INSTRUMENTS, type Id, type Quote } from '../../core/market';
import { Coin, Icon } from '../art';
import { Amount, Meta, Notice, Segments, Source } from '../parts';
import { store, useStore } from '../store';

const MODES = ['تبدیل ارز', 'خرید طلا', 'ارزش طلا', 'طلا به دلار', 'قدرت خرید', 'زیورآلات'];

const oldest = (used: Quote[]) => used.reduce((a, b) => (b.marketTime < a.marketTime ? b : a));

/** Runs a calculation; shows the result and the prices behind it, or why it cannot be done. */
function Result<T>({ run, children, quiet }:
  { run: (e: ReturnType<typeof engine>) => Calc<T>; children: (v: T) => ComponentChildren; quiet?: boolean | 'time' }) {
  const { market, now } = useStore();
  let calc: Calc<T>;
  try {
    calc = run(engine(market.quotes));
  } catch (e) {
    if (e instanceof MissingPrice || e instanceof InvalidInput) return <div class="result">{e.message}</div>;
    throw e;
  }
  const old = calc.used.some((q) => ['stale', 'cached'].includes(freshness(q, now)));
  return (
    <div class="result">
      {children(calc.value)}
      {old && <p class="warn">بخشی از قیمت‌ها قدیمی یا ذخیره‌شده است.</p>}
      {quiet === 'time' && calc.used.length > 0 && <Meta quote={oldest(calc.used)} />}
      {!quiet && calc.used.length > 0 && (
        <details>
          <summary>قیمت‌های استفاده‌شده</summary>
          {calc.used.map((q) => (
            <div class="used">
              <span>{INSTRUMENTS[q.id].fa}: {faNumber(q.price, q.id === 'xau' ? 2 : 0)} {q.id === 'xau' ? 'دلار' : 'تومان'}</span>
              <Meta quote={q} />
            </div>
          ))}
        </details>
      )}
    </div>
  );
}

function Line({ label, value }: { label: string; value: string }) {
  return <div class="line"><span>{label}</span><strong>{value}</strong></div>;
}

function Big({ value, unit }: { value: string; unit: string }) {
  const copy = () => navigator.clipboard?.writeText(`${value} ${unit}`).then(() => store.toast('کپی شد'), () => store.toast('کپی ممکن نشد'));
  return (
    <div class="big">
      <span><strong>{value}</strong> {unit}</span>
      <button onClick={copy} aria-label="کپی نتیجه"><Icon name="copy" size={18} /></button>
    </div>
  );
}

const Empty = () => <div class="result empty">عدد را وارد کنید تا نتیجه فوراً نمایش داده شود.</div>;
const moneyOptions: [Money, string][] = MONIES.map((m) => [m, MONEY[m].fa]);
const show = (v: Dec, m: Money) => faNumber(v, MONEY[m].decimals);

/** Shortcuts that add to the typed amount. */
function Quick({ currency, value, set }: { currency: Money; value: string; set: (v: string) => void }) {
  const steps: [number, string][] = currency === 'toman' || currency === 'rial'
    ? [[1_000_000, '۱ میلیون'], [10_000_000, '۱۰ میلیون'], [100_000_000, '۱۰۰ میلیون']]
    : [[100, '۱۰۰'], [500, '۵۰۰'], [1000, '۱٬۰۰۰']];
  return (
    <div class="quick">
      {steps.map(([n, text]) => <button onClick={() => set((Dec.tryParse(value) ?? Dec.zero).add(Dec.int(n)).toString())}>+ {text}</button>)}
      {value && <button onClick={() => set('')}>پاک کردن</button>}
    </div>
  );
}

function Converter() {
  const [amount, setAmount] = useState('');
  const [from, setFrom] = useState<Money>('usd');
  const [to, setTo] = useState<Money>('toman');
  const value = Dec.tryParse(amount);
  return (
    <>
      <div class="box">
        <Amount large label="مبلغ" value={amount} onChange={setAmount} suffix={MONEY[from].fa} />
        <Segments label="از" options={moneyOptions} value={from} onChange={setFrom} />
        <Quick currency={from} value={amount} set={setAmount} />
      </div>
      <button class="swap" onClick={() => { setFrom(to); setTo(from); }} aria-label="جابه‌جایی مبدأ و مقصد"><Icon name="swap" /></button>
      <div class="box">
        <span class="label">تبدیل به</span>
        <Segments label="به" options={moneyOptions} value={to} onChange={setTo} />
      </div>
      {value ? <Result run={(e) => e.convert(value, from, to)}>{(r) => <Big value={show(r, to)} unit={MONEY[to].fa} />}</Result> : <Empty />}
    </>
  );
}

const karats = (list: number[]): [number, string][] => list.map((k) => [k, `${faDigits(k)} عیار`]);

function BuyGold() {
  const [budget, setBudget] = useState('');
  const [currency, setCurrency] = useState<Money>('toman');
  const [karat, setKarat] = useState(18);
  const value = Dec.tryParse(budget);
  return (
    <>
      <div class="box">
        <Amount large label="بودجه شما" value={budget} onChange={setBudget} suffix={MONEY[currency].fa} />
        <Segments label="واحد بودجه" options={moneyOptions} value={currency} onChange={setCurrency} />
        <Quick currency={currency} value={budget} set={setBudget} />
        <Segments label="عیار" options={karats([18, 24])} value={karat} onChange={setKarat} />
      </div>
      {value ? (
        <Result run={(e) => e.gramsFor(value, currency, karat)}>
          {(r) => (
            <>
              <Big value={faNumber(r.grams, 3, true)} unit="گرم" />
              <Line label="بودجه به تومان" value={faNumber(r.toman)} />
              <Line label="قیمت هر گرم" value={faNumber(r.price)} />
              <p class="hint">{faNumber(r.toman)} تقسیم بر {faNumber(r.price)}. اجرت، سود و مالیات حساب نشده است.</p>
            </>
          )}
        </Result>
      ) : <Empty />}
    </>
  );
}

function Converted({ toman, to }: { toman: Dec; to: Money }) {
  const { market } = useStore();
  let text = 'نرخ در دسترس نیست';
  try { text = show(engine(market.quotes).convert(toman, 'toman', to).value, to); } catch { /* keep message */ }
  return <Line label={`به ${MONEY[to].fa}`} value={text} />;
}

function GoldValue() {
  const [weight, setWeight] = useState('');
  const [unit, setUnit] = useState<WeightUnit>('gram');
  const [karat, setKarat] = useState(18);
  const value = Dec.tryParse(weight);
  return (
    <>
      <div class="box">
        <Amount large label="وزن طلا" value={weight} onChange={setWeight} suffix={unit === 'gram' ? 'گرم' : 'مثقال'} />
        <Segments label="واحد وزن" options={[['gram', 'گرم'], ['mesghal', 'مثقال']]} value={unit} onChange={setUnit} />
        <Segments label="عیار" options={karats([18, 24])} value={karat} onChange={setKarat} />
        {unit === 'mesghal' && <p class="hint">هر مثقال ۴٫۶۰۸۳ گرم با عیار انتخابی حساب می‌شود و با «مثقال آبشده» بازار (حدود عیار ۱۷) فرق دارد.</p>}
      </div>
      {value ? (
        <Result run={(e) => e.goldValue(value, unit, karat)}>
          {(toman) => (
            <>
              <Big value={faNumber(toman)} unit="تومان" />
              {(['rial', 'usd', 'eur'] as const).map((m) => <Converted toman={toman} to={m} />)}
            </>
          )}
        </Result>
      ) : <Empty />}
    </>
  );
}

const PRICED: Id[] = ['gold18', 'gold24', 'mesghal', 'emami', 'bahar', 'half', 'quarter', 'grami', 'xau'];

function InDollars() {
  return (
    <>
      {PRICED.map((id) => (
        <Result quiet="time" run={(e) => e.unitPrice(id)}>
          {(v) => (
            <>
              <div class="line head"><span>{INSTRUMENTS[id].fa}، {INSTRUMENTS[id].unit}</span><strong>{faNumber(v.usd, 2)} دلار</strong></div>
              <Line label="تومان" value={faNumber(v.toman)} />
            </>
          )}
        </Result>
      ))}
    </>
  );
}

/** The oldest price behind the purchasing-power comparison. */
function PowerAsOf() {
  const { market } = useStore();
  const used = (['usd', 'eur', 'try', 'gold18', 'gold24', 'emami'] as const).flatMap((id) => market.quotes[id] ?? []);
  return used.length ? <div class="asof"><p class="hint">قدیمی‌ترین قیمت استفاده‌شده:</p><Meta quote={oldest(used)} /></div> : null;
}

function Power() {
  const [budget, setBudget] = useState('');
  const [currency, setCurrency] = useState<Money>('toman');
  const value = Dec.tryParse(budget);
  return (
    <>
      <div class="box">
        <Amount large label="با این پول" value={budget} onChange={setBudget} suffix={MONEY[currency].fa} />
        <Segments label="واحد بودجه" options={moneyOptions} value={currency} onChange={setCurrency} />
        <Quick currency={currency} value={budget} set={setBudget} />
      </div>
      {value ? (
        <>
        <div class="power">
          {([['usd', '$'], ['eur', '€'], ['try', '₺']] as const).map(([m, sign]) => (
            <Result quiet run={(e) => e.convert(value, currency, m)}>
              {(r) => <div class="tile"><b>{sign}</b><strong>{faNumber(r, 2, true)}</strong><span>{MONEY[m].fa}</span></div>}
            </Result>
          ))}
          {[18, 24].map((k) => (
            <Result quiet run={(e) => e.gramsFor(value, currency, k)}>
              {(r) => <div class="tile gold"><b>{faDigits(k)}</b><strong>{faNumber(r.grams, 3, true)}</strong><span>گرم طلای {faDigits(k)} عیار</span></div>}
            </Result>
          ))}
          <Result quiet run={(e) => {
            const toman = e.convert(value, currency, 'toman');
            const coin = e.unitPrice('emami');
            return { value: toman.value.div(coin.value.toman), used: [...toman.used, ...coin.used] };
          }}>
            {(n) => <div class="tile gold"><Coin size={28} /><strong>{faNumber(n, 2, true)}</strong><span>سکه امامی</span></div>}
          </Result>
        </div>
        <PowerAsOf />
        </>
      ) : <Empty />}
    </>
  );
}

const PARTS = [['raw', 'طلای خام'], ['making', 'اجرت ساخت'], ['profit', 'سود فروشنده'], ['tax', 'مالیات']] as const;

function Jewelry() {
  const [f, setF] = useState({ weight: '', making: '', profit: '', tax: '' });
  const [karat, setKarat] = useState(18);
  const [taxOnAll, setTaxOnAll] = useState(false);
  const field = (key: keyof typeof f) => (v: string) => setF((old) => ({ ...old, [key]: v }));
  const percent = (s: string) => (s === '' ? Dec.zero : Dec.tryParse(s));
  const grams = Dec.tryParse(f.weight), making = percent(f.making), profit = percent(f.profit), tax = percent(f.tax);
  return (
    <>
      <div class="box">
        <Amount large label="وزن" value={f.weight} onChange={field('weight')} suffix="گرم" />
        <Segments label="عیار" options={karats([18, 21, 24])} value={karat} onChange={setKarat} />
        {karat === 21 && <p class="hint">قیمت ۲۱ عیار از قیمت ۱۸ عیار به نسبت عیار محاسبه می‌شود.</p>}
        <div class="three">
          <Amount label="اجرت" value={f.making} onChange={field('making')} suffix="٪" />
          <Amount label="سود" value={f.profit} onChange={field('profit')} suffix="٪" />
          <Amount label="مالیات" value={f.tax} onChange={field('tax')} suffix="٪" />
        </div>
        <label class="check">
          <input type="checkbox" checked={taxOnAll} onChange={(e) => setTaxOnAll(e.currentTarget.checked)} />
          <span>مالیات روی طلای خام هم حساب شود<small>درصدها و شمول مالیات را طبق مقررات روز خودتان وارد کنید.</small></span>
        </label>
      </div>
      {grams && making && profit && tax ? (
        <Result run={(e) => e.jewelry({ grams, karat, makingPct: making, profitPct: profit, taxPct: tax, taxOnAll })}>
          {(r) => (
            <>
              <Big value={faNumber(r.total)} unit="تومان" />
              {r.total.sign > 0 && (
                <div class="bar" aria-hidden="true">
                  {PARTS.map(([k]) => <i class={k} style={{ flexGrow: r[k].div(r.total).toNumber() }} />)}
                </div>
              )}
              {PARTS.map(([k, label]) => <div class={`line legend ${k}`}><span>{label}</span><strong>{faNumber(r[k])}</strong></div>)}
              <p class="hint">این برآورد است و قیمت رسمی فروشگاه نیست.</p>
            </>
          )}
        </Result>
      ) : <Empty />}
    </>
  );
}

const PANELS = [Converter, BuyGold, GoldValue, InDollars, Power, Jewelry];

export function Calculator() {
  const { mode } = useStore();
  return (
    <>
      <Notice />
      <Segments wrap label="نوع محاسبه" options={MODES.map((m, i) => [i, m] as [number, string])} value={mode} onChange={(m) => store.set({ mode: m })} />
      {/* All panels stay mounted so switching modes keeps what was typed. */}
      {PANELS.map((Panel, i) => <div hidden={i !== mode}><Panel /></div>)}
      <Source />
    </>
  );
}
