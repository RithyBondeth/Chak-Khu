import { n, polar, range, seeded } from "./geometry";

const random = seeded(29);
const TRACES = range(26)
  .map((index) => {
    const y = 62 + index * 6.6;
    const turn = 168 + random() * 60;
    return `M${n(142 + random() * 20)} ${n(y)}H${n(turn)}l${n(6 + random() * 6)} ${n(random() > 0.5 ? 6 : -6)}H${n(turn + 24 + random() * 30)}`;
  })
  .join("");
const PARTS = range(34).map(() => ({
  x: n(146 + random() * 92),
  y: n(60 + random() * 168),
  width: n(3 + random() * 6),
  height: n(2 + random() * 4),
}));
const COIL = range(22).map((index) => `M${436 + index * 3.2} 104v72`).join("");
const WAVES = range(4).map((index) => {
  const radius = 74 + index * 24;
  return `M${polar(-0.7, radius, 470, 140)}A${radius} ${radius} 0 0 1 ${polar(0.7, radius, 470, 140)}M${polar(Math.PI - 0.7, radius, 470, 140)}A${radius} ${radius} 0 0 0 ${polar(Math.PI + 0.7, radius, 470, 140)}`;
});

function Camera({ x, y, size }: { x: number; y: number; size: number }) {
  return (
    <g transform={`translate(${x} ${y}) scale(${size})`}>
      <circle r="25" fill="#20242b" stroke="#8b93a0" strokeWidth="2" />
      <circle r="19" fill="#0a0c10" stroke="#4b535f" strokeWidth="1.5" />
      <circle r="12" fill="#14264e" />
      <circle r="6.5" fill="#050a18" stroke="#3c62b8" />
      <path d="M-12-7Q-7-14 2-14" fill="none" stroke="#9fc0ff" strokeWidth="2.4" strokeLinecap="round" />
      <circle cx="5" cy="5" r="1.8" fill="#8f7bff" />
    </g>
  );
}

