/** Original vector artwork: wordmark, coins and icons. */
export function Wordmark() {
  return (
    <svg class="wordmark" viewBox="0 0 132 24" role="img" aria-label="ZARIX">
      <g fill="none" stroke="currentColor" stroke-width="2.6" stroke-linejoin="miter">
        <path d="M2 3H20L3 21H21" />
        <path d="M30 22L40 3L50 22M35 15H45" />
        <path d="M60 22V3H70C78 3 78 13 70 13H60M69 13L77 22" />
        <path d="M90 2V22" />
        <path d="M104 3L124 21M124 3L104 21" />
      </g>
    </svg>
  );
}

/** A minted coin with a reeded rim and an eight-point star. Size follows the denomination. */
export function Coin({ size }: { size: number }) {
  const star = Array.from({ length: 16 }, (_, i) => {
    const r = i % 2 ? 17 : 26;
    const a = (i * Math.PI) / 8;
    return `${50 + r * Math.cos(a)},${50 + r * Math.sin(a)}`;
  }).join(' ');
  return (
    <svg class="coin" width={size} height={size} viewBox="0 0 100 100" aria-hidden="true">
      <circle cx="50" cy="50" r="48" fill="url(#metal)" />
      <circle cx="50" cy="50" r="45" fill="none" stroke="#6b5229" stroke-width="5" stroke-dasharray="1.6 2.3" />
      <circle cx="50" cy="50" r="36" fill="none" stroke="#7d6232" stroke-width="1.5" />
      <polygon points={star} fill="none" stroke="#6b5229" stroke-width="2" />
      <circle cx="50" cy="50" r="7" fill="#8a6d39" />
    </svg>
  );
}

export function Defs() {
  return (
    <svg width="0" height="0" style="position:absolute" aria-hidden="true">
      <linearGradient id="metal" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0" stop-color="#f6e6bd" />
        <stop offset=".45" stop-color="#c9a464" />
        <stop offset=".62" stop-color="#ecd8a4" />
        <stop offset="1" stop-color="#9a7a42" />
      </linearGradient>
    </svg>
  );
}

const PATHS = {
  home: 'M3 11l9-8 9 8M5 10v10h5v-6h4v6h5V10',
  gold: 'M7 8h10l2 6H5zM3 16h7l1 4H2zM14 16h7l1 4h-9z',
  calc: 'M6 3h12a1 1 0 011 1v16a1 1 0 01-1 1H6a1 1 0 01-1-1V4a1 1 0 011-1zM8 7h8M8 12h.01M12 12h.01M16 12h.01M8 16h.01M12 16h.01M16 16h.01',
  fx: 'M4 8h14l-4-4M20 16H6l4 4',
  chart: 'M4 4v16h16M7 15l4-5 3 3 5-7',
  settings: 'M4 7h10M18 7h2M4 17h4M12 17h8M16 5v4M10 15v4',
  refresh: 'M20 11a8 8 0 10-2 6M20 5v6h-6',
  swap: 'M8 4v16l-4-4M16 20V4l4 4',
  copy: 'M9 9h10v11H9zM5 15V4h10',
};
export type IconName = keyof typeof PATHS;

export function Icon({ name, size = 22 }: { name: IconName; size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"
      stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
      <path d={PATHS[name]} />
    </svg>
  );
}
