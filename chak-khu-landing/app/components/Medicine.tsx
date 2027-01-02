import { useEffect, useRef, useState } from "react";
import type { Copy } from "../lib/content";
import { MedicineScene } from "./art/MedicineScene";

export function Medicine({ copy }: { copy: Copy["medicine"] }) {
  const listRef = useRef<HTMLOListElement>(null);
  const [active, setActive] = useState(0);

  useEffect(() => {
    const steps = Array.from(listRef.current?.children ?? []);
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) setActive(steps.indexOf(entry.target));
        }
      },
      { rootMargin: "-58% 0px -41% 0px" },
    );
    steps.forEach((step) => observer.observe(step));
    return () => observer.disconnect();
  }, []);

  return (
    <section id="medicine" className="band">
      <div className="wrap">
        <div className="intro rise">
          <h2>{copy.title}</h2>
          <p className="lead">{copy.lead}</p>
        </div>
        <div className="medicine-grid">
          <div className="medicine-picture">
            <MedicineScene label={copy.boxLabel} active={active} />
          </div>
          <ol ref={listRef} className="medicine-steps">
            {copy.steps.map((step, index) => (
              <li key={index} data-active={index === active}>
                <h3>{step.title}</h3>
                <p className="says">“{step.says}”</p>
                <p>{step.text}</p>
              </li>
            ))}
          </ol>
        </div>
        <p className="promise rise">{copy.unsure}</p>
      </div>
    </section>
  );
}
