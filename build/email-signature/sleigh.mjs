/* Santa's sleigh and two leaping reindeer, flying right. One-colour
   silhouette drawn by hand for the WHT Christmas banner. */
export const SLEIGH_W = 210, SLEIGH_H = 66;

/* A reindeer facing right, origin at the middle of its body. Front legs
   tucked, hind legs stretched back: the classic flying leap. */
const reindeer = (dx, dy) => `
  <g transform="translate(${dx} ${dy})">
    <path d="M-14 0 C-14 -6 -6 -8 4 -7 C10 -7 14 -5 15 -1 C14 4 6 6 -4 6 C-10 6 -14 4 -14 0 Z"/>
    <path d="M10 -5 C13 -10 15 -15 18 -18 L22 -17 C26 -16 29 -15 30 -13 C29 -11 25 -11 22 -11 C19 -8 17 -3 14 1 Z"/>
    <path d="M-13 -2 L-18 -6 L-15 1 Z"/>
    <path d="M17 -17 L15 -21 L19 -19 Z"/>
    <g fill="none" stroke-linecap="round" stroke-linejoin="round">
      <path stroke-width="1.7" d="M19 -18 C18 -23 16 -26 12 -28 M17 -23 L12 -22 M15 -26 L14 -30"/>
      <path stroke-width="1.7" d="M21 -18 C22 -24 24 -27 28 -29 M23 -23 L27 -21 M25 -26 L27 -31"/>
      <path stroke-width="2.3" d="M10 3 L16 7 L13 12 M7 4 L12 9 L9 13"/>
      <path stroke-width="2.3" d="M-10 3 L-20 7 L-26 7 M-12 2 L-22 4 L-28 3"/>
    </g>
  </g>`;

export function sleighSvg(colour, pxWidth) {
    const pxHeight = Math.round(pxWidth * SLEIGH_H / SLEIGH_W);
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${SLEIGH_W} ${SLEIGH_H}" width="${pxWidth}" height="${pxHeight}">
<g fill="${colour}" stroke="${colour}" stroke-width="0">
  <!-- reins from Santa's hands to both reindeer -->
  <path d="M77 25 Q100 36 124 33 M134 30 Q150 26 166 25" fill="none" stroke-width="1.2"/>
  ${reindeer(132, 36)}
  ${reindeer(176, 26)}
  <!-- sack behind Santa, tied at the top -->
  <path d="M24 41 C19 32 22 22 32 20 C41 19 45 27 44 41 Z"/>
  <path d="M29 21 L32 14 L35 21 Z"/>
  <!-- Santa: seated body, head, beard, hat trailing back, arm to the reins -->
  <path d="M44 41 C42 31 44 23 52 21 C60 20 66 25 66 33 L66 41 Z"/>
  <circle cx="57" cy="15" r="5.5"/>
  <path d="M52 16 Q57 26 63 16 Z"/>
  <path d="M51 13 Q56 5 63 11 L61 12 Q53 9 46 15 Z"/>
  <circle cx="45" cy="16" r="2.4"/>
  <path d="M62 27 L77 24" fill="none" stroke-width="3.6" stroke-linecap="round"/>
  <!-- sleigh: scrolled back, low seat, raised front lip -->
  <path d="M20 50 C14 50 10 44 12 36 C14 26 18 18 26 18 C32 18 34 24 30 28 C27 31 26 34 28 40 L78 40 C86 40 92 36 96 30 C98 27 103 28 102 32 C100 44 92 50 80 50 Z"/>
  <!-- runner with a curled tip, and its struts -->
  <path d="M8 60 L88 60 C100 60 106 54 104 46 C103 42 98 42 98 46" fill="none" stroke-width="2.8" stroke-linecap="round"/>
  <path d="M30 60 L31 50 M72 60 L71 50" fill="none" stroke-width="2.4" stroke-linecap="round"/>
</g>
</svg>`;
}
