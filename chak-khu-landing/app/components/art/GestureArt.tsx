import type { Copy } from "../../lib/content";
import { Finger } from "./Finger";
import { range } from "./geometry";

export type GestureId = keyof Copy["gestures"]["items"];

const FINGERS: Record<GestureId, [x: number, y: number, turn: number, size: number][]> = {
  swipe: [[150, 200, -8, 1]],
  tap: [[150, 196, -8, 1]],
  double: [[150, 196, -8, 1]],
  three: [[100, 214, -14, 0.82], [148, 186, -2, 0.86], [196, 206, 10, 0.82]],
  volume: [[232, 128, -74, 0.95]],
};

function MoneyScreen() {
  return (
    <g>
      <rect width="164" height="330" fill="#3a2b1b" />
      <path d={range(14).map((index) => `M0 ${8 + index * 24}q40 ${index % 2 ? 7 : -6} 82 0t82 0`).join("")} fill="none" stroke="#6d5133" strokeWidth="1.6" opacity=".7" />
      <rect x="7" y="93" width="152" height="68" rx="3" opacity=".4" />
      <use href="#note-riel50000" x="5" y="90" width="154" height="68.6" />
      <path d="M22 78H10v12M142 78h12v12M22 174H10v-12M142 174h12v-12" fill="none" stroke="#ffd60a" strokeWidth="3.4" strokeLinecap="round" />
      <path d="M0 226h164v104H0z" fill="#000" />
      <text x="82" y="262" fontSize="26" fontWeight="700" textAnchor="middle" fill="#ffd60a">50,000 ៛</text>
    </g>
  );
}

function MedicineScreen() {
  return (
    <g>
      <rect width="164" height="330" fill="#26323f" />
      <path d={range(9).map((index) => `M0 ${20 + index * 26}H164`).join("")} stroke="#33424f" strokeWidth="1.5" />
      <ellipse cx="80" cy="192" rx="70" ry="9" opacity=".45" />
      <use href="#medicine-box" transform="translate(-4 56) scale(.335 .375)" />
      <path d="M26 58H12v14M138 58h14v14M26 204H12v-14M138 204h14v-14" fill="none" stroke="#ffd60a" strokeWidth="3.4" strokeLinecap="round" />
      <path d="M0 226h164v104H0z" fill="#000" />
      <text x="82" y="262" fontSize="19" fontWeight="700" textAnchor="middle" fill="#ffd60a">Paracetamol</text>
      <text x="82" y="284" fontSize="15" textAnchor="middle" fill="#fff">500 mg</text>
    </g>
  );
}

/** Shared by every gesture picture, so it is placed on the page once. */
export function GesturePaint() {
  return (
    <>
      <linearGradient id="frame" x2="1">
        <stop stopColor="#8f97a3" />
        <stop offset=".08" stopColor="#eef1f4" />
        <stop offset=".16" stopColor="#5d6570" />
        <stop offset=".86" stopColor="#5d6570" />
        <stop offset=".94" stopColor="#dfe3e8" />
        <stop offset="1" stopColor="#767e8a" />
      </linearGradient>
      <clipPath id="small-screen">
        <rect width="164" height="400" rx="22" />
      </clipPath>
    </>
  );
}

export function GestureArt({ id }: { id: GestureId }) {
  const medicine = id === "tap" || id === "volume";
  return (
    <svg viewBox="0 0 300 340" className={`gesture gesture-${id}`} aria-hidden="true">
      <rect x="239" y="92" width="6" height="34" rx="2.5" fill={id === "volume" ? "#ffd60a" : "#8f97a3"} />
      <rect x="239" y="132" width="6" height="34" rx="2.5" fill={id === "volume" ? "#ffd60a" : "#8f97a3"} />
      <rect x="58" y="18" width="184" height="420" rx="32" fill="url(#frame)" />
      <rect x="62" y="22" width="176" height="420" rx="28" fill="#050608" />
      <g transform="translate(68 28)" clipPath="url(#small-screen)">
        <g className="screens">
          {medicine ? <MedicineScreen /> : <MoneyScreen />}
          {id === "swipe" && (
            <g transform="translate(164 0)">
              <MedicineScreen />
            </g>
          )}
        </g>
        <path d="M0 0h164L60 330H0z" fill="#fff" opacity=".05" />
        <text x="18" y="21" fontSize="10" fontWeight="700" fill="#fff">9:41</text>
        <rect x="128" y="13" width="17" height="9" rx="2.5" fill="none" stroke="#fff" />
        <path d="M130 15h11v5h-11zM146.5 16v3" fill="#fff" stroke="#fff" strokeWidth=".8" />
        <path d="M112 21v-2M115 21v-4M118 21v-6M121 21v-8" stroke="#fff" strokeWidth="1.8" />
      </g>
      <circle cx="150" cy="44" r="5.5" fill="#000" stroke="#23272e" strokeWidth="1.5" />
      {FINGERS[id].map(([x, y, turn, size]) => (
        <g key={x} transform={`translate(${x} ${y})`}>
          <circle r="24" className="touch-wave" />
          <circle r="24" className="touch-wave touch-wave-late" />
          <g transform={`rotate(${turn}) scale(${size})`}>
            <g className="finger">
              <Finger />
            </g>
          </g>
        </g>
      ))}
    </svg>
  );
}
