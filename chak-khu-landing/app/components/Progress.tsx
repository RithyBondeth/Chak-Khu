import type { Copy } from "../lib/content";
import { BuildDial } from "./art/BuildDial";

export function Progress({ copy }: { copy: Copy["progress"] }) {
  return (
    <section id="progress" className="band">
      <div className="wrap progress-grid">
        <div className="intro rise">
          <h2>{copy.title}</h2>
          <p className="lead">{copy.lead}</p>
          <BuildDial states={copy.steps.map((step) => step.state)} />
        </div>
        <ol className="timeline">
          {copy.steps.map((step, index) => (
            <li key={index} data-state={step.state}>
              <p className="state">{copy.states[step.state as keyof typeof copy.states]}</p>
              <h3>{step.title}</h3>
              <p>{step.text}</p>
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}
