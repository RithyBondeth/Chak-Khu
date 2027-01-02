import { NOTES, type NoteId } from "../../lib/content";
import { lattice, n, range, rosette } from "./geometry";
import { Palm } from "./Palm";
import { Temple } from "./Temple";

const LEFT_ROSETTE = rosette(58, 98, 31, 9, 12, 9) + rosette(58, 98, 18, 6, 9, 6);
const MIDDLE_ROSETTE = rosette(220, 80, 66, 7, 28, 6);
const CORNERS = rosette(414, 26, 9, 4, 8, 4) + rosette(26, 170, 9, 4, 8, 4);
const TOP_BAND = lattice(44, 15, 352, 4.5, 30);
const BOTTOM_BAND = lattice(44, 181, 352, 4.5, 30);
const SIDE_BANDS = lattice(-76, 0, 152, 3.5, 15, 4);
const FIELD = range(20)
  .map((index) => {
    const y = 26 + index * 7.6;
    const rise = 12 * Math.sin(index * 0.35);
    return `M12 ${n(y)}C90 ${n(y - 22 - rise)} 160 ${n(y + 24)} 230 ${n(y)}S360 ${n(y - 26 + rise)} 428 ${n(y)}`;
  })
  .join("");
const SKY = range(22).map((index) => `M${n(158 + Math.abs(index - 8) * 1.4)} ${34 + index * 3.4}H${n(282 - Math.abs(index - 8) * 1.4)}`).join("");
const MICROTEXT = "SAMPLE NOT MONEY ចក្ខុ ".repeat(9);

const PETAL = "M0 0C-15-12-14-38 0-56 14-38 15-12 0 0z";
const VEINS = "M0-4V-50M-3-8C-7-20-6-34-1-48M3-8C7-20 6-34 1-48M-5-12C-10-22-9-30-5-38M5-12C10-22 9-30 5-38";

function Lotus({ paper, tone, ink }: { paper: string; tone: string; ink: string }) {
  const layers = [
    { angles: [-78, -52, -26, 0, 26, 52, 78], size: 1, fill: tone },
    { angles: [-62, -36, -12, 12, 36, 62], size: 0.86, fill: paper },
    { angles: [-40, -18, 0, 18, 40], size: 0.66, fill: tone },
  ];
  return (
    <g transform="translate(220 110)" stroke={ink} strokeLinejoin="round">
      <path d="M-62 4C-40-8-20-4 0 4 20-4 40-8 62 4 40 14 20 14 0 8-20 14-40 14-62 4z" fill={tone} strokeWidth=".9" />
      <path d="M-54 4C-34 0-16 2 0 6 16 2 34 0 54 4M-40-1l6 9M-26-3l5 11M26-3l-5 11M40-1l-6 9" fill="none" strokeWidth=".5" />
      {layers.map(({ angles, size, fill }) =>
        angles.map((angle) => (
          <g key={`${size}-${angle}`} transform={`rotate(${angle}) scale(${size})`}>
            <path d={PETAL} fill={fill} strokeWidth="1" />
            <path d={VEINS} fill="none" strokeWidth=".5" opacity=".7" />
          </g>
        )),
      )}
    </g>
  );
}

const WATER = range(9).map((index) => `M${n(162 + index * 2)} ${n(104 + index * 3.4)}q7-2 14 0t14 0 14 0 14 0 14 0 14 0${index < 4 ? " 14 0" : ""}`).join("");

