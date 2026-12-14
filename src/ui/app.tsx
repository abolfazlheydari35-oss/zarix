import { useEffect, useRef } from 'preact/hooks';
import { Defs, Icon, Wordmark, type IconName } from './art';
import { Calculator } from './screens/calculator';
import { Charts } from './screens/charts';
import { Currencies, Gold, Home } from './screens/home';
import { Settings } from './screens/settings';
import { store, useStore, type Tab } from './store';

const TITLES: Record<Tab, string> = { home: '', gold: 'طلا و سکه', calc: 'ماشین‌حساب', fx: 'ارزها', chart: 'نمودار', settings: 'تنظیمات' };
const NAV: [Tab, IconName, string][] = [
  ['home', 'home', 'خانه'], ['gold', 'gold', 'طلا و سکه'], ['calc', 'calc', 'حسابگر'], ['fx', 'fx', 'ارزها'], ['chart', 'chart', 'نمودار'],
];

export function App() {
  const { tab, dark, loading, toast } = useStore();
  const main = useRef<HTMLElement>(null);
  useEffect(() => { document.documentElement.dataset.theme = dark ? 'dark' : 'light'; }, [dark]);
  useEffect(() => { main.current?.scrollTo(0, 0); }, [tab]);

  return (
    <div class="shell">
      <Defs />
      <header>
        {tab === 'home' ? <Wordmark /> : <h1>{TITLES[tab]}</h1>}
        <button class={loading ? 'spin' : ''} onClick={() => store.refresh(true)} aria-label="به‌روزرسانی"><Icon name="refresh" /></button>
        <button onClick={() => store.set({ tab: 'settings' })} aria-label="تنظیمات" aria-current={tab === 'settings'}><Icon name="settings" /></button>
      </header>
      <main ref={main}>
        {tab === 'home' && <Home />}
        {tab === 'gold' && <Gold />}
        {tab === 'fx' && <Currencies />}
        {tab === 'chart' && <Charts />}
        {tab === 'settings' && <Settings />}
        <div hidden={tab !== 'calc'}><Calculator /></div>
      </main>
      <nav class="tabs">
        {NAV.map(([id, icon, text]) => (
          <button class={id === 'calc' ? 'center-tab' : ''} aria-current={tab === id} onClick={() => store.set({ tab: id })}>
            <span><Icon name={icon} /></span>{text}
          </button>
        ))}
      </nav>
      <div class="toast" role="status" hidden={!toast}>{toast}</div>
    </div>
  );
}
