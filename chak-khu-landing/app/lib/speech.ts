import { useSyncExternalStore } from "react";
import type { Locale } from "./content";

function findVoice(locale: Locale) {
  return speechSynthesis
    .getVoices()
    .find((voice) => voice.lang.toLowerCase().startsWith(locale));
}

function subscribe(listener: () => void) {
  if (!("speechSynthesis" in window)) return () => {};
  speechSynthesis.addEventListener("voiceschanged", listener);
  return () => speechSynthesis.removeEventListener("voiceschanged", listener);
}

/** Many devices have no Khmer voice, so check before offering to speak. */
export function useCanSpeak(locale: Locale): boolean {
  return useSyncExternalStore(
    subscribe,
    () => "speechSynthesis" in window && findVoice(locale) !== undefined,
    () => false,
  );
}

export function speak(text: string, locale: Locale) {
  const message = new SpeechSynthesisUtterance(text);
  const voice = findVoice(locale);
  if (voice) {
    message.voice = voice;
    message.lang = voice.lang;
  }
  speechSynthesis.cancel();
  speechSynthesis.speak(message);
}
