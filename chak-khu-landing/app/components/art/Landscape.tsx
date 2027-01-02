import { n, range, seeded } from "./geometry";
import { Palm } from "./Palm";
import { Temple } from "./Temple";

const random = seeded(97);
const STARS = range(90).map(() => ({
  x: n(random() * 1440),
  y: n(random() * 190),
  r: n(0.6 + random() * 1.3),
}));
/** Rice in rows that meet at a far point, smaller towards the temple. */
const ROWS = range(13).map((row) => {
  const depth = (row / 12) ** 1.6;
  const y = 384 + depth * 132;
  const size = 3 + depth * 15;
  const gap = 9 + depth * 30;
  return {
    size,
    path: range(Math.ceil(1480 / gap))
      .map((column) => {
        const x = column * gap + (row % 2) * (gap / 2) + (random() - 0.5) * gap * 0.35;
        const tall = size * (0.85 + random() * 0.3);
        return `M${n(x)} ${n(y)}q${n(-tall * 0.25)} ${n(-tall * 0.8)} ${n(-tall * 0.7)} ${n(-tall)}M${n(x)} ${n(y)}v${n(-tall * 1.3)}M${n(x)} ${n(y)}q${n(tall * 0.25)} ${n(-tall * 0.8)} ${n(tall * 0.7)} ${n(-tall)}`;
      })
      .join(""),
  };
});
const PADS = range(34).map(() => {
  const y = 334 + random() * 32;
  const side = random() > 0.5 ? 1 : -1;
  return { x: n(720 + side * (150 + random() * 250)), y: n(y), size: n(5 + (y - 334) * 0.22), flower: random() > 0.62 };
});
const treeLine = (from: number, to: number) => {
  let path = `M${from} 380`;
  let x = from;
  while (x < to) {
    const width = 20 + random() * 26;
    const height = 20 + random() * 26;
    path += `L${n(x)} ${n(326 - height * 0.4)}c${n(width * 0.05)} ${n(-height * 0.8)} ${n(width * 0.95)} ${n(-height * 0.8)} ${n(width)} 0`;
    x += width * 0.72;
  }
  return `${path}V380Z`;
};
const TREES = treeLine(-20, 340) + treeLine(1090, 1460);
const LEAVES = range(160).map(() => {
  const x = random() > 0.5 ? random() * 320 : 1120 + random() * 320;
  return `M${n(x)} ${n(318 + random() * 40)}q3-5 6 0`;
}).join("");
const RIPPLES = range(46)
  .map(() => {
    const y = 300 + random() * 62;
    return `M${n(380 + random() * 640)} ${n(y)}h${n(14 + random() * 60)}`;
  })
  .join("");
const DYKES = range(15).map((index) => `M${720 + (index - 7) * 28} 374Q${720 + (index - 7) * 62} 404 ${720 + (index - 7) * 190} 524`).join("");
const PALMS = [
  [70, 372, 1.9], [150, 366, 1.45], [214, 362, 1.1], [300, 352, 0.8], [346, 350, 0.66],
  [1072, 350, 0.68], [1108, 354, 0.86], [1268, 364, 1.3], [1334, 370, 1.8], [1410, 368, 1.5],
];

function StiltHouse() {
  return (
    <g transform="translate(1188 366)">
      <path d="M-44-30v36M-22-30v38M2-30v38M26-30v36M44-30v34M-44-10l22 16M2-10l24 14" stroke="var(--land-dark)" strokeWidth="3" />
      <path d="M-50-62H50V-28H-50z" fill="var(--wood)" />
      <path d="M-50-54H50M-50-46H50M-50-38H50" stroke="var(--land-dark)" strokeWidth="1" opacity=".7" />
      <path d="M-62-60-38-96H38L62-60z" fill="var(--roof)" />
      <path d="M-56-68H56M-50-77H50M-44-87H44" stroke="var(--land-dark)" strokeWidth="1" opacity=".6" />
      <path d="M-34-54h16v14h-16zM18-54h16v14H18z" fill="var(--window)" />
      <path d="M-8-54H8v26H-8z" fill="var(--land-dark)" />
      <path d="M-8-28-20 8M4-28-8 8M-10-20H2M-13-10H-1M-16 0H-5" stroke="var(--wood)" strokeWidth="2.5" />
    </g>
  );
}

const CLOUDS = [[90, 120, 1], [1010, 92, 1.1], [860, 150, 0.55], [330, 74, 0.6]];

