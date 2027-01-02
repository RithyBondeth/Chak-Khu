import { Banknote } from "./Banknote";
import { Finger } from "./Finger";
import { n, range } from "./geometry";

export function PhotoArt() {
  return (
    <svg viewBox="0 0 400 230" aria-hidden="true">
      <rect width="400" height="230" rx="18" fill="#5a3a1e" />
      <path d={range(18).map((index) => `M0 ${6 + index * 13}q70 ${index % 3 ? 9 : -8} 200 0t200 0`).join("")} fill="none" stroke="#7d5530" strokeWidth="2" />
      <g transform="rotate(-7 190 120)">
        <rect x="36" y="58" width="290" height="129" rx="4" opacity=".35" />
        <svg x="30" y="50" width="290" height="129" viewBox="0 0 440 196"><Banknote id="riel1000" /></svg>
      </g>
      <g transform="translate(214 18) rotate(9)">
        <rect x="6" y="8" width="118" height="210" rx="20" opacity=".4" />
        <rect width="118" height="210" rx="20" fill="#aeb5bf" />
        <rect x="3" y="3" width="112" height="204" rx="17" fill="#08090c" />
        <rect x="8" y="22" width="102" height="140" fill="#6b4726" />
        <svg x="12" y="62" width="94" height="42" viewBox="0 0 440 196"><Banknote id="riel1000" /></svg>
        <path d="M22 36H14v8M96 36h8v8M22 148H14v-8M96 148h8v-8" fill="none" stroke="#ffd60a" strokeWidth="2.5" strokeLinecap="round" />
        <circle cx="59" cy="183" r="13" fill="none" stroke="#fff" strokeWidth="2.5" />
        <circle cx="59" cy="183" r="9.5" fill="#fff" />
        <circle cx="59" cy="12" r="3.5" fill="#1d222a" stroke="#3b434e" />
      </g>
    </svg>
  );
}

const SPEECH = range(30).map((index) => {
  const height = 8 + 34 * Math.sin((index / 29) * Math.PI) * (0.35 + 0.65 * Math.abs(Math.sin(index * 1.3)));
  return `M${100 + index * 7} ${n(82 - height / 2)}v${n(height)}`;
}).join("");
// The word "voice" in braille: dots 1-3 down the left, 4-6 down the right.
const BRAILLE = [[1, 1, 1, 0, 0, 1], [1, 0, 1, 0, 1, 0], [0, 1, 0, 1, 0, 0], [1, 0, 0, 1, 0, 0], [1, 0, 0, 0, 1, 0]];

export function VoiceArt() {
  return (
    <svg viewBox="0 0 400 230" aria-hidden="true">
      <defs>
        <linearGradient id="brass" x2="1" y2="1">
          <stop stopColor="#fff0a0" />
          <stop offset=".4" stopColor="#ffd60a" />
          <stop offset="1" stopColor="#d99a00" />
        </linearGradient>
        <radialGradient id="dot" cx=".35" cy=".3">
          <stop stopColor="#fff8d0" />
          <stop offset=".5" stopColor="#e8b400" />
          <stop offset="1" stopColor="#7a5200" />
        </radialGradient>
      </defs>
      <rect width="400" height="230" rx="18" fill="#0a2a8c" />
      <path d={range(14).map((index) => `M0 ${n(16 + index * 17)}Q100 ${n(index * 17 - 12)} 200 ${n(16 + index * 17)}T400 ${n(16 + index * 17)}`).join("")} fill="none" stroke="#3b63dc" strokeWidth="1" />
      <path d="M52 18H300q20 0 20 20v46q0 20-20 20H112l-28 26 5-26H52q-20 0-20-20V38q0-20 20-20z" fill="#04123f" opacity=".5" transform="translate(5 7)" />
      <path d="M52 18H300q20 0 20 20v46q0 20-20 20H112l-28 26 5-26H52q-20 0-20-20V38q0-20 20-20z" fill="#fff" />
      <circle cx="66" cy="61" r="20" fill="#0a2a8c" />
      <path d="M61 51l14 10-14 10z" fill="#ffd60a" />
      <path d={SPEECH} stroke="#0a2a8c" strokeWidth="4" strokeLinecap="round" transform="translate(4 -21)" />
      <g transform="translate(112 126)">
        <rect x="5" y="8" width="262" height="82" rx="10" fill="#04123f" opacity=".55" />
        <rect width="262" height="82" rx="10" fill="url(#brass)" stroke="#8a6200" />
        <rect x="5" y="5" width="252" height="72" rx="7" fill="none" stroke="#a67c00" opacity=".7" />
        {[[12, 12], [250, 12], [12, 70], [250, 70]].map(([x, y]) => (
          <g key={`${x}-${y}`}>
            <circle cx={x} cy={y} r="3.6" fill="#c98a00" stroke="#7a5200" strokeWidth=".7" />
            <path d={`M${x - 2} ${y - 2}l4 4`} stroke="#5c3d00" />
          </g>
        ))}
        {BRAILLE.map((dots, cell) =>
          dots.map((raised, dot) => {
            const x = 34 + cell * 42 + Math.floor(dot / 3) * 17;
            const y = 24 + (dot % 3) * 17;
            return raised ? (
              <g key={`${cell}-${dot}`}>
                <ellipse cx={x + 2} cy={y + 2.6} rx="6.4" ry="6" fill="#7a5200" opacity=".6" />
                <circle cx={x} cy={y} r="6" fill="url(#dot)" stroke="#8a6200" strokeWidth=".5" />
              </g>
            ) : (
              <circle key={`${cell}-${dot}`} cx={x} cy={y} r="2" fill="#a67c00" opacity=".6" />
            );
          }),
        )}
      </g>
      <g transform="translate(318 168) rotate(-32)">
        <Finger />
      </g>
    </svg>
  );
}

