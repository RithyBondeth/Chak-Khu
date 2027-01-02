import type { CSSProperties } from "react";
import { type Copy, SIZE_PARTS } from "../lib/content";
import { FiveLooks, OpenCode, VanishingPhoto } from "./art/PrivacyArt";

const ART = [VanishingPhoto, FiveLooks, OpenCode];
const SHADES = ["#ffd60a", "#3f7bff", "#ff7d54", "#2fbf8a", "#a58bff"];

export function Privacy({ copy }: { copy: Copy["privacy"] }) {
  return (
    <section id="privacy" className="band">
      <div className="wrap">
        <div className="intro rise">
          <h2>{copy.title}</h2>
          <p className="lead">{copy.lead}</p>
        </div>
        <ul className="facts">
          {copy.facts.map((fact, index) => {
            const Art = ART[index];
            return (
              <li key={index} className="card rise">
                <Art />
                <div className="card-text">
                  <h3>
                    <span>{fact.figure}</span> {fact.title}
                  </h3>
                  <p>{fact.text}</p>
                </div>
              </li>
            );
          })}
        </ul>

        <div className="card size rise">
          <h3>{copy.sizeTitle}</h3>
          <p>{copy.sizeLead}</p>
          <div className="size-bar" aria-hidden="true">
            {SIZE_PARTS.map(({ id, size }, index) => (
              <span key={id} style={{ flexGrow: size, background: SHADES[index] }} />
            ))}
          </div>
          <ul className="size-parts">
            {SIZE_PARTS.map(({ id, size }, index) => (
              <li key={id} style={{ "--shade": SHADES[index] } as CSSProperties}>
                <span>{copy.parts[id]}</span> <strong>{size} MB</strong>
              </li>
            ))}
          </ul>
          <p className="small">{copy.voices}</p>
        </div>
      </div>
    </section>
  );
}
