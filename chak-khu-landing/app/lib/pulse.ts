export interface Pulse {
  start: number;
  length: number;
}

/** Turns alternating wait and buzz times into a list of buzzes. */
export function toPulses(timings: number[]): Pulse[] {
  const pulses: Pulse[] = [];
  let time = 0;
  timings.forEach((length, index) => {
    if (index % 2 === 1) pulses.push({ start: time, length });
    time += length;
  });
  return pulses;
}

let audio: AudioContext | null = null;

/** Vibrates where the browser can, and hums so that other visitors can follow. */
export function playPattern(timings: number[]) {
  navigator.vibrate?.(timings);
  if (typeof AudioContext === "undefined") return;
  audio ??= new AudioContext();
  void audio.resume();
  const begin = audio.currentTime + 0.05;
  for (const { start, length } of toPulses(timings)) {
    const tone = audio.createOscillator();
    const volume = audio.createGain();
    const from = begin + start / 1000;
    const to = from + length / 1000;
    tone.type = "triangle";
    tone.frequency.value = 150;
    volume.gain.setValueAtTime(0, from);
    volume.gain.linearRampToValueAtTime(0.35, from + 0.008);
    volume.gain.setValueAtTime(0.35, to - 0.008);
    volume.gain.linearRampToValueAtTime(0, to);
    tone.connect(volume).connect(audio.destination);
    tone.start(from);
    tone.stop(to);
  }
}