const LINES = [[0, 70, 34], [14, 46, 62], [14, 88, 20], [28, 54, 40], [28, 30, 70], [14, 24, 0], [0, 12, 0], [0, 84, 26], [14, 60, 30]];

const KEYS = range(4).map((row) => range(20).map((key) => `M${n(83 - row * 3 + key * (11.9 + row * 0.3))} ${n(184.5 + row * 3.6)}h${n(8.6 + row * 0.2)}`).join("")).join("");

export function BuildArt() {
  return (
    <svg viewBox="0 0 400 230" aria-hidden="true">
      <defs>
        <linearGradient id="aluminium" x2="0" y2="1">
          <stop stopColor="#f4f6f8" />
          <stop offset="1" stopColor="#a4acb7" />
        </linearGradient>
        <linearGradient id="mug" x2="1">
          <stop stopColor="#fff" />
          <stop offset=".6" stopColor="#dbe1e8" />
          <stop offset="1" stopColor="#98a3b0" />
        </linearGradient>
      </defs>
      <rect width="400" height="230" rx="18" fill="#31404f" />
      <path d={range(7).map((row) => `M0 ${8 + row * 24}H400`).join("") + range(7).map((row) => range(9).map((column) => `M${column * 50 + (row % 2) * 25} ${8 + row * 24}v24`).join("")).join("")} stroke="#3e5062" strokeWidth="1.5" />
      <path d="M0 168H400V212q0 18-18 18H18q-18 0-18-18z" fill="#6b4527" />
      <path d={range(6).map((index) => `M0 ${176 + index * 10}q90 ${index % 2 ? 5 : -4} 200 0t200 0`).join("")} fill="none" stroke="#8a5d38" strokeWidth="1.5" />

      <g transform="translate(34 168)">
        <path d="M-15-30H15L11 4H-11z" fill="#c4603b" />
        <path d="M-17-36H17v8H-17z" fill="#d9774f" />
        <path d="M5-28L3 4h8L15-28z" fill="#8a3f24" opacity=".5" />
        {[-64, -40, -18, 6, 28, 52].map((turn, index) => (
          <g key={turn} transform={`translate(0 -36) rotate(${turn}) scale(${index % 2 ? 0.86 : 1})`}>
            <path d="M0 0C-9-16-8-38 0-54 8-38 9-16 0 0z" fill={index % 2 ? "#2f8f56" : "#45b071"} />
            <path d="M0 0V-48M0-12l-5-5M0-12l5-5M0-22l-6-6M0-22l6-6M0-32l-5-6M0-32l5-6" stroke="#1d5c38" strokeWidth=".9" fill="none" />
          </g>
        ))}
      </g>

      <ellipse cx="200" cy="207" rx="150" ry="9" opacity=".4" />
      <path d="M88 22H312q10 0 10 10V178H78V32q0-10 10-10z" fill="url(#aluminium)" />
      <path d="M90 26H310q8 0 8 8V175H82V34q0-8 8-8z" fill="#07090d" />
      <rect x="89" y="36" width="222" height="132" rx="2" fill="#10141b" />
      <path d="M89 36h222v12H89z" fill="#232a35" />
      <circle cx="96" cy="42" r="2" fill="#ff6b5e" /><circle cx="103" cy="42" r="2" fill="#ffd60a" /><circle cx="110" cy="42" r="2" fill="#46d17f" />
      <path d="M122 38h38v10h-38z" fill="#10141b" />
      <path d="M128 43h26" stroke="#dfe5ee" strokeWidth="2" />
      <path d="M89 48h32v120H89z" fill="#1a202a" />
      <path d="M94 56h18M98 64h17M98 72h12M94 82h20M98 90h12M98 98h16M98 106h10M94 116h17M98 124h14" stroke="#5c6879" strokeWidth="2.6" strokeLinecap="round" />
      {LINES.map(([indent, first, second], row) => (
        <g key={row} strokeWidth="3" strokeLinecap="round" transform="translate(-2 -1)">
          <path d={`M127 ${59 + row * 11.6}h2`} stroke="#465062" />
          <path d={`M${136 + indent} ${59 + row * 11.6}h${first * 0.7}`} stroke={["#ff8fb1", "#8fc7ff", "#8fe3b0"][row % 3]} />
          {second > 0 && <path d={`M${142 + indent + first * 0.7} ${59 + row * 11.6}h${second * 0.7}`} stroke="#dfe5ee" />}
        </g>
      ))}
      <path d="M242 54h64v108h-64z" fill="#1a202a" />
      <rect x="252" y="58" width="44" height="98" rx="8" fill="#000" stroke="#8d96a3" strokeWidth="1.5" />
      <path d="M255 72h38v46h-38z" fill="#6b4726" />
      <svg x="256" y="86" width="36" height="16" viewBox="0 0 440 196"><Banknote id="riel20000" /></svg>
      <path d="M258 79v-4h4M290 79v-4h-4M258 111v4h4M290 111v4h-4" fill="none" stroke="#ffd60a" strokeWidth="1.5" />
      <text x="274" y="134" fontSize="10" fontWeight="700" textAnchor="middle" fill="#ffd60a">20,000</text>
      <path d="M262 142h24M266 148h16" stroke="#fff" strokeWidth="2" strokeLinecap="round" />
      <path d="M89 36H200L140 168H89z" fill="#fff" opacity=".05" />
      <path d="M72 180H328l18 20q2 7-7 7H61q-9 0-7-7z" fill="url(#aluminium)" />
      <path d="M78 182H322l9 17H69z" fill="#20252d" />
      <path d={KEYS} stroke="#7b8694" strokeWidth="2.5" />
      <path d="M170 201h60l2 4h-64z" fill="#c9d0d8" stroke="#8d96a3" strokeWidth=".6" />
      <circle cx="200" cy="31" r="1.6" fill="#3b63dc" />

      <g transform="translate(364 178)">
        <ellipse cx="2" cy="27" rx="24" ry="5" opacity=".35" />
        <path d="M17-6q16-2 15 11T14 18" fill="none" stroke="#dbe1e8" strokeWidth="5" />
        <path d="M-18-12H18L15 24q-1 4-15 4t-15-4z" fill="url(#mug)" />
        <ellipse cy="-12" rx="18" ry="5" fill="#fff" />
        <ellipse cy="-11.5" rx="15" ry="3.6" fill="#4a2a14" />
        <circle cy="7" r="8" fill="#ffd60a" /><circle cy="7" r="3.5" />
        <path d="M-6-22q-6-7 0-14t0-14M6-22q-6-7 0-14t0-14" fill="none" stroke="#fff" strokeWidth="2" strokeLinecap="round" opacity=".35" />
      </g>
    </svg>
  );
}