function Boat({ paper, tone, ink }: { paper: string; tone: string; ink: string }) {
  return (
    <g strokeLinejoin="round">
      <circle cx="246" cy="62" r="15" fill={paper} stroke={ink} strokeWidth=".8" />
      <path d="M160 102C176 90 190 96 204 88S236 96 250 89 272 96 280 102z" fill={tone} stroke={ink} strokeWidth=".7" />
      <Palm x={176} y={100} size={0.52} leaf={ink} trunk={ink} />
      <Palm x={188} y={98} size={0.4} leaf={ink} trunk={ink} />
      <Palm x={270} y={100} size={0.44} leaf={ink} trunk={ink} />
      <path d={WATER} fill="none" stroke={ink} strokeWidth=".7" />
      <path d="M168 105C184 117 240 120 276 99 262 124 190 128 168 105z" fill={tone} stroke={ink} strokeWidth="1.1" />
      <path d="M176 110C196 117 238 117 266 106M184 115C202 120 234 120 256 112" fill="none" stroke={ink} strokeWidth=".6" />
      <path d="M200 112V98Q216 84 234 97V111" fill={paper} stroke={ink} strokeWidth="1" />
      <path d="M204 112V96M209 113V93M214 113V91M219 113V91M224 113V92M229 112V94" stroke={ink} strokeWidth=".5" />
      <path d="M250 106l-2-14q3-5 6 0l2 13z" fill={ink} />
      <circle cx="251" cy="86" r="3" fill={ink} />
      <path d="M244 85q7-7 14 0z" fill={tone} stroke={ink} strokeWidth=".7" />
      <path d="M252 94l14 27" stroke={ink} strokeWidth="1.2" />
    </g>
  );
}

const COLUMNS = range(10).map((index) => 170 + index * 11.1);

function Hall({ paper, tone, ink }: { paper: string; tone: string; ink: string }) {
  return (
    <g stroke={ink} strokeWidth=".8" strokeLinejoin="round">
      <path d="M196 62Q196 36 220 34 244 36 244 62z" fill={tone} />
      <path d="M202 62Q203 42 216 35M211 62Q212 42 218 34M220 62V34M229 62Q228 42 222 34M238 62Q237 42 224 35" fill="none" strokeWidth=".5" />
      <path d="M216 34V28h8v6M220 28V20" fill={paper} />
      <path d="M220 20h9l-2 3 2 3h-9" fill={tone} />
      <path d="M160 74 220 54l60 20v5H160z" fill={paper} />
      <path d="M176 72.5 220 58l44 14.5z" fill={tone} />
      <path d="M164 79h112v5H164zM162 117h116v4H162zM157 121h126v4H157zM152 125h136v4H152z" fill={paper} />
      <path d="M166 84h108v33H166z" fill={ink} opacity=".8" />
      {COLUMNS.map((x) => (
        <g key={x}>
          <path d={`M${n(x - 3)} 84h6v3h-1v27h1v3h-6v-3h1V87h-1z`} fill={paper} />
          <path d={`M${n(x - 0.8)} 88v25M${n(x + 0.8)} 88v25`} strokeWidth=".4" />
        </g>
      ))}
    </g>
  );
}

