import { Banknote } from "./Banknote";
import { n, range, seeded } from "./geometry";

const random = seeded(61);
const DUST = range(190).map(() => {
  const drift = random() ** 1.5;
  return {
    x: n(214 + drift * 190),
    y: n(52 + random() * 130 - drift * 26 * random()),
    size: n((1 - drift) * 9 + 1.5),
    tone: ["#f3c9a0", "#c9683f", "#fff3e2", "#8a3f20"][Math.floor(random() * 4)],
    fade: n(1 - drift * 0.75),
  };
});

/** A photo breaking into dust once it has been checked. */
export function VanishingPhoto() {
  return (
    <svg viewBox="0 0 420 230" aria-hidden="true">
      <defs>
        <clipPath id="torn">
          <path d="M0 0H226l-9 12 12 10-16 14 14 11-10 16 15 9-19 14 11 15-13 12 17 13-15 15 10 16-16 11 12 15-9 12 4 35H0z" />
        </clipPath>
      </defs>
      <g clipPath="url(#torn)">
        <g transform="rotate(-4 160 120)">
          <rect x="37" y="33" width="260" height="176" rx="5" fill="#000" opacity=".25" />
          <rect x="30" y="26" width="260" height="176" rx="5" fill="#fff" />
          <rect x="42" y="38" width="236" height="128" fill="#4b3823" />
          <path d={range(9).map((index) => `M42 ${46 + index * 14}q60 ${index % 2 ? 8 : -7} 118 0t118 0`).join("")} fill="none" stroke="#7c5d3a" strokeWidth="1.5" />
          <svg x="52" y="50" width="226" height="101" viewBox="0 0 440 196">
            <Banknote id="riel50000" />
          </svg>
          <path d="M54 180h96M54 188h62" stroke="#a6acb4" strokeWidth="4" strokeLinecap="round" />
        </g>
      </g>
      {DUST.map(({ x, y, size, tone, fade }, index) => (
        <rect key={index} x={x} y={y} width={size} height={size} fill={tone} opacity={fade} transform={`rotate(${(index * 37) % 90} ${x} ${y})`} />
      ))}
    </svg>
  );
}

/** Five camera looks: four agree, one is blurred. */
export function FiveLooks() {
  return (
    <svg viewBox="0 0 420 230" aria-hidden="true">
      <defs>
        <filter id="soft"><feGaussianBlur stdDeviation="9" /></filter>
      </defs>
      {range(5).map((index) => {
        const unclear = index === 1;
        return (
          <g key={index} transform={`translate(${18 + index * 50} ${20 + index * 17})`}>
            <rect x="4" y="6" width="180" height="98" rx="10" fill="#000" opacity=".28" />
            <rect width="180" height="98" rx="10" fill="#2b2117" stroke={unclear ? "#9aa2ae" : "#ffd60a"} strokeWidth="2" />
            <svg x="9" y="13" width="162" height="72" viewBox="0 0 440 196">
              <g filter={unclear ? "url(#soft)" : undefined}>
                <Banknote id="riel20000" />
              </g>
            </svg>
            <g transform="translate(4 4)">
              <circle r="14" fill={unclear ? "#5b6470" : "#ffd60a"} stroke="var(--surface)" strokeWidth="3" />
              {unclear ? (
                <path d="M-5 0H5" stroke="#fff" strokeWidth="3" strokeLinecap="round" />
              ) : (
                <path d="M-6 0-1.5 5 6-5" fill="none" stroke="#000" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />
              )}
            </g>
          </g>
        );
      })}
    </svg>
  );
}

const CODE: [indent: number, parts: [text: string, color: string][]][] = [
  [0, [["// Never guess an amount.", "#8fa0b5"]]],
  [0, [["if", "#ff8fb1"], [" (confidence < ", "#e8edf4"], ["0.85", "#ffd60a"], [") {", "#e8edf4"]]],
  [1, [["return", "#ff8fb1"], [" null;", "#8fc7ff"]]],
  [0, [["}", "#e8edf4"]]],
  [0, [["", ""]]],
  [0, [["// Photos never leave the phone.", "#8fa0b5"]]],
  [0, [["announce", "#8fe3b0"], ["(note);", "#e8edf4"]]],
];

/** A simplified piece of code, open for anyone to read. */
export function OpenCode() {
  return (
    <svg viewBox="0 0 420 230" aria-hidden="true">
      <rect x="31" y="21" width="366" height="200" rx="14" fill="#000" opacity=".25" />
      <rect x="24" y="14" width="366" height="200" rx="14" fill="#10141b" stroke="#465062" />
      <path d="M24 46V28q0-14 14-14H376q14 0 14 14V46z" fill="#1c222c" />
      <circle cx="44" cy="30" r="5" fill="#ff6b5e" /><circle cx="61" cy="30" r="5" fill="#ffd60a" /><circle cx="78" cy="30" r="5" fill="#46d17f" />
      <path d="M102 21h112v25H102z" fill="#10141b" />
      <text x="114" y="37" fontSize="11" fill="#e8edf4" fontFamily="ui-monospace, monospace">recognise.dart</text>
      <rect x="24" y="74" width="366" height="22" fill="#ffd60a" opacity=".12" />
      <g fontFamily="ui-monospace, monospace" fontSize="13">
        {CODE.map(([indent, parts], row) => (
          <g key={row}>
            <text x="38" y={68 + row * 22} fill="#5c6879">{row + 1}</text>
            <text x={64 + indent * 18} y={68 + row * 22} xmlSpace="preserve">
              {parts.map(([text, color]) => (
                <tspan key={text} fill={color}>{text}</tspan>
              ))}
            </text>
          </g>
        ))}
      </g>
      <rect x="380" y="52" width="4" height="62" rx="2" fill="#465062" />
    </svg>
  );
}
