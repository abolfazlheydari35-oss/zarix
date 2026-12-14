import { faDigits } from '../../core/format';
import { Segments, Source } from '../parts';
import { store, useStore } from '../store';

function Toggle({ title, note, on, set }: { title: string; note?: string; on: boolean; set: (v: boolean) => void }) {
  return (
    <button class="toggle" role="switch" aria-checked={on} onClick={() => set(!on)}>
      <span>{title}{note && <small>{note}</small>}</span>
      <i />
    </button>
  );
}

export function Settings() {
  const s = useStore();
  return (
    <>
      <div class="box">
        <Segments label="پوسته" options={[[1, 'تیره'], [0, 'روشن']]} value={s.dark ? 1 : 0} onChange={(v) => store.set({ dark: v === 1 })} />
        <Segments label="واحد قیمت" options={[[0, 'تومان'], [1, 'ریال']]} value={s.rial ? 1 : 0} onChange={(v) => store.set({ rial: v === 1 })} />
        <Toggle title="به‌روزرسانی خودکار" note="هر ۱۰ دقیقه، وقتی برنامه باز است" on={s.auto} set={(auto) => store.set({ auto })} />
        <button class="primary" disabled={s.loading} onClick={() => store.refresh(true)}>{s.loading ? 'در حال دریافت…' : 'به‌روزرسانی قیمت‌ها'}</button>
      </div>
      <h2>منابع داده</h2>
      <div class="box">
        {s.market.statuses.length === 0 && <p class="hint">هنوز بررسی نشده است.</p>}
        {s.market.statuses.map((x) => (
          <div class="line"><span>{x.name}</span><strong>{x.state === 'ok' ? `فعال، ${faDigits(x.count)} قیمت` : x.message}</strong></div>
        ))}
        <p class="hint">Iran Market داده‌ی TGJU را حدود هر ۳۰ دقیقه منتشر می‌کند. قیمت‌ها لحظه‌ای نیستند.</p>
        <Source />
      </div>
      <h2>حریم خصوصی</h2>
      <div class="box"><p>ZARIX حساب کاربری ندارد و اطلاعات شخصی جمع نمی‌کند. قیمت‌ها و تنظیمات فقط روی گوشی ذخیره می‌شوند.</p></div>
      <h2>درباره ZARIX</h2>
      <div class="box">
        <p>بازار طلا، سکه و ارز با ماشین‌حساب مالی. اطلاعات مرجع است و توصیه‌ی سرمایه‌گذاری نیست.</p>
        <p class="hint">نسخه ۱٫۰٫۰، قلم وزیرمتن (مجوز OFL)</p>
      </div>
    </>
  );
}
