import { art } from "./dom";

// One drawing per group of machines, 64 by 64 with its foot on the line y = 60, in the brand's flat inks.
const LANDMARKS: Record<string, string> = {
  // Lighthouse: the way in and out.
  app: `<path fill="#05202b" d="M20 60h24v-4H20z"/><path fill="#fff" d="M24 56h16l-3-32H27z"/><path fill="#ff6b4a" d="m25.4 41 .8-8h11.6l.8 8zM24.4 51l.6-5h14l.6 5z"/><path fill="#05202b" d="M24 24h16v-3H24z"/><path fill="#ffbf3c" d="M27 21h10v-7H27z"/><path fill="#ff6b4a" d="M25 14h14l-7-7z"/><path fill="#05202b" d="M31 14h2v7h-2z"/>`,
  // Grand hotel: what the money is for.
  economy: `<path fill="#ff6b4a" d="M8 34h48l-7-10H15z"/><path fill="#b8351a" d="M26 24h12v-7l-6-6-6 6z"/><path fill="#fff" d="M10 34h44v26H10z"/><path fill="#0b3a4c" d="M14 38h5v7h-5zm8 0h5v7h-5zm15 0h5v7h-5zm8 0h5v7h-5zM14 49h5v7h-5zm8 0h5v7h-5zm15 0h5v7h-5zm8 0h5v7h-5zm-16 0h6v11h-6zm0-11h6v7h-6z"/><path fill="#ffbf3c" d="M31 2h1.6v9H31z"/><path fill="#ffbf3c" d="M32.600 2h8l-2 2.500 2 2.500h-8z"/>`,
  // Bandstand: pictures, sound and dates.
  media: `<path fill="#05202b" d="M8 60h48v-5H8z"/><path fill="#fff" d="M13 32h3v23h-3zm35 0h3v23h-3zM24 32h3v23h-3zm13 0h3v23h-3z"/><path fill="#ff6b4a" d="M32 10 6 32h52z"/><path fill="#fff" d="M32 10 17 32h9zM32 10l6 22h9z"/><path fill="#05202b" d="M31 3h2v8h-2z"/><path fill="#ffbf3c" d="M33 3h8l-2 2.500 2 2.500h-8z"/><path fill="#0b3a4c" d="M31 40h2v10h-2zM33 40h5v3h-5z"/><circle cx="30" cy="50" r="3" fill="#0b3a4c"/>`,
  // Radio mast: two players, one island.
  network: `<path fill="none" stroke="#05202b" stroke-width="3" stroke-linejoin="round" d="M22 60 32 16l10 44M25 47h14M28 34h8M25 47l11-13M39 47 28 34"/><circle cx="32" cy="14" r="4" fill="#ff6b4a"/><path fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" d="M23 6a13 13 0 0 0 0 16M41 6a13 13 0 0 1 0 16M16 1a21 21 0 0 0 0 26M48 1a21 21 0 0 1 0 26"/>`,
  // Crane: building sites and everything that moves.
  objects: `<path fill="#05202b" d="M14 60h20v-4H14z"/><path fill="#ffbf3c" d="M21 56h6V14h-6z"/><path fill="none" stroke="#05202b" stroke-width="1.600" d="m21 54 6-8-6-8 6-8-6-8"/><path fill="#ffbf3c" d="M8 14h50v5H8z"/><path fill="#05202b" d="M8 19h10v7H8z"/><path fill="none" stroke="#05202b" stroke-width="1.600" d="M24 5 9 14M24 5l33 9M24 14V5M50 19v18"/><path fill="#ff6b4a" d="M43 37h14v11H43z"/><path fill="#fff" d="M43 41h14v3H43z"/>`,
  // Warehouse on the quay: files and stores.
  storage: `<path fill="#ff6b4a" d="M6 34q26-22 52 0v4H6z"/><path fill="#fff" d="M8 38h48v22H8z"/><path fill="#05202b" d="M8 58h48v2H8z"/><path fill="#0b3a4c" d="M24 43h16v17H24z"/><path fill="#fff1d2" d="M31.200 43h1.600v17h-1.600z"/><path fill="#d9a066" d="M44 48h12v12H44z"/><path fill="none" stroke="#05202b" stroke-width="1.600" d="M44 48h12v12H44zM44 48l12 12"/><circle cx="32" cy="30" r="3.500" fill="#05202b"/>`,
  // Signpost: menus and hints.
  ui: `<path fill="#05202b" d="M30 60h4V8h-4z"/><path fill="#ffbf3c" d="M14 12h32l8 6-8 6H14z"/><path fill="#fff" d="M50 28H18l-8 6 8 6h32z"/><path fill="#ff6b4a" d="M16 44h28l7 5-7 5H16z"/>`,
  // Peak and palms: the land itself.
  world: `<path fill="#0a6e74" d="M2 60 26 14l8 12 6-7 22 41z"/><path fill="#fff" d="m26 14-6.500 12.500 5 3 3-3.500 3.500 3 3-3z"/><path fill="#58b878" d="M2 60q14-14 28-6t32-4v10z"/><path fill="none" stroke="#05202b" stroke-width="2.400" stroke-linecap="round" d="M47 60q-1-12 2-20"/><path fill="#05202b" d="M49 41q-9-5-14 2 7-1 14-2zm0 0q-6-9-12-7 7 2 12 7zm0 0q3-9 11-7-6 2-11 7zm0 0q9-3 12 5-6-4-12-5z"/>`,
};

export const landmarkMarkup = (slice: string): string =>
  LANDMARKS[slice] ?? LANDMARKS.world;

