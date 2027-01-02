export function SkinPaint() {
  return (
    <>
      <linearGradient id="skin" x2="1">
        <stop stopColor="#a8683f" />
        <stop offset=".45" stopColor="#d79a6b" />
        <stop offset="1" stopColor="#b87849" />
      </linearGradient>
      <linearGradient id="nail" x2="0" y2="1">
        <stop stopColor="#fbe3d3" />
        <stop offset="1" stopColor="#e3a98a" />
      </linearGradient>
    </>
  );
}

/** A fingertip seen from above. The point 0,0 is where it touches. */
export function Finger() {
  return (
    <g>
      <path d="M-25 26C-27-6-16-15 0-15S27-6 25 26C23 74 31 120 36 210H-36C-31 120-23 74-25 26z" fill="#000" opacity=".3" transform="translate(7 8)" />
      <path d="M-25 26C-27-6-16-15 0-15S27-6 25 26C23 74 31 120 36 210H-36C-31 120-23 74-25 26z" fill="url(#skin)" />
      <path d="M-25 26C-27-6-16-15 0-15-12-9-17 6-16 28-14 74-22 130-25 210H-36C-31 120-23 74-25 26z" fill="#6b3a1e" opacity=".3" />
      <path d="M14-6C20 4 18 24 17 40 15 80 22 130 26 210" fill="none" stroke="#ffe0bd" strokeWidth="5" opacity=".35" strokeLinecap="round" />
      <path d="M-15 22C-16-1-10-9 0-9S16-1 15 22C14 31 8 34 0 34S-14 31-15 22z" fill="url(#nail)" stroke="#9a5f3c" strokeWidth=".9" />
      <path d="M-13 23C-10 15 10 15 13 23 11 30 7 33 0 33S-11 30-13 23z" fill="#fff" opacity=".32" />
      <path d="M-8-1Q-2-6 5-4" fill="none" stroke="#fff" strokeWidth="2.6" strokeLinecap="round" opacity=".8" />
      <path d="M-17 37Q0 46 17 37" fill="none" stroke="#8a5132" strokeWidth="1.2" />
      <path d="M-20 82Q0 74 20 82M-21 88Q0 81 21 88M-20 94Q0 89 20 94M-13 78Q0 72 13 78M-12 99Q0 95 12 99" fill="none" stroke="#7c4526" strokeWidth="1.3" opacity=".75" strokeLinecap="round" />
    </g>
  );
}
