import { useState } from "react";
import { type Copy, PATTERNS, type PatternId } from "../lib/content";
import { playPattern, toPulses } from "../lib/pulse";
import { n, range } from "./art/geometry";
import { PhoneCutaway } from "./art/PhoneCutaway";

const PATTERN_IDS = Object.keys(PATTERNS) as PatternId[];
const WIDTH = 420;

/** The motor's movement over time: it rises fast, then rings out. One unit is one millisecond. */
function wavePath(timings: number[]) {
  const pulses = toPulses(timings);
  const strength = (time: number) =>
    Math.max(
      0,
      ...pulses.map(({ start, length }) => {
        const since = time - start;
        if (since < 0) return 0;
        if (since <= length) return 1 - Math.exp(-since / 5);
        return Math.exp(-(since - length) / 7);
      }),
    );
  return `M${range(WIDTH / 1.2 + 1)
    .map((step) => {
      const time = step * 1.2;
      return `${n(time)} ${n(40 - Math.sin(time * 0.95) * 32 * strength(time))}`;
    })
    .join("L")}`;
}

const WAVES = Object.fromEntries(PATTERN_IDS.map((id) => [id, wavePath(PATTERNS[id])])) as Record<PatternId, string>;
const RULER = range(43).map((index) => `M${index * 10} 92v${index % 5 === 0 ? -9 : -4}`).join("");

function Wave({ id }: { id: PatternId }) {
  return (
    <svg className="wave" viewBox="0 0 420 94" aria-hidden="true">
      <path d={RULER} className="wave-ruler" />
      <path d={WAVES[id]} className="wave-rest" />
      <path d={WAVES[id]} className="wave-line" pathLength="1" />
    </svg>
  );
}

export function Touch({ copy }: { copy: Copy["touch"] }) {
  const [played, setPlayed] = useState<{ id: PatternId; turn: number } | null>(null);

  const play = (id: PatternId) => {
    setPlayed((previous) => ({ id, turn: (previous?.turn ?? 0) + 1 }));
    playPattern(PATTERNS[id]);
  };

  return (
    <section id="touch" className="band touch">
      <div className="wrap">
        <div className="touch-top">
          <div className="intro rise">
            <h2>{copy.title}</h2>
            <p className="lead">{copy.lead}</p>
            <p>{copy.hint}</p>
          </div>
          <PhoneCutaway key={played?.turn} playing={played !== null} />
        </div>
        <ul className="patterns">
          {PATTERN_IDS.map((id) => {
            const pattern = copy.patterns[id];
            const playing = played?.id === id;
            return (
              <li key={id}>
                <button type="button" onClick={() => play(id)} data-playing={playing}>
                  <span className="pattern-name">{pattern.name}</span>
                  <span>{pattern.range}</span>
                  <Wave key={playing ? played.turn : 0} id={id} />
                  <span className="pattern-feel">{pattern.feel}</span>
                </button>
              </li>
            );
          })}
        </ul>
        <p className="small">{copy.slow}</p>
        <p className="sr-only" aria-live="polite">
          {played && `${copy.played}: ${copy.patterns[played.id].name}. ${copy.patterns[played.id].feel}.`}
        </p>
      </div>
    </section>
  );
}