export const landmark = (slice: string, cls = "landmark"): Element =>
  art(
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" aria-hidden="true">${landmarkMarkup(slice)}</svg>`,
    cls,
  );

// Small pictures of the machines the start page offers first, on the same grid.
const PICTURES: Record<string, string> = {
  "whale-actor": `<path fill="#05202b" d="M17 60q9-12 11-27-14 1-23-11 17-7 27 6 10-13 27-6-9 12-23 11 2 15 11 27z"/><path fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" d="M5 57q5-7 10-1M50 57q5-7 10-1"/>`,
  "plane-landing": `<path fill="#ff6b4a" d="M6 16h9l9 15H10z"/><path fill="#fff" d="M8 30h38q12 1 13 7 0 5-8 5H16q-6-3-8-12z"/><path fill="#0b3a4c" d="M46 31q6 1 9 4h-9zM20 34h3v3h-3zm7 0h3v3h-3zm7 0h3v3h-3z"/><path fill="#05202b" d="M26 39h12L25 52h-7z"/><g fill="#fff" stroke="#05202b" stroke-width="1.500"><circle cx="38" cy="55" r="4.500"/><circle cx="47" cy="52" r="6"/><circle cx="55" cy="56" r="3.500"/></g>`,
  "auction-hammer": `<path fill="#05202b" d="M8 60h32v-6H8z"/><path fill="#05202b" d="m33 30 4-4 23 23-5 5z"/><path fill="#ff6b4a" d="M10 26 28 8l14 14-18 18z"/><path fill="#05202b" d="m7 25 5-5 17 17-5 5zM25 7l5-5 17 17-5 5z"/>`,
  "sabotage-window": `<circle cx="29" cy="40" r="20" fill="#05202b"/><path fill="#05202b" d="m37 18 10 9-5 6-11-9z"/><path fill="none" stroke="#05202b" stroke-width="3" d="M43 23q6-10 11-5"/><path fill="#ffbf3c" stroke="#05202b" stroke-width="1.200" d="m55 5 2 6 6-2-4 5 5 4-6 1 1 6-5-4-4 4v-6l-6-2 6-3-2-6 5 3z"/><path fill="none" stroke="#fff" stroke-width="3.500" stroke-linecap="round" d="M17 38q2-9 11-11"/>`,
  "island-disaster": `<path fill="#14609e" d="M2 60C2 26 26 8 48 16c8 3 12 9 12 14-5-6-14-7-18-1-5 7 0 17 20 17v14z"/><path fill="none" stroke="#fff" stroke-width="4" stroke-linecap="round" d="M60 30c-5-6-14-7-18-1-5 7 0 17 18 17M12 52c1-14 8-24 18-28M24 54c0-7 2-12 5-16"/>`,
  "ui-main-shortcuts": `<path fill="#05202b" d="M8 22h48v38H8z"/><path fill="#fff" d="M8 18h48v34H8z"/><path fill="none" stroke="#05202b" stroke-width="2.500" d="M8 18h48v34H8z"/><circle cx="32" cy="35" r="12" fill="#ffbf3c" stroke="#05202b" stroke-width="2.500"/><path fill="#05202b" d="M30.500 28h3v14h-3z"/>`,
  "company-loan": `<g fill="#ffbf3c" stroke="#05202b" stroke-width="2.200"><path d="M6 49h26v10H6zM8 39h26v10H8zM5 29h26v10H5zM36 49h23v10H36zM34 39h23v10H34z"/><circle cx="46" cy="22" r="13"/></g><path fill="#05202b" d="M44.500 15h3v14h-3zM12 29h2v10h-2zm7 0h2v10h-2zM15 39h2v10h-2zm7 0h2v10h-2zM12 49h2v10h-2zm8 0h2v10h-2zM42 39h2v10h-2zm7 0h2v10h-2zM43 49h2v10h-2zm7 0h2v10h-2z"/>`,
  "lan-peer": `<path fill="#05202b" d="M3 14h26v20H3zm32 0h26v20H35z"/><path fill="#ffbf3c" d="M6 17h20v14H6z"/><path fill="#ff6b4a" d="M38 17h20v14H38z"/><path fill="#05202b" d="M13 34h6v5h-6zm32 0h6v5h-6zM8 39h16v3H8zm32 0h16v3H40z"/><path fill="none" stroke="#fff" stroke-width="3" stroke-dasharray="4 4" d="M16 43v11h32V43"/>`,
  "app-end-menu": `<path fill="none" stroke="#05202b" stroke-width="4" d="M23 24v-9h18v9"/><path fill="#ff6b4a" d="M6 22h52v36H6z"/><path fill="#05202b" d="M15 22h5v36h-5zm29 0h5v36h-5zM6 56h52v4H6z"/><path fill="#fff1d2" d="m27 34 12-3 3 11-12 3z"/>`,
};

export const picture = (machine: string, group: string): Element =>
  art(
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" aria-hidden="true">${PICTURES[machine] ?? landmarkMarkup(group)}</svg>`,
  );

// The sailboat that shows where you are, with its keel at 0,0.
export const BOAT = `<path d="M-17,-9 H17 L11,0 H-11 Z" fill="#05202b"/><path d="M1.5,-12 V-39 L19,-12 Z" fill="#ff6b4a" stroke="#05202b" stroke-width="1.6" stroke-linejoin="round"/><path d="M-2,-12 V-32 L-13,-12 Z" fill="#fff" stroke="#05202b" stroke-width="1.6" stroke-linejoin="round"/>`;
