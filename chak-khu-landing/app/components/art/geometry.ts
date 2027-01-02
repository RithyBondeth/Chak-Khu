/** Small drawing helpers. Every number is fixed, so the server and browser draw the same picture. */

export const n = (value: number) => Number(value.toFixed(1));

/** A repeatable stand-in for Math.random. */
export function seeded(seed: number) {
  let state = seed;
  return () => {
    state = (state * 16807) % 2147483647;
    return state / 2147483647;
  };
}

export const range = (count: number) => Array.from({ length: count }, (_, index) => index);

export function polar(angle: number, radius: number, x = 0, y = 0) {
  return `${n(x + Math.cos(angle) * radius)} ${n(y + Math.sin(angle) * radius)}`;
}

/** Interlaced curves around a circle, like the lathe work on banknotes. */
export function rosette(x: number, y: number, radius: number, depth: number, petals: number, curves = 8) {
  const points = petals * 8;
  return range(curves)
    .map((curve) => {
      const shift = (curve / curves) * Math.PI * 2;
      const line = range(points).map((point) => {
        const angle = (point / points) * Math.PI * 2;
        const wave = Math.sin(petals * angle + shift) * depth;
        return polar(angle, radius + wave, x, y);
      });
      return `M${line.join("L")}Z`;
    })
    .join("");
}

/** Interlaced waves along a straight band. */
export function lattice(x: number, y: number, width: number, depth: number, waves: number, curves = 5) {
  const points = waves * 8;
  return range(curves)
    .map((curve) => {
      const shift = (curve / curves) * Math.PI * 2;
      const line = range(points + 1).map((point) => {
        const t = point / points;
        return `${n(x + t * width)} ${n(y + Math.sin(t * waves * Math.PI * 2 + shift) * depth)}`;
      });
      return `M${line.join("L")}`;
    })
    .join("");
}
