import { Dec } from '../../core/decimal';
import { faNumber } from '../../core/format';
import { resample } from '../../core/history';
import { type Id } from '../../core/market';
import { Coin, Icon, type IconName } from '../art';
import { Spark } from '../chart';
import { Change, Meta, Notice, priceText, Row, Source } from '../parts';
import { store, unitName, useHistory, useStore, type Tab } from '../store';

/** The 18K price as a struck gold bar, stamped with its fineness. */
function Ingot() {
  const q = useStore().market.quotes.gold18;
  const history = useHistory('gold18').data;
  const month = history ? resample(history.points, 'daily').map((p) => p.close) : [];
  const tilt = (e: PointerEvent) => {
    const el = e.currentTarget as HTMLElement;
    const box = el.getBoundingClientRect();
    el.style.setProperty('--shine', `${((e.clientX - box.left) / box.width) * 100}%`);
  };
  return (
    <section class="ingot-wrap">
      <button class="ingot" onPointerMove={tilt} onPointerDown={tilt} onClick={() => store.set({ tab: 'chart', chartId: 'gold18' })}>
        <span class="ingot-head">
          <span>هر گرم طلای ۱۸ عیار</span>
          <span class="stamp" aria-label="عیار ۷۵۰">۷۵۰</span>
        </span>
        <span class="ingot-price">{priceText(q)}</span>
        <span class="ingot-unit">{unitName()} <Change value={q?.changePct} /></span>
        {month.length > 1 && (
          <span class="ingot-spark">
            <Spark values={month} />
            <small>روند ۳۰ روز کاری اخیر</small>
          </span>
        )}
      </button>
      <Meta quote={q} />
    </section>
  );
}

const ACTIONS: [IconName, string, Tab, number?][] = [
  ['fx', 'تبدیل ارز', 'calc', 0],
  ['calc', 'ارزش طلا', 'calc', 2],
  ['gold', 'قیمت طلا', 'gold'],
  ['chart', 'نمودار', 'chart'],
];

export function Home() {
  return (
    <>
      <Notice />
      <Ingot />
      <nav class="actions">
        {ACTIONS.map(([icon, text, tab, mode]) => (
          <button onClick={() => store.set(mode === undefined ? { tab } : { tab, mode })}>
            <span><Icon name={icon} /></span>{text}
          </button>
        ))}
      </nav>
      <h2>ارز</h2>
      <div class="group">
        <Row id="usd" lead={<b class="sign">$</b>} />
        <Row id="eur" lead={<b class="sign">€</b>} />
        <Row id="try" lead={<b class="sign">₺</b>} />
      </div>
      <h2>سکه و طلا</h2>
      <div class="group">
        <Row id="emami" lead={<Coin size={38} />} />
        <Row id="gold24" lead={<b class="sign small">۲۴</b>} />
        <Row id="xau" lead={<b class="sign small">oz</b>} />
      </div>
      <Source />
    </>
  );
}

const COINS: [Id, number][] = [['emami', 66], ['bahar', 66], ['half', 54], ['quarter', 44], ['grami', 34]];

export function Gold() {
  const { market } = useStore();
  const usd = market.quotes.usd;
  return (
    <>
      <Notice />
      <p class="hint">قیمت‌ها نرخ مرجع بازارند، نه قیمت خرید یا فروش مغازه.</p>
      <h2>طلا</h2>
      <div class="group">
        <Row id="gold18" lead={<b class="sign small">۱۸</b>} />
        <Row id="gold24" lead={<b class="sign small">۲۴</b>} />
        <Row id="mesghal" lead={<b class="sign small">م</b>} />
        <Row id="xau" lead={<b class="sign small">oz</b>} />
      </div>
      <h2>سکه</h2>
      <div class="group">
        {COINS.map(([id, size]) => <Row id={id} lead={<Coin size={size * 0.62} />} />)}
      </div>
      {usd && market.quotes.emami && (
        <p class="hint">سکه امامی معادل {faNumber(market.quotes.emami.price.div(usd.price), 2)} دلار و هر گرم طلای ۱۸ عیار معادل {faNumber((market.quotes.gold18?.price ?? Dec.zero).div(usd.price), 2)} دلار است.</p>
      )}
      <Source />
    </>
  );
}

export function Currencies() {
  const { market, rial } = useStore();
  return (
    <>
      <Notice />
      <div class="group">
        <Row id="usd" lead={<b class="sign">$</b>} />
        <Row id="eur" lead={<b class="sign">€</b>} />
        <Row id="try" lead={<b class="sign">₺</b>} />
      </div>
      <h2>به {rial ? 'تومان' : 'ریال'}</h2>
      <dl class="table">
        {(['usd', 'eur', 'try'] as const).map((id) => {
          const q = market.quotes[id];
          return (
            <div>
              <dt>{id === 'usd' ? 'هر دلار' : id === 'eur' ? 'هر یورو' : 'هر لیر'}</dt>
              <dd>{q ? faNumber(rial ? q.price : q.price.mul(Dec.int(10))) : '—'}</dd>
            </div>
          );
        })}
      </dl>
      <button class="primary" onClick={() => store.set({ tab: 'calc', mode: 0 })}>تبدیل ارزها</button>
      <Source />
    </>
  );
}
