import type { Point } from '../core/history';

export function paths(values: number[], w: number, h: number, pad = 6) {
  const min = Math.min(...values), max = Math.max(...values), span = max - min;
  const xy = values.map((v, i) => [
    (w * i) / (values.length - 1),
    span === 0 ? h / 2 : pad + (h - pad * 2) * (1 - (v - min) / span),
  ] as const);
  const line = 'M' + xy.map(([x, y]) => `${x.toFixed(1)} ${y.toFixed(1)}`).join('L');
  return { xy, line, area: `${line}L${w} ${h}L0 ${h}Z` };
}

/** Time runs left to right. Touch or drag to read any point. */
export function Chart({ points, selected, onSelect, label }:
  { points: Point[]; selected: number; onSelect: (i: number) => void; label: string }) {
  const W = 340, H = 210;
  const { xy, line, area } = paths(points.map((p) => p.close), W, H, 14);
  const [sx, sy] = xy[selected]!;
  const pick = (e: PointerEvent) => {
    const box = (e.currentTarget as Element).getBoundingClientRect();
    const i = Math.round(((e.clientX - box.left) / box.width) * (points.length - 1));
    onSelect(Math.max(0, Math.min(points.length - 1, i)));
  };
  return (
    <svg class="chart" viewBox={`0 0 ${W} ${H}`} role="slider" tabIndex={0} aria-label={label}
      aria-valuemin={0} aria-valuemax={points.length - 1} aria-valuenow={selected}
      onPointerDown={pick} onPointerMove={(e) => (e.buttons || e.pointerType === 'mouse') && pick(e)}
      onKeyDown={(e) => {
        if (e.key === 'ArrowLeft') onSelect(Math.max(0, selected - 1));
        if (e.key === 'ArrowRight') onSelect(Math.min(points.length - 1, selected + 1));
      }}>
      <defs>
        <linearGradient id="fade" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stop-color="var(--gold)" stop-opacity=".28" />
          <stop offset="1" stop-color="var(--gold)" stop-opacity="0" />
        </linearGradient>
      </defs>
      {[0, 1, 2, 3].map((i) => <line class="grid" x1="0" x2={W} y1={14 + ((H - 28) * i) / 3} y2={14 + ((H - 28) * i) / 3} />)}
      <path d={area} fill="url(#fade)" />
      <path d={line} fill="none" stroke="var(--gold)" stroke-width="2" stroke-linejoin="round" />
      <line class="cursor" x1={sx} x2={sx} y1="0" y2={H} />
      <circle cx={sx} cy={sy} r="5" fill="var(--gold)" stroke="var(--surface)" stroke-width="2.5" />
    </svg>
  );
}

export function Spark({ values, className }: { values: number[]; className?: string }) {
  const { line } = paths(values, 300, 56, 4);
  return (
    <svg class={className} viewBox="0 0 300 56" preserveAspectRatio="none" aria-hidden="true">
      <path d={line} fill="none" stroke="currentColor" stroke-width="1.8" vector-effect="non-scaling-stroke" />
    </svg>
  );
}
