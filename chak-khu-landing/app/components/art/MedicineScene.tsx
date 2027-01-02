import { useId } from "react";
import { n, range, seeded } from "./geometry";

const MARKS = [
  { x: 84, y: 146, width: 252, height: 50 },
  { x: 82, y: 219, width: 118, height: 42 },
  { x: 258, y: 302, width: 132, height: 40 },
  { x: 84, y: 264, width: 248, height: 34 },
];
const random = seeded(19);
const BARCODE = (() => {
  let x = 0;
  let path = "";
  while (x < 66) {
    const width = 1 + Math.floor(random() * 3);
    path += `M${x} 0h${width}v46h-${width}z`;
    x += width + 1 + Math.floor(random() * 3);
  }
  return path;
})();
const HEXAGONS = range(5)
  .flatMap((row) => range(5).map((column) => [238 + column * 32 + (row % 2) * 16, 118 + row * 27.6]))
  .map(([x, y]) => `M${x} ${n(y - 16)}l14 8v16l-14 8-14-8v-16z`)
  .join("");

function Tablet({ x, y }: { x: number; y: number }) {
  return (
    <g transform={`translate(${x} ${y})`}>
      <ellipse cx="1.5" cy="4" rx="19" ry="17" fill="#5f6c7a" opacity=".55" />
      <ellipse rx="19" ry="17" fill="#dfe7ee" stroke="#8d9aa8" strokeWidth=".8" />
      <ellipse cy="-1" rx="14.5" ry="12.5" fill="#fff" />
      <path d="M-10-1H10" stroke="#aab6c2" strokeWidth="1.5" />
      <path d="M-15-5Q-10-14 2-14" fill="none" stroke="#fff" strokeWidth="2.5" strokeLinecap="round" />
      <path d="M12 9Q16 4 16-2" fill="none" stroke="#9fadbb" strokeWidth="1.2" />
    </g>
  );
}

