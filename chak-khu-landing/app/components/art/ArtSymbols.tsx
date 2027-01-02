import { NoteSymbols } from "./Banknote";
import { SkinPaint } from "./Finger";
import { GesturePaint } from "./GestureArt";
import { IrisSymbol } from "./Iris";

/** Drawings used more than once on the page. They show only where another picture refers to them. */
export function ArtSymbols() {
  return (
    <svg width="0" height="0" className="art-symbols" aria-hidden="true">
      <IrisSymbol />
      <NoteSymbols />
      <defs>
        <SkinPaint />
        <GesturePaint />
      </defs>
    </svg>
  );
}