function Cloud() {
  return (
    <g>
      <path d="M0 0C-4-16 16-26 30-18 34-42 72-50 88-28 104-44 138-34 138-12 156-16 170-8 172 0z" fill="var(--cloud)" />
      <path d="M0 0C10-8 24-8 34-4 50-16 76-14 88-4 104-14 130-10 140-3 154-7 166-4 172 0z" fill="var(--cloud-shade)" />
      <path d="M42-28Q60-42 78-28M104-24Q118-32 128-20" fill="none" stroke="#fff" strokeWidth="2.5" opacity=".35" strokeLinecap="round" />
    </g>
  );
}

function Buffalo() {
  return (
    <g transform="translate(250 452) scale(1.15)" strokeLinejoin="round">
      <ellipse cx="6" cy="31" rx="66" ry="6" fill="var(--land-dark)" opacity=".35" />
      <g fill="var(--buffalo-far)">
        <path d="M-32 8L-28 30H-20L-19 12zM24 10L25 30H33L36 8z" />
      </g>
      <path d="M-50-14C-46-26-32-28-18-25-4-22 6-27 18-28 32-28 42-22 46-12 48 0 44 10 38 14L37 30H28L26 15C14 19-4 19-16 15-20 14-24 12-28 10L-34 18-32 30H-41L-45 12C-51 4-53-6-50-14z" fill="var(--buffalo)" />
      <path d="M-40-22C-24-26-10-20 4-22 16-26 30-26 40-19 28-20 18-18 6-15-10-12-28-18-40-22z" fill="#fff" opacity=".16" />
      <path d="M36-20C44-27 54-28 62-24 69-20 74-9 78-3 80 2 77 6 72 6 64 6 58 1 52-1 46 3 41 2 38-2z" fill="var(--buffalo)" />
      <path d="M69-1C74-5 79-4 79 0 79 4 76 6 72 6 69 6 67 2 69-1z" fill="var(--buffalo-far)" />
      <path d="M54-25C44-30 34-40 20-37 30-46 48-42 58-27zM60-25C58-36 48-46 36-47 50-54 66-44 66-23z" fill="var(--horn)" stroke="var(--land-dark)" strokeWidth=".8" />
      <path d="M30-38l2-4M37-37l2-5M44-34l3-5M49-44l3-4M56-39l4-3" stroke="var(--land-dark)" strokeWidth=".8" />
      <path d="M52-20C44-22 38-18 35-13 42-9 50-12 54-17z" fill="var(--buffalo)" stroke="var(--land-dark)" strokeWidth=".9" />
      <ellipse cx="63" cy="-14" rx="2.4" ry="2" fill="#fff" /><circle cx="63.5" cy="-14" r="1.5" />
      <circle cx="75" cy="0" r="1" /><path d="M68 4q5 1 8-1" fill="none" stroke="var(--land-dark)" />
      <path d="M-50-12C-58-6-57 8-55 18" fill="none" stroke="var(--buffalo)" strokeWidth="2.6" />
      <path d="M-57 17l-1 9 3-3 3 3-2-9z" fill="var(--land-dark)" />
      <path d="M-28-14C-24-4-26 4-30 9M28-18C22-8 24 4 29 12M-8-12q-3 12 0 24M2-13q-3 13 0 26M12-14q-3 13 0 27M42-14q4 8 0 14M46-15q4 7 1 12" fill="none" stroke="var(--land-dark)" strokeWidth="1" opacity=".45" />
      <path d="M-41 26h9v5h-10zM28 26h9l1 5H28zM-28 26h8v4h-8zM25 26h8v4h-8z" fill="var(--land-dark)" />
      <g stroke="var(--land-dark)" strokeWidth=".7">
        <path d="M-9-27C-12-38-9-49-2-51 6-50 8-38 7-27z" fill="var(--shirt)" />
        <path d="M0-46C6-42 12-38 19-37l-1 4C10-33 3-37-3-41z" fill="var(--shirt)" />
        <circle cx="20" cy="-35" r="2.6" fill="#b87849" />
        <path d="M-9-27C0-32 12-30 17-25L15-11 10-11 9-22C2-20-6-21-9-27z" fill="var(--trousers)" />
        <path d="M10-11h5l4 4h-9z" fill="#b87849" />
        <circle cx="0" cy="-57" r="6" fill="#b87849" />
        <path d="M-15-58Q0-76 15-58Q0-54-15-58z" fill="var(--hat)" />
        <path d="M0-67L-10-58M0-67L-4-56.5M0-67L4-56.5M0-67L10-58" fill="none" strokeWidth=".5" />
        <path d="M20-35L40-66" stroke="var(--wood)" strokeWidth="1.4" />
      </g>
    </g>
  );
}

