/* Shared kit: line icons, motion helpers, notification cards. */
const $ = (s, r = document) => r.querySelector(s), $$ = (s, r = document) => [...r.querySelectorAll(s)];
const still = matchMedia('(prefers-reduced-motion: reduce)');

/* ---- line icons on a 24 px grid (the QML demo uses the same paths) ---- */
const ICON = {
  tau: 'M4.5 8.2C5.4 6.4 6.6 6 8.4 6H19.5M12.4 6v8.8c0 2.4 1.2 3.5 3.6 3',
  wifi: 'M3 9.6a13 13 0 0 1 18 0M6.2 13.1a8.4 8.4 0 0 1 11.6 0M9.3 16.5a4 4 0 0 1 5.4 0M12 19.6h.01',
  vol: 'M4 10v4h3l5 4V6L7 10zM15.5 9.5a3.6 3.6 0 0 1 0 5M18 7a7 7 0 0 1 0 10',
  mute: 'M4 10v4h3l5 4V6L7 10zM16 10l4.5 4.5M20.5 10L16 14.5',
  bt: 'M7 8l10 8-5 4.5v-17L17 8 7 16',
  moon: 'M19.6 14.2A8 8 0 1 1 9.8 4.4a6.4 6.4 0 0 0 9.8 9.8z',
  eye: 'M2.8 12C5 8 8.3 6 12 6s7 2 9.2 6c-2.2 4-5.5 6-9.2 6s-7-2-9.2-6zM12 9.2a2.8 2.8 0 1 0 0 5.6 2.8 2.8 0 0 0 0-5.6z',
  bolt: 'M13 3L5.5 13.5H11L10 21l8.2-11h-6z',
  bat: 'M5 7.5h11.5a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2zM21.5 10.8v2.4M6.6 10.8v2.4M10 10.8v2.4',
  lock: 'M7 10.5h10a2 2 0 0 1 2 2V18a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-5.5a2 2 0 0 1 2-2zM8 10.5V8a4 4 0 0 1 8 0v2.5M12 14.4v1.8',
  power: 'M12 3.5v8M7 6.5a8 8 0 1 0 10 0',
  reboot: 'M19.7 13.2A7.8 7.8 0 1 1 17.4 6.6L20 9.2M20 4.6v4.6h-4.6',
  term: 'M5 5h14a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2zM7 9.5l3 2.5-3 2.5M12.5 15H16',
  folder: 'M3 8V7a2 2 0 0 1 2-2h4l2.5 2.5H19a2 2 0 0 1 2 2V17a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z',
  globe: 'M12 3.5a8.5 8.5 0 1 0 0 17 8.5 8.5 0 0 0 0-17zM3.5 12h17M12 3.5c4.6 5 4.6 12 0 17M12 3.5c-4.6 5-4.6 12 0 17',
  music: 'M9 17.5V6l10-2v11.5M9 17.5a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0zM19 15.5a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0z',
  mail: 'M5 5.5h14a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-9a2 2 0 0 1 2-2zM3.6 7.4l8.4 6 8.4-6',
  play: 'M8 5.5v13l10.5-6.5z',
  pause: 'M8.5 6v12M15.5 6v12',
  next: 'M6 6v12l9-6zM18.5 6v12',
  prev: 'M18 6v12l-9-6zM5.5 6v12',
  timer: 'M12 6.5a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM12 10v3.5l2.2 1.4M9.5 3.5h5',
  sun: 'M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 3v1.5M12 19.5V21M3 12h1.5M19.5 12H21M5.6 5.6l1 1M17.4 17.4l1 1M5.6 18.4l1-1M17.4 6.6l1-1',
  find: 'M11 4.5a6.5 6.5 0 1 0 0 13 6.5 6.5 0 0 0 0-13zM15.8 15.8L20 20',
  warn: 'M12 4l9 15.5H3zM12 10v4M12 16.8h.01',
  sync: 'M4.8 11a7.4 7.4 0 0 1 12.7-4L20 9.5M20 5v4.5h-4.5M19.2 13a7.4 7.4 0 0 1-12.7 4L4 14.5M4 19v-4.5h4.5',
  chip: 'M8.5 6.5h7a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2h-7a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2zM9.5 3.5v3M14.5 3.5v3M9.5 17.5v3M14.5 17.5v3M3.5 9.5h3M3.5 14.5h3M17.5 9.5h3M17.5 14.5h3M11 11h2v2h-2z',
  box: 'M12 3.5l8 4.3v8.4l-8 4.3-8-4.3V7.8zM4 7.8l8 4.4 8-4.4M12 12.2v8.3'
};
const ico = n => `<svg class="ico" viewBox="0 0 24 24" aria-hidden="true"><path d="${ICON[n]}"/></svg>`;