export function MedicineScene({ label, active }: { label: string; active: number }) {
  const key = useId();
  const url = (name: string) => `url(#${key}${name})`;
  return (
    <svg viewBox="0 0 560 480" role="img" aria-label={label} className="medicine-scene">
      <defs>
        <linearGradient id={`${key}front`} x2="1" y2="1">
          <stop stopColor="#fff" />
          <stop offset="1" stopColor="#dfe8f1" />
        </linearGradient>
        <linearGradient id={`${key}side`} x2="1">
          <stop stopColor="#aebdcc" />
          <stop offset="1" stopColor="#8596a8" />
        </linearGradient>
        <linearGradient id={`${key}top`} x2="0" y2="1">
          <stop stopColor="#dbe5ee" />
          <stop offset="1" stopColor="#fff" />
        </linearGradient>
        <linearGradient id={`${key}blue`} x2="1" y2=".6">
          <stop stopColor="#0b3fb8" />
          <stop offset=".55" stopColor="#1673e6" />
          <stop offset="1" stopColor="#31c3e8" />
        </linearGradient>
        <linearGradient id={`${key}foil`} x2="1" y2="1">
          <stop stopColor="#f6f8fa" />
          <stop offset=".3" stopColor="#b9c4cf" />
          <stop offset=".5" stopColor="#eef2f5" />
          <stop offset=".75" stopColor="#a7b3bf" />
          <stop offset="1" stopColor="#dce3e9" />
        </linearGradient>
        <radialGradient id={`${key}shadow`}>
          <stop stopColor="#000" stopOpacity=".5" />
          <stop offset="1" stopColor="#000" stopOpacity="0" />
        </radialGradient>
        <clipPath id={`${key}face`}>
          <path d="M66 96H406V356H66z" />
        </clipPath>
        <pattern id={`${key}emboss`} width="7" height="7" patternUnits="userSpaceOnUse">
          <circle cx="3.5" cy="3.5" r="1" fill="#8896a4" opacity=".6" />
        </pattern>
      </defs>

      <ellipse cx="276" cy="386" rx="262" ry="42" fill={url("shadow")} />

      <g id="medicine-box">
        <path d="M66 96 132 46H474L406 96z" fill={url("top")} />
        <path d="M92 90 144 52H458L398 90z" fill="none" stroke="#a9b8c6" strokeWidth="1" strokeDasharray="4 3" />
        <path d="M220 96q6-20 30-20h40q20 0 12 20" fill="#eaf1f7" stroke="#a9b8c6" />
        <path d="M406 96 474 46V302L406 356z" fill={url("side")} />
        <path d="M66 96H406V356H66z" fill={url("front")} />
        <g clipPath={url("face")}>
          <path d={HEXAGONS} fill="none" stroke="#1673e6" strokeWidth="1" opacity=".16" />
          <path d="M66 96H406V122C330 150 250 104 170 128 130 140 96 138 66 130z" fill={url("blue")} />
          <path d="M66 138C110 148 150 140 190 130 260 112 330 158 406 130" fill="none" stroke="#31c3e8" strokeWidth="2" opacity=".7" />
          <path d="M66 356V346C150 330 250 352 406 342V356z" fill={url("blue")} />
        </g>
        <path d="M66 96H406V356H66z" fill="none" stroke="#fff" strokeWidth="1.5" />
        <path d="M406 96V356" stroke="#71859a" strokeWidth="1.2" />

        <g fill="#fff" fontFamily="var(--font-ubuntu), var(--font-kantumruy), sans-serif">
          <path d="M84 107h5v-5h6v5h5v6h-5v5h-6v-5h-5z" />
          <text x="108" y="115" fontSize="11" fontWeight="700">20 tablets · ២០ គ្រាប់</text>
        </g>
        <g fill="#0b1b30" fontFamily="var(--font-ubuntu), var(--font-kantumruy), sans-serif">
          <text x="92" y="184" fontSize="40" fontWeight="700" letterSpacing="-1">Paracetamol</text>
          <text x="93" y="211" fontSize="14" fill="#27476b">ប៉ារ៉ាសេតាមុល</text>
          <text x="92" y="250" fontSize="29" fontWeight="700" fill="#0b3fb8">500 mg</text>
          <text x="92" y="279" fontSize="11.5">For pain and fever. Read the leaflet before use.</text>
          <text x="92" y="294" fontSize="11">សម្រាប់ការឈឺចាប់ និងគ្រុនក្តៅ</text>
          <text x="92" y="322" fontSize="9" fill="#3d536b">Keep below 30 °C</text>
          <text x="92" y="335" fontSize="9" fill="#3d536b">Keep out of reach of children</text>
        </g>
        <rect x="264" y="308" width="120" height="28" rx="3" fill="#e8eef4" stroke="#8fa0b2" />
        <g fill="#0b1b30" fontFamily="ui-monospace, monospace" fontWeight="700">
          <text x="270" y="320" fontSize="9">LOT A0000</text>
          <text x="270" y="332" fontSize="11.5">EXP 03/2028</text>
        </g>
        <g transform="translate(352 234)">
          <circle r="31" fill="#fff" stroke="#1673e6" strokeWidth="1.5" />
          <circle r="26" fill="none" stroke="#1673e6" strokeDasharray="2 3" />
          <Tablet x={0} y={-1} />
        </g>

        {/* Side of the box, in perspective */}
        <g transform="matrix(.68 -.5 0 1 406 96)" fill="#16283c">
          <path d="M0 0H100V30H0z" fill="#0b3fb8" opacity=".85" />
          <g transform="translate(17 56)">
            <path d="M-5-5H73V62H-5z" fill="#eef3f7" />
            <path d={BARCODE} />
            <text y="57" fontSize="8" fontFamily="ui-monospace, monospace">0 000000 000000</text>
          </g>
          <path d="M14 142h72M14 152h60M14 162h68M14 172h44M14 190h72M14 200h56M14 210h64" stroke="#2b415a" strokeWidth="2.5" opacity=".6" />
        </g>
      </g>

      {/* Blister pack */}
      <g transform="translate(330 352) rotate(-9)">
        <rect x="5" y="9" width="212" height="98" rx="12" fill="#000" opacity=".28" />
        <rect width="212" height="98" rx="12" fill={url("foil")} stroke="#8795a3" />
        <rect width="212" height="98" rx="12" fill={url("emboss")} />
        <path d="M43 4V94M85 4V94M127 4V94M169 4V94M6 49H206" stroke="#7f8d9b" strokeWidth=".8" strokeDasharray="2 3" />
        {range(10).map((index) =>
          index === 4 ? (
            <g key={index} transform="translate(190 26)">
              <ellipse rx="19" ry="17" fill="#77848f" />
              <path d="M-12-6 0 2 10-9 6 5 14 9-2 8-10 13-5 2z" fill="#e9eef2" stroke="#8d9aa8" strokeWidth=".8" />
            </g>
          ) : (
            <Tablet key={index} x={22 + (index % 5) * 42} y={index < 5 ? 26 : 72} />
          ),
        )}
      </g>
      <g transform="translate(300 424) rotate(14)">
        <ellipse cx="2" cy="9" rx="22" ry="11" fill="#000" opacity=".3" />
        <path d="M-20-2V5C-20 18 20 18 20 5V-2z" fill="#c9d3dc" />
        <ellipse cy="-2" rx="20" ry="11" fill="#fff" stroke="#c0cbd5" />
        <path d="M-14-4 14 0" stroke="#aab6c2" strokeWidth="1.8" />
      </g>

      {MARKS.map((mark, index) => (
        <rect key={mark.y} {...mark} rx="9" className="mark" data-active={index === active} />
      ))}
    </svg>
  );
}