/** The inside of a phone. The yellow part is the small motor that makes it vibrate. */
export function PhoneCutaway({ playing }: { playing: boolean }) {
  return (
    <svg viewBox="0 0 640 290" className="cutaway" data-playing={playing} aria-hidden="true">
      <defs>
        <linearGradient id="metal" x2="0" y2="1">
          <stop stopColor="#eef1f5" />
          <stop offset=".12" stopColor="#8d95a1" />
          <stop offset=".5" stopColor="#c6ccd4" />
          <stop offset=".88" stopColor="#737b87" />
          <stop offset="1" stopColor="#e3e7ec" />
        </linearGradient>
        <linearGradient id="battery" x2="1" y2="1">
          <stop stopColor="#3b414b" />
          <stop offset=".5" stopColor="#22262d" />
          <stop offset="1" stopColor="#14171c" />
        </linearGradient>
        <linearGradient id="motor" x2="0" y2="1">
          <stop stopColor="#fff3a8" />
          <stop offset=".3" stopColor="#ffd60a" />
          <stop offset="1" stopColor="#c98a00" />
        </linearGradient>
      </defs>
      <g className="cutaway-body">
        <rect x="22" y="22" width="596" height="246" rx="44" fill="url(#metal)" />
        <rect x="31" y="31" width="578" height="228" rx="36" fill="#0e1116" stroke="#4c5460" />
        <path d="M110 22v9M530 22v9M110 259v9M530 259v9" stroke="#59616d" strokeWidth="4" />
        <rect x="210" y="17" width="62" height="6" rx="3" fill="#9aa2ae" />
        <rect x="288" y="17" width="44" height="6" rx="3" fill="#9aa2ae" />

        <rect x="42" y="42" width="88" height="172" rx="26" fill="#1a1e25" stroke="#3b434e" />
        <Camera x={86} y={86} size={1.15} />
        <Camera x={86} y={154} size={1.15} />
        <circle cx="86" cy="196" r="6" fill="#fff4cf" stroke="#8b93a0" />

        <rect x="138" y="44" width="112" height="202" rx="8" fill="#0d3b31" stroke="#1f6e5c" />
        <path d={TRACES} fill="none" stroke="#39a58a" strokeWidth=".9" opacity=".8" />
        {PARTS.map((part, index) => (
          <rect key={index} {...part} fill={index % 3 ? "#c8a25a" : "#1b2026"} stroke="#0a241e" strokeWidth=".4" />
        ))}
        {[[152, 70, 46], [200, 136, 38], [150, 176, 40]].map(([x, y, size]) => (
          <g key={y}>
            <rect x={x - 2} y={y - 2} width={size + 4} height={size + 4} fill="none" stroke="#c8a25a" strokeWidth="2.4" strokeDasharray="1.6 2" />
            <rect x={x} y={y} width={size} height={size} rx="2" fill="#14181e" stroke="#4a5360" />
            <path d={`M${x + 7} ${y + size / 2 - 4}h${size - 14}M${x + 7} ${y + size / 2 + 3}h${size - 22}`} stroke="#8a93a0" strokeWidth="1.6" />
            <circle cx={x + 5} cy={y + 5} r="1.4" fill="#8a93a0" />
          </g>
        ))}

        <rect x="260" y="44" width="126" height="202" rx="10" fill="url(#battery)" stroke="#59616d" />
        <path d="M268 56h110M268 234h110" stroke="#59616d" />
        <path d="M330 96l-22 44h16l-8 36 28-48h-17l9-32z" fill="#5b6470" />
        <path d="M276 206h60M276 214h84M276 222h48" stroke="#7b8490" strokeWidth="2" />
        <path d="M250 110h12M250 120h12M250 130h12" stroke="#c8a25a" strokeWidth="3" />

        <rect x="396" y="196" width="150" height="50" rx="8" fill="#1a1e25" stroke="#3b434e" />
        <path d={range(18).map((index) => `M${410 + index * 7} 210v22`).join("")} stroke="#4c5460" strokeWidth="2.6" strokeLinecap="round" />
        <rect x="556" y="98" width="42" height="84" rx="8" fill="#252a32" stroke="#59616d" />
        <rect x="570" y="120" width="36" height="40" rx="6" fill="#0a0c10" stroke="#9aa2ae" />
        <path d="M386 140h16M540 140h16" stroke="#c8a25a" strokeWidth="5" />

        <rect x="400" y="88" width="142" height="104" rx="14" fill="#1d2129" stroke="#8b93a0" strokeWidth="2" />
        {[[410, 98], [532, 98], [410, 182], [532, 182]].map(([x, y]) => (
          <g key={`${x}-${y}`}>
            <circle cx={x} cy={y} r="4.5" fill="#aab2bd" />
            <path d={`M${x - 2.5} ${y}h5M${x} ${y - 2.5}v5`} stroke="#3b434e" />
          </g>
        ))}
        <path d="M404 140l4-9 5 18 5-18 5 18 5-18 4 9M506 140l4-9 5 18 5-18 5 18 5-18 4 9" fill="none" stroke="#dce1e7" strokeWidth="2.2" />
      </g>
      <g className="motor">
        <rect x="430" y="100" width="80" height="80" rx="9" fill="url(#motor)" stroke="#7a5200" strokeWidth="1.5" />
        <path d={COIL} stroke="#8a5c00" strokeWidth="1" opacity=".65" />
        <rect x="446" y="118" width="48" height="44" rx="6" fill="#2a1d00" opacity=".85" />
        <path d="M452 140h6l4-12 6 24 6-24 6 20 3-8h5" fill="none" stroke="#ffd60a" strokeWidth="2.6" strokeLinejoin="round" strokeLinecap="round" />
      </g>
      <g className="motor-waves" fill="none" stroke="#ffd60a" strokeWidth="4" strokeLinecap="round">
        {WAVES.map((path, index) => (
          <path key={path} d={path} opacity={0.95 - index * 0.22} />
        ))}
      </g>
    </svg>
  );
}