/** An invented, engraved-style note marked as a sample. Real money is never copied. */
function NoteSymbol({ id }: { id: NoteId }) {
  const key = `${id}-`;
  const { numeral, sign, from: paper, to: tone, ink } = NOTES[id];
  const label = sign === "$" ? `$${numeral}` : Number(numeral).toLocaleString("en-US");
  const art = { paper, tone, ink };
  const url = (name: string) => `url(#${key}${name})`;
  return (
    <symbol id={`note-${id}`} viewBox="0 0 440 196">
      <defs>
        <linearGradient id={`${key}paper`} x2="1" y2="1">
          <stop stopColor="#fff" />
          <stop offset=".3" stopColor={paper} />
          <stop offset=".62" stopColor={paper} />
          <stop offset="1" stopColor={tone} />
        </linearGradient>
        <radialGradient id={`${key}glow`}>
          <stop stopColor="#fffaf0" stopOpacity=".95" />
          <stop offset="1" stopColor={paper} stopOpacity="0" />
        </radialGradient>
        <linearGradient id={`${key}foil`} x2="0" y2="1">
          <stop stopColor="#f8fbff" />
          <stop offset=".25" stopColor="#a8c9e8" />
          <stop offset=".45" stopColor="#f3d9f0" />
          <stop offset=".65" stopColor="#bfe8d2" />
          <stop offset="1" stopColor="#8fa6c8" />
        </linearGradient>
        <pattern id={`${key}mesh`} width="5" height="5" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">
          <path d="M0 0H5M0 0V5" stroke="#5d7594" strokeWidth=".6" />
        </pattern>
        <path id={`${key}line`} d="M44 27H396" />
      </defs>

      <rect width="440" height="196" rx="6" fill={url("paper")} />
      <path d={FIELD} fill="none" stroke={tone} strokeWidth=".7" opacity=".65" />
      <circle cx="220" cy="84" r="92" fill={url("glow")} />
      <g fill="none" stroke={ink} strokeWidth=".45">
        <path d={TOP_BAND + BOTTOM_BAND} />
        <path d={SIDE_BANDS} transform="translate(14 98) rotate(90)" />
        <path d={SIDE_BANDS} transform="translate(426 98) rotate(90)" />
        <path d={CORNERS} />
        <path d={LEFT_ROSETTE} stroke={tone} strokeWidth=".7" />
        <path d={MIDDLE_ROSETTE} stroke={tone} strokeWidth=".6" />
      </g>
      <path d="M6 6H434V190H6zM22 23H418V173H22z" fill="none" stroke={ink} strokeWidth=".9" />

      <path d={SKY} stroke={ink} strokeWidth=".35" opacity=".55" />
      {id === "riel50000" && (
        <g transform="translate(220 116) scale(.68)">
          <Temple stone={paper} line={ink} dark={ink} />
          <g transform="matrix(1 0 0 -.25 0 14)" opacity=".28">
            <Temple stone={tone} line={ink} dark={ink} />
          </g>
        </g>
      )}
      {id === "riel20000" && <Lotus {...art} />}
      {id === "riel1000" && <Boat {...art} />}
      {id === "dollar20" && <Hall {...art} />}

      <path d="M346 8h24v180h-24z" fill={url("foil")} opacity=".9" />
      <path d="M346 8h24v180h-24z" fill={url("mesh")} opacity=".5" />
      {range(5).map((index) => (
        <g key={index} transform={`translate(358 ${32 + index * 33}) scale(.16)`} fill={ink} opacity=".7">
          <path d={PETAL} transform="rotate(-38)" />
          <path d={PETAL} />
          <path d={PETAL} transform="rotate(38)" />
        </g>
      ))}
      <path d="M101 8V188" stroke="#d9dee6" strokeWidth="3.5" />
      <path d="M101 8V188" stroke={ink} strokeWidth="3.5" strokeDasharray="9 7" opacity=".65" />

      <text fontSize="4.4" fill={ink} fontFamily="var(--font-ubuntu), var(--font-kantumruy), sans-serif">
        <textPath href={`#${key}line`}>{MICROTEXT}</textPath>
      </text>
      <g fill={ink} fontWeight="700" fontFamily="var(--font-ubuntu), var(--font-kantumruy), sans-serif">
        <text x="58" y="104" fontSize="17" textAnchor="middle">{label}</text>
        <text x="30" y="46" fontSize="17">{label}</text>
        <text x="412" y="166" fontSize="11.5" textAnchor="end" stroke={paper} strokeWidth="2.5" paintOrder="stroke">{label}</text>
        <text x="220" y="169" fontSize="42" textAnchor="middle" stroke={paper} strokeWidth="5" strokeLinejoin="round" paintOrder="stroke">{label}</text>
        <text x="30" y="146" fontSize="7">SAMPLE 000000</text>
        <text x="312" y="46" fontSize="8" textAnchor="middle">គំរូ</text>
      </g>
    </symbol>
  );
}

/** Every note, drawn once. The page shows them with Banknote. */
export function NoteSymbols() {
  return (Object.keys(NOTES) as NoteId[]).map((id) => <NoteSymbol key={id} id={id} />);
}

export function Banknote({ id, className }: { id: NoteId; className?: string }) {
  return (
    <svg viewBox="0 0 440 196" className={className} aria-hidden="true">
      <use href={`#note-${id}`} />
    </svg>
  );
}
