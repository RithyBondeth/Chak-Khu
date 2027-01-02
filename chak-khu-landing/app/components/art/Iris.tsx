import { n, polar, range, seeded } from "./geometry";

const TURN = Math.PI * 2;

function fibres(seed: number, count: number, inner: number, outer: number, sway: number) {
  const random = seeded(seed);
  return range(count)
    .map((index) => {
      const angle = (index / count) * TURN + random() * 0.03;
      const from = inner + random() * 14;
      const to = outer - random() * random() * 70;
      const bend = (random() - 0.5) * sway;
      return `M${polar(angle, from)}Q${polar(angle + bend, (from + to) / 2)} ${polar(angle + bend * 0.5, to)}`;
    })
    .join("");
}

const DEEP = fibres(11, 210, 108, 272, 0.1);
const WARM = fibres(23, 230, 112, 266, 0.13);
const BRIGHT = fibres(37, 170, 118, 246, 0.1);
const PALE = fibres(53, 70, 122, 190, 0.08);
const COLLAR = `M${range(140)
  .map((index) => polar((index / 140) * TURN, 168 + Math.sin(index * 1.9) * 7 + Math.sin(index * 0.7) * 6))
  .join("L")}Z`;
const random = seeded(71);
const CRYPTS = range(26).map((index) => {
  const angle = (index / 26) * TURN + random() * 0.15;
  return {
    x: n(Math.cos(angle) * (196 + random() * 26)),
    y: n(Math.sin(angle) * (196 + random() * 26)),
    turn: n((angle * 180) / Math.PI),
    length: n(9 + random() * 11),
  };
});
const DIAL = range(180)
  .map((index) => {
    const angle = (index / 180) * TURN;
    return `M${polar(angle, 289)}L${polar(angle, index % 5 === 0 ? 299 : 294)}`;
  })
  .join("");

/** A close view of an eye, in the project's yellow. Drawn once and shown with Iris. */
export function IrisSymbol() {
  return (
    <symbol id="iris" viewBox="-300 -300 600 600">
      <defs>
        <radialGradient id="iris-base" gradientUnits="userSpaceOnUse" cx="0" cy="0" r="280">
          <stop offset=".36" stopColor="#5c2c00" />
          <stop offset=".46" stopColor="#e07a00" />
          <stop offset=".62" stopColor="#ffb300" />
          <stop offset=".82" stopColor="#ffd60a" />
          <stop offset=".94" stopColor="#c98600" />
          <stop offset="1" stopColor="#4a2600" />
        </radialGradient>
        <linearGradient id="iris-shine" x2="0" y2="1">
          <stop stopColor="#fff" stopOpacity=".75" />
          <stop offset="1" stopColor="#fff" stopOpacity="0" />
        </linearGradient>
      </defs>
      <path d={DIAL} className="iris-dial" />
      <circle r="280" fill="url(#iris-base)" />
      <g fill="none" strokeLinecap="round">
        <path d={DEEP} stroke="#7a3b00" strokeWidth="2.4" opacity=".6" />
        <path d={WARM} stroke="#ff9500" strokeWidth="1.8" opacity=".75" />
        <path d={BRIGHT} stroke="#ffe566" strokeWidth="1.6" opacity=".9" />
        <path d={PALE} stroke="#fffbe0" strokeWidth="1.3" opacity=".9" />
        <path d={COLLAR} stroke="#8a4300" strokeWidth="4" opacity=".5" />
        <path d={COLLAR} stroke="#fff0a0" strokeWidth="1.2" opacity=".8" />
      </g>
      {CRYPTS.map(({ x, y, turn, length }) => (
        <ellipse key={turn} rx={length} ry="3.6" fill="#6b3300" opacity=".45" transform={`translate(${x} ${y}) rotate(${turn})`} />
      ))}
      <circle r="276" fill="none" stroke="#2b1500" strokeWidth="9" opacity=".65" />
      <circle r="118" fill="#1d0d00" />
      <circle r="110" fill="#000" />
      <path d="M-190-150C-140-224-50-254 40-246 10-214-90-196-150-112-170-96-204-122-190-150z" fill="url(#iris-shine)" />
      <ellipse cx="150" cy="172" rx="34" ry="13" fill="#fff" opacity=".22" transform="rotate(-44 150 172)" />
    </symbol>
  );
}

export function Iris({ className }: { className?: string }) {
  return (
    <svg viewBox="0 0 600 600" className={className} aria-hidden="true">
      <use href="#iris" width="600" height="600" />
    </svg>
  );
}
