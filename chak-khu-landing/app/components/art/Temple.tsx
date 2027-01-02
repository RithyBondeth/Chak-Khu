import { n, range } from "./geometry";

interface Tower {
  x: number;
  width: number;
  height: number;
}

const TOWERS: Tower[] = [
  { x: -66, width: 9, height: 42 },
  { x: 66, width: 9, height: 42 },
  { x: -35, width: 11, height: 58 },
  { x: 35, width: 11, height: 58 },
  { x: 0, width: 14, height: 84 },
];
const TIERS = 9;

function towerShapes({ x, width, height }: Tower) {
  const base = -18;
  let body = "";
  let ledges = "";
  let shade = "";
  for (const tier of range(TIERS)) {
    const at = (step: number) => width * Math.sqrt(Math.max(0.02, 1 - (step / TIERS) ** 2.1));
    const low = base - (height * 0.9 * tier) / TIERS;
    const high = base - (height * 0.9 * (tier + 1)) / TIERS;
    const wide = at(tier);
    const narrow = at(tier + 0.8);
    body += `M${n(x - wide)} ${n(low)}L${n(x - narrow)} ${n(high)}H${n(x + narrow)}L${n(x + wide)} ${n(low)}Z`;
    shade += `M${n(x + wide * 0.2)} ${n(low)}L${n(x + narrow * 0.2)} ${n(high)}H${n(x + narrow)}L${n(x + wide)} ${n(low)}Z`;
    ledges += `M${n(x - wide - 0.8)} ${n(low)}H${n(x + wide + 0.8)}`;
    for (const notch of [-0.6, -0.2, 0.2, 0.6]) {
      ledges += `M${n(x + wide * notch)} ${n(low)}V${n((low + high) / 2)}`;
    }
  }
  const top = base - height * 0.9;
  body += `M${n(x - width * 0.25)} ${n(top)}Q${x} ${n(top - height * 0.06)} ${x} ${n(top - height * 0.16)}Q${x} ${n(top - height * 0.06)} ${n(x + width * 0.25)} ${n(top)}Z`;
  return { body, ledges, shade };
}

const shapes = TOWERS.map(towerShapes);
const body = shapes.map((shape) => shape.body).join("");
const ledges = shapes.map((shape) => shape.ledges).join("");
const shade = shapes.map((shape) => shape.shade).join("");
const columns = range(49).map((index) => `M${-96 + index * 4} -14V-5`).join("");
const lowColumns = range(71).map((index) => `M${-140 + index * 4} -1V7`).join("");
const tiles = range(65).map((index) => `M${-96 + index * 3} -18l-1 4`).join("");
const steps = range(7).map((index) => `M${-9 - index * 1.6} ${-3 + index * 2.1}H${9 + index * 1.6}`).join("");

/** A Khmer temple, drawn around the middle of its base. */
export function Temple({ stone, line, dark }: { stone: string; line: string; dark: string }) {
  return (
    <g>
      <path d={body} fill={stone} />
      <path d={shade} fill={dark} opacity=".28" />
      <path d="M-102-14Q-98-20-92-20H92Q98-20 102-14V-4H-102zM-146-1Q-142-6-136-6H136Q142-6 146-1V9H-146z" fill={stone} />
      <path d="M-102-14H102M-146-1H146M-104-4H104M-148 9H148" stroke={line} strokeWidth=".8" />
      <g stroke={line} fill="none">
        <path d={ledges} strokeWidth=".6" />
        <path d={tiles} strokeWidth=".4" />
      </g>
      <path d={columns + lowColumns} stroke={dark} strokeWidth="1.5" opacity=".75" />
      {[-66, -35, 0, 35, 66].map((x) => (
        <path key={x} d={`M${x - 3.4}-4V-13Q${x}-20 ${x + 3.4}-13V-4z`} fill={dark} />
      ))}
      <path d="M-8-4H8L20 11H-20z" fill={stone} />
      <path d={steps} stroke={line} strokeWidth=".7" />
    </g>
  );
}