/** Cambodia by day in light mode, and by night in dark mode. */
export function Landscape() {
  return (
    <svg viewBox="0 0 1440 520" preserveAspectRatio="xMidYMax slice" className="landscape" aria-hidden="true">
      <defs>
        <linearGradient id="sky" x2="0" y2="1">
          <stop stopColor="var(--sky-high)" />
          <stop offset=".7" stopColor="var(--sky-low)" />
        </linearGradient>
        <linearGradient id="water" x2="0" y2="1">
          <stop stopColor="var(--sky-low)" />
          <stop offset="1" stopColor="var(--water)" />
        </linearGradient>
        <radialGradient id="halo">
          <stop stopColor="var(--sun)" stopOpacity=".7" />
          <stop offset="1" stopColor="var(--sun)" stopOpacity="0" />
        </radialGradient>
      </defs>
      <rect width="1440" height="520" fill="url(#sky)" />
      <g className="stars" fill="#fff">
        {STARS.map((star) => (
          <circle key={`${star.x}-${star.y}`} cx={star.x} cy={star.y} r={star.r} />
        ))}
      </g>
      <circle cx="720" cy="178" r="190" fill="url(#halo)" />
      <circle cx="720" cy="178" r="72" fill="var(--sun)" />
      <g className="moon-marks" fill="#b9b08a">
        <circle cx="696" cy="160" r="13" /><circle cx="742" cy="196" r="17" /><circle cx="744" cy="148" r="7" />
        <circle cx="704" cy="210" r="9" /><circle cx="768" cy="170" r="6" />
      </g>
      {CLOUDS.map(([x, y, size]) => (
        <g key={x} transform={`translate(${x} ${y}) scale(${size})`}>
          <Cloud />
        </g>
      ))}
      <path d="M0 300C120 250 220 268 330 284S520 250 640 282s240-26 360-8 200-34 440 10V400H0z" fill="var(--hill)" />
      <path d="M0 318C160 296 300 306 440 308s560-8 1000 2V420H0z" fill="var(--tree)" />
      <path d={TREES} fill="var(--tree)" />
      <path d={LEAVES} fill="none" stroke="var(--rice)" strokeWidth="1.6" opacity=".6" />

      <path d="M360 296H1060L1140 372H300z" fill="url(#water)" />
      <g transform="translate(720 284) scale(1.7)">
        <Temple stone="var(--stone)" line="var(--stone-line)" dark="var(--land-dark)" />
      </g>
      <g transform="matrix(1.7 0 0 -.62 720 304)" opacity=".4">
        <Temple stone="var(--stone)" line="var(--stone-line)" dark="var(--land-dark)" />
      </g>
      <path d={RIPPLES} stroke="var(--sun)" strokeWidth="1.6" opacity=".55" strokeLinecap="round" />

      {PADS.map(({ x, y, size, flower }) => (
        <g key={`${x}-${y}`} transform={`translate(${x} ${y}) scale(${size / 10})`}>
          <path d="M0 0L9-2.4A10 3.4 0 1 0 9 2z" fill="var(--rice)" stroke="var(--land-dark)" strokeWidth=".5" />
          {flower && <path d="M0-1C-7-3-8-7-7-9-5-8-3-7-2-5-3-9-1-12 0-13 1-12 3-9 2-5 3-7 5-8 7-9 8-7 7-3 0-1z" fill="#ff8fb5" stroke="#b83c6b" strokeWidth=".6" />}
        </g>
      ))}

      <path d="M0 366C220 348 380 372 720 372S1260 350 1440 368V520H0z" fill="var(--field)" />
      <path d={DYKES} fill="none" stroke="var(--land-dark)" strokeWidth="3" opacity=".35" />
      {ROWS.map(({ size, path }) => (
        <path key={size} d={path} fill="none" stroke="var(--rice)" strokeWidth={n(0.8 + size * 0.09)} strokeLinecap="round" />
      ))}
      <Buffalo />
      <StiltHouse />
      {PALMS.map(([x, y, size]) => (
        <Palm key={x} x={x} y={y} size={size} leaf="var(--palm)" trunk="var(--land-dark)" />
      ))}
      <path d="M470 150q10-9 18 0 8-9 18 0M520 126q8-7 14 0 6-7 14 0M930 120q8-7 14 0 6-7 14 0M444 184q7-6 12 0 5-6 12 0" fill="none" stroke="var(--land-dark)" strokeWidth="2.2" strokeLinecap="round" />
    </svg>
  );
}
