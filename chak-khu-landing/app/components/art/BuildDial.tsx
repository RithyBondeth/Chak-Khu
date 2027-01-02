import { Iris } from "./Iris";
import { polar, range } from "./geometry";

const TICKS = 20;

/** One arc for each step: full, half, or empty, to match the list beside it. */
export function BuildDial({ states }: { states: string[] }) {
  const slice = (Math.PI * 2) / states.length;
  return (
    <div className="dial" aria-hidden="true">
      <Iris className="dial-iris" />
      <svg viewBox="-200 -200 400 400">
        {states.map((state, step) => {
          const start = -Math.PI / 2 + step * slice + 0.05;
          const filled = state === "built" ? TICKS : state === "partly" ? TICKS / 2 : 0;
          const ticks = (from: number, to: number) =>
            range(TICKS)
              .slice(from, to)
              .map((tick) => {
                const angle = start + (tick / (TICKS - 1)) * (slice - 0.1);
                return `M${polar(angle, 158)}L${polar(angle, 184)}`;
              })
              .join("");
          return (
            <g key={step} strokeWidth="5" strokeLinecap="round">
              <path d={ticks(filled, TICKS)} className="dial-empty" />
              <path d={ticks(0, filled)} className="dial-full" />
            </g>
          );
        })}
      </svg>
    </div>
  );
}
