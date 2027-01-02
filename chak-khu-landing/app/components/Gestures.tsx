import { useEffect, useRef, useState } from "react";
import type { Copy } from "../lib/content";
import { GestureArt, type GestureId } from "./art/GestureArt";

export function Gestures({ copy }: { copy: Copy["gestures"] }) {
  const listRef = useRef<HTMLUListElement>(null);
  const [playing, setPlaying] = useState<ReadonlySet<string>>(new Set());
  const ids = Object.keys(copy.items) as GestureId[];

  const setPlay = (id: string, play: boolean) =>
    setPlaying((previous) => {
      const next = new Set(previous);
      if (play) next.add(id);
      else next.delete(id);
      return next;
    });

  // Each gesture plays when it scrolls into view. Pointing at it replays it.
  useEffect(() => {
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          const id = (entry.target as HTMLElement).dataset.gesture;
          if (id) setPlay(id, entry.isIntersecting);
        }
      },
      { threshold: 0.8 },
    );
    Array.from(listRef.current?.children ?? []).forEach((item) => observer.observe(item));
    return () => observer.disconnect();
  }, []);
  return (
    <section className="band">
      <div className="wrap">
        <div className="intro rise">
          <h2>{copy.title}</h2>
          <p className="lead">{copy.lead}</p>
        </div>
        <ul ref={listRef} className="gestures">
          {ids.map((id) => (
            <li
              key={id}
              data-gesture={id}
              data-play={playing.has(id)}
              onPointerEnter={() => {
                setPlay(id, false);
                requestAnimationFrame(() => setPlay(id, true));
              }}
            >
              <GestureArt id={id} />
              <div className="card-text">
                <h3>{copy.items[id].title}</h3>
                <p>{copy.items[id].text}</p>
              </div>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
