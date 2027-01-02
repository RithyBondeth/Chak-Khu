import type { Copy } from "../lib/content";
import { BuildArt, PhotoArt, VoiceArt } from "./art/HelpArt";
import { Landscape } from "./art/Landscape";
import { FEEDBACK_URL, PHOTO_GUIDE_URL, REPO_URL, SPEC_URL } from "../lib/links";

const HELP_ART = { photos: PhotoArt, ideas: VoiceArt, code: BuildArt };
const HELP_LINKS = { photos: PHOTO_GUIDE_URL, ideas: FEEDBACK_URL, code: REPO_URL };

export function Help({ copy }: { copy: Copy["help"] }) {
  return (
    <section id="help" className="band help">
      <div className="wrap">
        <div className="intro rise">
          <h2>{copy.title}</h2>
          <p className="lead">{copy.lead}</p>
        </div>
        <ul className="help-list">
          {(Object.keys(HELP_LINKS) as (keyof typeof HELP_LINKS)[]).map((id) => {
            const Art = HELP_ART[id];
            return (
            <li key={id} className="rise">
              <Art />
              <h3>{copy[id].title}</h3>
              <p>{copy[id].text}</p>
              <a href={HELP_LINKS[id]} className="button button-dark">
                {copy[id].link}
              </a>
            </li>
            );
          })}
        </ul>
      </div>
    </section>
  );
}

export function Footer({ copy }: { copy: Copy["footer"] }) {
  return (
    <footer className="footer">
      <Landscape />
      <div className="wrap footer-grid">
        <div>
          <h2>{copy.safetyTitle}</h2>
          <p>{copy.safety}</p>
        </div>
        <div>
          <p>{copy.made}</p>
          <p className="footer-links">
            <a href={REPO_URL}>GitHub</a>
            <a href={SPEC_URL}>{copy.spec}</a>
          </p>
        </div>
      </div>
    </footer>
  );
}
