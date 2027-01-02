import { type CSSProperties, type PointerEvent, useRef, useState } from "react";
import { type Copy, type Locale, NOTES, type NoteId, PATTERNS } from "../lib/content";
import { REPO_URL } from "../lib/links";
import { playPattern, toPulses } from "../lib/pulse";
import { speak, useCanSpeak } from "../lib/speech";
import { Banknote } from "./art/Banknote";
import { n, range } from "./art/geometry";
import { Iris } from "./art/Iris";

const NOTE_IDS = Object.keys(NOTES) as NoteId[];
const VOICE = range(34)
  .map((index) => {
    const height = 3 + 25 * Math.sin((index / 33) * Math.PI) * (0.3 + 0.7 * Math.abs(Math.sin(index * 1.7)));
    return `M${3 + index * 4.4} ${n(15 - height / 2)}v${n(height)}`;
  })
  .join("");
const GRAIN = range(26)
  .map((index) => `M0 ${6 + index * 13}q50 ${index % 3 ? 7 : -8} 105 0t105 0`)
  .join("");

function Krama() {
  return (
    <svg className="table" viewBox="0 0 210 340" preserveAspectRatio="xMidYMid slice">
      <defs>
        <pattern id="krama" width="22" height="22" patternUnits="userSpaceOnUse">
          <path d="M0 0H22V22H0z" fill="#f6ecdf" />
          <path d="M0 0H11V11H0z" fill="#a31d2b" />
          <path d="M11 0H22V11H11zM0 11H11V22H0z" fill="#cf6a6c" />
          <path d="M0 2.75H22M0 8.25H22M2.75 0V22M8.25 0V22" stroke="#fff" strokeWidth=".7" opacity=".5" />
          <path d="M0 13.75H22M0 19.25H22M13.75 0V22M19.25 0V22" stroke="#a31d2b" strokeWidth=".6" opacity=".4" />
        </pattern>
      </defs>
      <path d="M0 0H210V340H0z" fill="#5b3b20" />
      <path d={GRAIN} fill="none" stroke="#7d5632" strokeWidth="1.6" />
      <path d={GRAIN} fill="none" stroke="#39230f" strokeWidth=".8" transform="translate(0 5)" />
      <path d="M-10-10H230V46Q150 30 96 62T-10 78z" fill="#1d0f05" opacity=".45" transform="translate(0 7)" />
      <path d="M-10-10H230V46Q150 30 96 62T-10 78z" fill="url(#krama)" />
      <path d="M-10 60Q40 50 92 30T230 12M-10 30Q70 26 120 0" fill="none" stroke="#5d0d17" strokeWidth="5" opacity=".22" />
    </svg>
  );
}

export function Hero({ copy, locale }: { copy: Copy["hero"]; locale: Locale }) {
  const stageRef = useRef<HTMLDivElement>(null);
  const [shown, setShown] = useState<{ id: NoteId; turn: number }>({ id: "riel50000", turn: 0 });
  const canSpeak = useCanSpeak(locale);
  const { value, unit } = copy.notes[shown.id];
  const timings = PATTERNS[NOTES[shown.id].pattern];

  const choose = (id: NoteId) => {
    setShown((previous) => ({ id, turn: previous.turn + 1 }));
    playPattern(PATTERNS[NOTES[id].pattern]);
  };

  // The eye and the phone lean gently towards the mouse.
  const lean = (event: PointerEvent) => {
    if (event.pointerType !== "mouse") return;
    const style = stageRef.current?.style;
    style?.setProperty("--lean-x", (event.clientX / innerWidth - 0.5).toFixed(3));
    style?.setProperty("--lean-y", (event.clientY / innerHeight - 0.5).toFixed(3));
  };

  return (
    <section className="hero" onPointerMove={lean}>
      <div className="wrap hero-grid">
        <div className="hero-text">
          <h1 id="main-content" tabIndex={-1}>
            {copy.title}
          </h1>
          <p className="lead">{copy.lead}</p>
          <div className="actions">
            <a href="#help" className="button button-main">
              {copy.primary}
            </a>
            <a href={REPO_URL} className="button">
              {copy.secondary}
            </a>
          </div>
          <p className="status">{copy.status}</p>
        </div>

        <div className="demo">
          <div ref={stageRef} className="stage" aria-hidden="true">
            <Iris className="iris" />
            {/* A new key restarts the animation each time a note is chosen. */}
            <div key={shown.turn} className="scene">
              {toPulses(timings).map((pulse) => (
                <span
                  key={pulse.start}
                  className="ring"
                  style={{ "--delay": `${700 + pulse.start * 3}ms` } as CSSProperties}
                />
              ))}
              <Banknote id={shown.id} className="note note-blurred" />
              <div className="phone">
                <span className="phone-key" />
                <span className="phone-key" />
                <span className="phone-key phone-key-right" />
                <div className="phone-screen">
                  <Krama />
                  <Banknote id={shown.id} className="note" />
                  <svg className="finder" viewBox="0 0 210 130">
                    <path d="M20 4H10Q4 4 4 10V22M190 4h10q6 0 6 6v12M20 126H10q-6 0-6-6V108M190 126h10q6 0 6-6V108" fill="none" stroke="#ffd60a" strokeWidth="4" strokeLinecap="round" />
                  </svg>
                  <span className="scan-line" />
                  <div className="phone-status">
                    <b>9:41</b>
                    <i />
                    <svg viewBox="0 0 42 14">
                      <path d="M2 8l4-1 4-6 2 .5-1.5 5 4-.5 1.5-2 1.5.3-.8 2.7.8 2.7-1.5.3-1.5-2-4-.5 1.5 5-2 .5-4-6-4-1z" fill="#fff" />
                      <rect x="22" y="2" width="16" height="10" rx="3" fill="none" stroke="#fff" />
                      <path d="M24 4h10v6H24z" fill="#fff" />
                      <path d="M39.5 5v4" stroke="#fff" strokeWidth="1.5" />
                    </svg>
                  </div>
                  <div className="phone-answer">
                    <strong>{value}</strong>
                    <span>{unit}</span>
                    <svg viewBox="0 0 152 30">
                      <path d={VOICE} stroke="#ffd60a" strokeWidth="2.2" strokeLinecap="round" />
                    </svg>
                  </div>
                  <span className="glass" />
                </div>
              </div>
            </div>
          </div>

          <div className="demo-controls">
            <p id="demo-title">{copy.demoTitle}</p>
            <div role="group" aria-labelledby="demo-title" className="note-choices">
              {NOTE_IDS.map((id) => (
                <button key={id} type="button" aria-pressed={shown.id === id} onClick={() => choose(id)}>
                  <Banknote id={id} />
                  <span>
                    {copy.notes[id].value} {copy.notes[id].unit}
                  </span>
                </button>
              ))}
            </div>
            <div className="demo-answer">
              <p aria-live="polite">
                {copy.says} “{value} {unit}”.
              </p>
              {canSpeak && (
                <button type="button" className="text-button" onClick={() => speak(`${value} ${unit}`, locale)}>
                  {copy.listen}
                </button>
              )}
            </div>
            <p className="small">{copy.demoNote}</p>
          </div>
        </div>
      </div>
    </section>
  );
}