/* ---- motion 1: block assembly. A panel lands as four slabs that jump out of step ---- */
const SLABS = [[.3, 0, .12, 0], [.7, .34, .5, .16], [1, .7, 1, .52], [1, 1, 1, .84], [1, 1, 1, 1]];
function slabPoly(edge, v) {
  const far = 24, lead = k => k >= 1 ? `calc(100% + ${far}px)` : `${k * 100}%`, inv = k => k >= 1 ? `-${far}px` : `${(1 - k) * 100}%`;
  const y = i => i === 0 ? `-${far}px` : i === 4 ? `calc(100% + ${far}px)` : `${i * 25}%`, pts = [];
  const o = edge === 'L' || edge === 'T' ? `-${far}px` : `calc(100% + ${far}px)`, f = edge === 'L' || edge === 'T' ? lead : inv;
  pts.push([o, y(0)]); v.forEach((k, i) => pts.push([f(k), y(i)], [f(k), y(i + 1)])); pts.push([o, y(4)]);
  return `polygon(${pts.map(p => (edge === 'L' || edge === 'R' ? p : [p[1], p[0]]).join(' ')).join(',')})`;
}
function assemble(el, edge, out = false, ms = 230) {
  if (still.matches || !el.animate) return Promise.resolve();
  const f = out ? [...SLABS].reverse().slice(1) : SLABS;
  const kf = f.map((v, i) => ({ clipPath: slabPoly(edge, v), offset: i / f.length, easing: 'step-end' }));
  kf.push({ clipPath: slabPoly(edge, out ? [0, 0, 0, 0] : [1, 1, 1, 1]), offset: 1 });
  return el.animate(kf, { duration: out ? ms * .65 : ms }).finished.catch(() => {});
}

/* ---- motion 2: decode. Titles only, never body text ---- */
const GL = '▚▞▌▐█▀▄/\\+×=<>#01';
function decode(el, text = el.dataset.t || el.textContent, ms = 240) {
  el.dataset.t = text;
  if (still.matches) { el.textContent = text; return; }
  const t0 = performance.now(), id = el._dc = (el._dc || 0) + 1;
  (function f(t) {
    if (el._dc !== id) return;
    const k = Math.min(1, (t - t0) / ms), n = Math.floor(k * text.length);
    el.textContent = text.slice(0, n) + [...text.slice(n, n + 5)].map(c => c === ' ' ? ' ' : GL[Math.random() * GL.length | 0]).join('') + '\u00a0'.repeat(0);
    k < 1 ? requestAnimationFrame(f) : el.textContent = text;
  })(t0);
}

/* ---- pieces ---- */
const pips = n => `<span class="pips" aria-hidden="true">${[0, 1, 2, 3].map(i => `<i class="${i < n ? 'on' : ''}"></i>`).join('')}</span>`;
const level = (v, mut) => { const lit = Math.round(v / 5); return `<div class="lvl${mut ? ' mut' : ''}">${Array.from({ length: 20 }, (_, i) => `<i class="${i < lit - 1 ? 'on' : i === lit - 1 ? 'hd' : ''}"></i>`).join('')}</div>`; };
const dots = n => `<span class="dots" aria-hidden="true">${"<i></i>".repeat(Math.min(4, n))}</span>`;
const WALL = { oil: 'wall-oil.jpg', anime: 'wall-anime.jpg' };
const NOTE = {
  low: { k: 'low', ic: 'sync', app: 'Syncthing', lv: 1, t: 'Vault is in sync', b: '14 files updated from the phone.' },
  normal: { k: '', ic: 'mail', app: 'Thunderbird', lv: 2, t: 'Lab 4 grades are out', b: 'Course mail, 2 attachments.', a: ['Open', 'Mark read'] },
  done: { k: 'done', ic: 'box', app: 'Pacman', lv: 2, t: 'Updating 38 packages', b: 'Installing qt6-declarative', prog: 13 },
  crit: { k: 'crit', ic: 'bat', app: 'Battery', lv: 4, t: '7% left, about 11 minutes', b: 'Stays here until you act on it.', a: ['Power saver', 'Dismiss'] }
};
const noteHTML = (n, out = 0) => `<article class="note ${n.k}"><header>${ico(n.ic)}<b>${n.app}</b><time>${n.when || 'now'}</time>${pips(n.lv)}</header>${
  n.k === 'crit' ? '' : `<div class="seg">${Array.from({ length: 16 }, (_, i) => `<i class="${i >= 16 - out ? 'out' : ''}"></i>`).join('')}</div>`
  }<div class="bd"><span class="tile">${ico(n.ic)}</span><h4>${n.t}</h4><p>${n.b}</p>${
  n.prog ? `<div class="prog">${Array.from({ length: 20 }, (_, i) => `<i class="${i < n.prog ? 'on' : ''}"></i>`).join('')}</div>` : ''}${
  n.a ? `<div class="acts">${n.a.map((a, i) => `<button class="btn ${i ? 'line' : ''}">${a}</button>`).join('')}</div>` : ''}</div></article>`;

