import { n, polar, range, seeded } from "./geometry";

const random = seeded(41);
const SPIKES = range(46).map((index) => {
  const angle = (index / 46) * Math.PI * 2 + random() * 0.08;
  const length = 15 + random() * 7;
  return `M0 0L${polar(angle - 0.06, length * 0.7)}L${polar(angle, length)}L${polar(angle + 0.06, length * 0.7)}Z`;
}).join("");
const RINGS = range(16).map((index) => `M${n(-1.7 - index * 0.04)} ${-4 - index * 5}h${n(3.6 + index * 0.02)}`).join("");

/** A sugar palm. The point 0,0 is the foot of the trunk. */
export function Palm({ x, y, size = 1, leaf, trunk }: { x: number; y: number; size?: number; leaf: string; trunk: string }) {
  return (
    <g transform={`translate(${x} ${y}) scale(${size})`}>
      <path d="M-2.6 0Q-1.2-45-1.4-88H1.6Q1.6-45 3 0z" fill={trunk} />
      <path d={RINGS} stroke={leaf} strokeWidth=".7" opacity=".7" />
      <g transform="translate(0 -92)" fill={leaf}>
        <path d={SPIKES} />
        <circle r="8" />
        <path d="M-3 7l-4 8M0 8v9M3 7l5 8" stroke={leaf} strokeWidth="1.4" />
      </g>
    </g>
  );
}
