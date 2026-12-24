{
const TERM = { bg: '#0e0e11', fg: '#e6e6ea', c: ['#7e7e8c', '#ff3b62', '#1fdd8a', '#ffb020', '#5b8cff', '#c77dff', '#35d6e8', '#c9c9d1', '#9090a0', '#ff8da3', '#86f2c2', '#ffd47d', '#a3bdff', '#e2bcff', '#9beef7', '#ffffff'] };
const lum = h => { const v = [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255).map(x => x <= .03928 ? x / 12.92 : ((x + .055) / 1.055) ** 2.4); return .2126 * v[0] + .7152 * v[1] + .0722 * v[2]; };
const con = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + .05) / (y + .05); };

/* ================= desktop ================= */
const now = new Date(), two = n => String(n).padStart(2, '0'), HH = two(now.getHours()), MM = two(now.getMinutes());
const MON = now.toLocaleDateString('en', { month: 'long' }), DAY = now.toLocaleDateString('en', { weekday: 'long' });
const loads = Array.from({ length: 34 }, (_, i) => 1 + Math.round(2 + 2 * Math.sin(i / 3) + Math.random() * 2));
const codeHTML = a => a.map(v => `<i class="${v > 6 ? 'hot' : ''}" style="height:${v}px"></i>`).join('');
const calendar = () => {
  const f = new Date(now.getFullYear(), now.getMonth(), 1), off = (f.getDay() + 6) % 7, n = new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate(), td = now.getDate(); let s = 'Mo Tu We Th Fr Sa Su'.split(' ').map(d => `<span class="h">${d}</span>`).join('');
  for (let i = 0; i < Math.ceil((off + n) / 7) * 7; i++) { const d = i - off + 1; s += d < 1 || d > n ? '<span class="x"></span>' : `<span class="${d === td ? 'now' : d < td ? 'p' : ''}">${d}</span>`; } return s;
};
const prompt = d => `<span class="cl">▌</span><span class="cw">${d}</span> <span class="cm">main</span> <span class="cy">±3</span>\n<span class="cl">❯</span> `;
const T1 = `${prompt('~/dots')}<span class="cg">git</span> diff --stat
 quickshell/Theme.qml         <span class="cm">|</span> 24 <span class="cg">+++++++++++++++</span><span class="cr">---------</span>
 quickshell/Notifications.qml <span class="cm">|</span> 41 <span class="cg">++++++++++++++++++++++</span><span class="cr">------</span>
 kitty/kitty.conf             <span class="cm">|</span> 16 <span class="cg">++++++++</span><span class="cr">--------</span>
 3 files changed, 50 insertions(+), 31 deletions(-)

${prompt('~/dots')}<span class="cg">ls</span> -l quickshell
<span class="cm">drwxr-xr-x</span> tomas  <span class="cb">assets</span>/
<span class="cm">-rw-r--r--</span> tomas  Bar.qml            <span class="cm">5.1k</span>
<span class="cm">-rw-r--r--</span> tomas  Notifications.qml  <span class="cm">9.8k</span>
<span class="cm">lrwxrwxrwx</span> tomas  <span class="cc">Theme.qml</span> <span class="cm">-></span> ../theme/tau.qml
<span class="cm">-rwxr-xr-x</span> tomas  <span class="cg">reload.sh</span>          <span class="cm"> 212</span>

${prompt('~/dots')}<span id="typed"></span><span class="cur-b"></span>`;
const ED = `<span class="cm"> 1</span>  <span class="cp">pragma</span> Singleton
<span class="cm"> 2</span>  <span class="cp">import</span> QtQuick
<span class="cm"> 3</span>
<span class="cm"> 4</span>  <span class="cm">// Floating panels</span>
<span class="cm"> 5</span>  <span class="cc">Singleton</span> {
<span class="cm"> 6</span>    <span class="cp">readonly property</span> <span class="cc">color</span> <span class="b2">bg</span>:    <span class="cg">"#101014"</span>
<span class="cm"> 7</span>    <span class="cp">readonly property</span> <span class="cc">color</span> <span class="b2">focus</span>: <span class="cg">"#c0fe04"</span>
<span class="cm"> 8</span>    <span class="cp">readonly property</span> <span class="cc">color</span> <span class="b2">crit</span>:  <span class="cg">"#f30041"</span>
<span class="cm"> 9</span>
<span class="cw">10</span>    <span class="cp">readonly property</span> <span class="cc">int</span>   <span class="b2">gap</span>:   <span class="cy">10</span><span class="cur-b"></span>
<span class="cm">11</span>    <span class="cp">readonly property</span> <span class="cc">int</span>   <span class="b2">round</span>: <span class="cy">10</span>
<span class="cm">12</span>    <span class="cp">readonly property</span> <span class="cc">int</span>   <span class="b2">snap</span>:  <span class="cy">230</span>  <span class="cm">// ms</span>
<span class="cm">13</span>
<span class="cm">14</span>    <span class="cp">function</span> <span class="cb">tier</span>(n) {
<span class="cm">15</span>      <span class="cp">if</span> (n.urgency === <span class="cc">Urgency</span>.Critical) <span class="cp">return</span> crit;
<span class="cm">16</span>      <span class="cp">return</span> n.urgency === <span class="cc">Urgency</span>.Low ? blue : bone;
<span class="cm">17</span>    }
<span class="cm">18</span>  }`;
const T2 = `${prompt('~/src/nav')}<span class="cg">cargo</span> test
<span class="cg">   Compiling</span> nav v0.3.1
<span class="cy">warning</span>: unused variable: \`eps\`
  <span class="cb">--></span> src/route.rs:41:9
test route::empty ........ <span class="cg">ok</span>
test route::loops ........ <span class="cg">ok</span>
test route::cost ......... <span class="cr">FAILED</span>

test result: <span class="cr">FAILED</span>. 11 passed; 1 failed

${prompt('~/src/nav')}`;
const bars = (l, v, c) => `<span class="cm">${l}</span> <span class="${c}">${'█'.repeat(Math.round(v / 5))}</span><span style="color:#33333b">${'█'.repeat(20 - Math.round(v / 5))}</span> ${String(v).padStart(3)}%\n`;
const files = [['folder', 'assets', '4 items'], ['term', 'Bar.qml', '5.1k'], ['term', 'Launcher.qml', '12k'], ['term', 'Notifications.qml', '9.8k'], ['term', 'Osd.qml', '4.4k'], ['term', 'Theme.qml', '4.9k'], ['term', 'Workspaces.qml', '9.0k']];

$('#stage').innerHTML = `<div class="wall"><img class="wp" src="${WALL.anime}" alt=""></div>
<div class="spaces">
  <div class="space cur" data-w="0"><div class="win foc" id="w-term" style="left:44px;top:196px;width:700px;height:470px"><pre>${T1}</pre></div></div>
  <div class="space" data-w="1"><div class="win foc" style="left:0;top:0;width:870px;height:880px"><pre>${ED}</pre><div class="stl"><span class="m">Normal</span><span>Theme.qml</span><span class="cy">+2 -1</span><span style="margin-left:auto" class="cm">10:38</span></div></div>
    <div class="win" style="left:880px;top:0;width:656px;height:435px"><pre>${T2}</pre></div>
    <div class="win" style="left:880px;top:445px;width:656px;height:435px"><pre>${bars('cpu 0', 34, 'cg')}${bars('cpu 1', 61, 'cg')}${bars('cpu 2', 18, 'cg')}${bars('cpu 3', 88, 'cy')}
${bars('mem  ', 47, 'cb')}${bars('swap ', 3, 'cb')}
<span class="cm">  pid  command        cpu   mem</span>
<span class="sel"> 4121  rustc          212%  1.4G </span>
 1873  firefox         18%  2.1G
  902  hyprland         4%  180M
  931  quickshell       1%  142M</pre></div></div>
  <div class="space" data-w="2"><div class="win foc" style="left:0;top:0;width:1536px;height:880px"><div class="fl"><div>${['home', 'dots', 'src', 'vault'].map((f, i) => `<div class="r ${i === 1 ? 'on' : ''}">${ico('folder')}<span>${f}</span></div>`).join('')}</div><div>${files.map((f, i) => `<div class="r ${i === 5 ? 'sel' : ''}">${ico(f[0])}<span class="${i ? '' : 'cb'}">${f[1]}</span><span style="margin-left:auto" class="${i === 5 ? '' : 'cm'}">${f[2]}</span></div>`).join('')}</div><div><pre style="padding:0 14px"><span class="cp">pragma</span> Singleton
<span class="cp">import</span> QtQuick

<span class="cc">Singleton</span> {
  <span class="b2">bg</span>: <span class="cg">"#101014"</span>
  <span class="b2">focus</span>: <span class="cg">"#c0fe04"</span>
  <span class="b2">crit</span>: <span class="cg">"#f30041"</span>
}</pre></div></div></div></div>
  <div class="space" data-w="3"></div><div class="space" data-w="4"></div>
</div>
<div class="tmr float">${ico('timer')}<span id="tmr">24:58</span></div>
<nav class="bar float" aria-label="Status bar"><button class="logo" id="b-ln" aria-label="Launcher">${ico('tau')}</button>
  <div class="ws" id="ws"></div><div class="code" id="code" title="CPU load, last minute">${codeHTML(loads)}</div>
  <button class="clk" id="b-cal" aria-label="Calendar and music">${HH}<br>${MM}<small>${two(now.getDate())}<br>${two(now.getMonth() + 1)}</small></button>
  <div class="tray" id="tray">${[['bt', '', 0], ['vol', '52', 52], ['wifi', '78', 78], ['bat', '86', 86]].map(t => `<button data-n="${t[0]}" aria-label="${t[0]} ${t[1]}" >${ico(t[0])}${t[1] ? `<span>${t[1]}</span>` : ''}</button>`).join('')}</div></nav>
<div class="osd" id="osd"><div class="body"><span class="i">${ico('vol')}</span><div class="l">${level(52)}</div><span class="n">52</span></div></div>
<div class="dock L" id="cal" style="top:300px"><div class="body" style="display:flex;gap:22px;"><div><div class="row" style="justify-content:space-between"><h4>${MON} ${now.getFullYear()}</h4></div><div class="cal">${calendar()}</div></div>
  <div class="med"><svg class="art" viewBox="0 0 210 150"><rect width="210" height="150" fill="#f30041"/><circle cx="138" cy="70" r="42" fill="#ffd9ec"/><path d="M0 118q46 -34 96 -10t114 -16v58H0z" fill="#8a0b3f"/><path d="M0 136q60 -26 116 -6t94 -8v28H0z" fill="#2b0530"/></svg><h4 style="margin-top:12px">The Wild One</h4><span class="cm">Shawn James</span>
  <div class="trk">${Array.from({ length: 42 }, (_, i) => `<i class="${i < 17 ? 'on' : i === 17 ? 'hd' : ''}"></i>`).join('')}</div><div class="row"><button class="btn line" aria-label="Previous">${ico('prev')}</button><button class="btn" id="pl" style="flex:1" aria-label="Pause">${ico('pause')}</button><button class="btn line" aria-label="Next">${ico('next')}</button></div></div></div></div>
<div class="dock L" id="ctlp" style="bottom:10px;width:360px"><div class="body"><h4 class="dc">Controls</h4><div class="ctl" style="margin:14px 0"></div><div style="display:grid;gap:8px"><div class="sld v">${ico('vol')}${level(52)}<b>52</b></div><div class="sld v">${ico('sun')}${level(70)}<b>70</b></div></div></div></div>
<div class="dock ln" id="ln"><div class="body"><div class="q">${ico('find')}<span id="q"></span><i></i></div><div id="its" style="margin-top:10px"></div><div class="hints"><span><i class="key">↵</i>Open</span><span><i class="key">↑↓</i>Move</span><span><i class="key">&gt;</i>Symbols</span><span style="margin-left:auto"><i class="key">Esc</i>Close</span></div></div></div>
<div class="nt" id="nt"><div class="ls" id="ls"></div></div>
<div class="scrim pw" id="pw"><div class="g">${[['moon', 'Sleep', 'S', 'Press'], ['lock', 'Lock', 'L', 'Press'], ['reboot', 'Reboot', 'R', 'Hold'], ['power', 'Power off', 'P', 'Hold']].map(p => `<button class="c ${p[3] === 'Hold' ? 'hd' : ''}" data-p="${p[2]}">${p[3] === 'Hold' ? '<i class="fill"></i>' : ''}${ico(p[0])}<span><b>${p[1]}<i class="key">${p[2]}</i></b><small style="display:block;margin-top:10px">${p[3] === 'Hold' ? 'Hold for 0.7 s' : 'One press'}</small></span></button>`).join('')}</div></div>
<div class="scrim lk" id="lk"><div class="wall"><img class="wp" src="${WALL.anime}" alt=""></div><div class="shade"></div><div class="big">${HH}<br>${MM}</div><div class="dt">${DAY}, ${now.getDate()} ${MON}</div><div class="pf" id="pf"></div><div class="ft">Type your password. Click to unlock.</div></div>`;

/* ---- workspaces ---- */
const S = $('#stage'), WN = [1, 3, 1, 0, 0];
let ws = 0;
const wsHTML = (cur, id) => `<i class="ind" style="top:${cur * 34 + 3}px;height:28px"></i>` + WN.map((n, i) => `<button class="cell ${i === cur ? 'on' : ''} ${n ? '' : 'empty'}" aria-label="Workspace ${i + 1}, ${n} windows">${n || i === cur ? i + 1 : '·'}${n ? dots(n) : ''}</button>`).join('');
$('#ws').innerHTML = wsHTML(0);
function dash(box, from, to, cell = 34) {
  const ind = $('.ind', box), a = from * cell + 3, b = to * cell + 3;
  ind.style.top = b + 'px'; ind.style.height = cell - 6 + 'px';
  if (still.matches || from === to) return;
  const dn = b > a, h = cell - 6;
  ind.animate(dn ? [{ top: a + 'px', height: h + 'px' }, { top: a + 'px', height: b - a + h + 'px', offset: .45 }, { top: b + 'px', height: h + 'px' }] : [{ top: a + 'px', height: h + 'px' }, { top: b + 'px', height: a - b + h + 'px', offset: .45 }, { top: b + 'px', height: h + 'px' }], { duration: 240, easing: 'cubic-bezier(.2,0,0,1)' });
  const g = document.createElement('i'); g.className = 'gh'; g.style.top = a + 'px'; box.append(g); setTimeout(() => g.remove(), 270);
}
function goWs(n) {
  if (n === ws) return; const old = ws, up = n > ws ? 1 : -1; ws = n;
  const sp = $$('.space', S), A = sp[old], B = sp[n];
  B.style.transition = 'none'; B.style.transform = `translateY(${up * 105}%)`; B.classList.add('cur'); B.offsetTop; B.style.transition = '';
  A.style.transform = `translateY(${-up * 105}%)`; B.style.transform = 'none'; setTimeout(() => { if (ws !== old) A.classList.remove('cur'); }, still.matches ? 0 : 250);
  $$('.cell', $('#ws')).forEach((c, i) => { c.classList.toggle('on', i === n); if (!WN[i]) c.firstChild.textContent = i === n ? i + 1 : '·'; });
  dash($('#ws'), old, n);
}

/* ---- docks ---- */
const EDGE = { cal: 'L', ctlp: 'L', ln: 'T', osd: 'T', nt: 'R' };
async function dock(id, on) {
  const e = $('#' + id); if (e.classList.contains('open') === on) return;
  if (on) { ['cal', 'ctlp', 'ln'].forEach(o => o !== id && EDGE[id] !== 'T' && id !== 'nt' && dock(o, false)); e.classList.add('open'); assemble(e, EDGE[id]); $$('h4,.dc', e).slice(0, 1).forEach(h => id !== 'nt' && decode(h)); }
  else { e._c = (e._c || 0) + 1; const c = e._c; await assemble(e, EDGE[id], true); if (c === e._c) e.classList.remove('open'); }
  if (id === 'cal') $('#b-cal').classList.toggle('on', on);
}
const isOpen = id => $('#' + id).classList.contains('open'), flip = id => dock(id, !isOpen(id));

/* ---- OSD ---- */
let vol = 52, osdT;
function setLevel(box, v, mut) { const o = $('.lvl', box), was = $$('.on,.hd', o).length; o.outerHTML = level(v, mut); const l = $$('.lvl i', box), lit = Math.round(v / 5); for (let i = was; i < lit; i++) l[i].classList.add('hit'); }
function setVol(v, show = true) {
  vol = Math.max(5, Math.min(100, v)); setLevel($('#osd .l'), vol); $('#osd .n').textContent = vol;
  const t = $('[data-n=vol]', S); $('span', t).textContent = vol;
  const c = $('#ctlp .v'); setLevel(c, vol); $('b', c).textContent = vol;
  if (show) { dock('osd', true); clearTimeout(osdT); osdT = setTimeout(() => dock('osd', false), 1500); }
}

/* ---- notifications ---- */
function push(kind) {
  const n = NOTE[kind], ls = $('#ls'), d = document.createElement('div'); d.innerHTML = noteHTML(n); const el = d.firstChild, first = !ls.children.length;
  while (ls.children.length > 2) ls.firstChild.remove();
  ls.append(el);
  if (first) { $('#nt')._c = ($('#nt')._c || 0) + 1; $('#nt').classList.add('open'); assemble($('#nt'), 'R'); } else assemble(el, 'R');
  decode($('h4', el));
  if (kind === 'crit' && !still.matches) el.animate([{ filter: 'none' }, { filter: 'invert(1)', offset: .25 }, { filter: 'none', offset: .5 }, { filter: 'invert(1)', offset: .75 }, { filter: 'none' }], { duration: 760, delay: 240, easing: 'step-end' });
  let left = 16, hov = false; el.onpointerenter = () => hov = true; el.onpointerleave = () => hov = false;
  const seg = $$('.seg i', el), iv = seg.length && setInterval(() => { if (!el.isConnected) return clearInterval(iv); if (hov) return; seg[--left]?.classList.add('out'); if (left <= 0) close(); }, 625);
  async function close() { clearInterval(iv); if (el._x) return; el._x = 1; if (ls.children.length < 2) { const N = $('#nt'), c = N._c; await assemble(N, 'R', true); if (c === N._c) N.classList.remove('open'); el.remove(); } else { await assemble(el, 'R', true); el.remove(); } }
  el._close = close; el.onclick = close;
}

/* ---- launcher ---- */
const APPS = [['globe', 'Firefox', 'Browser'], ['folder', 'Files', 'yazi'], ['chip', 'Firmware', 'fwupd'], ['term', 'kitty', 'Terminal'], ['music', 'Spotify', 'Music'], ['lock', 'Firewall', 'ufw'], ['mail', 'Thunderbird', 'Mail']];
function query(q) { $('#q').textContent = q; const r = APPS.filter(a => a[1].toLowerCase().includes(q)).slice(0, 4); $('#its').innerHTML = r.map((a, i) => `<div class="it ${i ? '' : 'on'}"><span class="ic">${ico(a[0])}</span><b>${a[1]}</b><em>${a[2]}</em></div>`).join(''); }
query('');
$('#its').onpointerover = e => { const it = e.target.closest('.it'); if (it) $$('.it', $('#its')).forEach(i => i.classList.toggle('on', i === it)); };
$('#its').onclick = () => dock('ln', false);
let typT; function typeQ(s, i = 0) { clearTimeout(typT); query(s.slice(0, i)); if (i < s.length) typT = setTimeout(() => typeQ(s, i + 1), 130); }
function openLn() { if (isOpen('ln')) return dock('ln', false); query(''); dock('ln', true); setTimeout(() => typeQ('fir'), 450); }

/* ---- controls shared by desktop and board ---- */
const TG = [['wifi', 'Eduroam', 1, '#d9d9de'], ['bt', 'Bluetooth', 0, '#42a8fc'], ['eye', 'Focus', 0, '#c02afc'], ['moon', 'Night light', 1, '#ff8a3c'], ['bolt', 'Power saver', 0, '#00f084'], ['sync', 'Sync', 1, '#d9d9de']];
$$('.ctl').forEach(c => { c.innerHTML = TG.map(t => `<button class="tg" aria-pressed="${!!t[2]}" style="--c:${t[3]}">${ico(t[0])}<span>${t[1]}</span></button>`).join(''); });
document.addEventListener('click', e => {
  const t = e.target.closest('.tg'); if (t) t.setAttribute('aria-pressed', t.getAttribute('aria-pressed') !== 'true');
  const l = e.target.closest('.lvl'); if (l && !l.closest('.osd')) { const r = l.getBoundingClientRect(), v = Math.max(5, Math.ceil((e.clientX - r.left) / r.width * 20) * 5), box = l.parentElement, sl = box.closest('.sld'); if (sl.classList.contains('v') && sl === $('#ctlp .v')) setVol(v, false); else { setLevel(box, v, l.classList.contains('mut')); const b = $('b', sl); if (b) b.textContent = v; } }
  const s = e.target.closest('.segm button'); if (s) $$('button', s.parentElement).forEach(b => b.setAttribute('aria-pressed', b === s));
});
function hold(b, set, done) { let raf, t0; const stop = () => { cancelAnimationFrame(raf); set(0); }; b.addEventListener('pointerdown', () => { t0 = performance.now(); (function f(t) { const k = Math.min(1, Math.max(0, (t - t0) / 700)); set(Math.floor(k * 10) * 10); k < 1 ? raf = requestAnimationFrame(f) : done(); })(t0); }); ['pointerup', 'pointerleave', 'pointercancel'].forEach(v => b.addEventListener(v, stop)); }

/* ---- scrims ---- */
const scrim = (id, on = !isOpen(id)) => { $('#' + id).classList.toggle('open', on); if (on && id === 'pw') $$('.pw .c').forEach((c, i) => still.matches || c.animate([{ clipPath: 'inset(100% 0 0 0)' }, { clipPath: 'inset(50% 0 0 0)', offset: .4 }, { clipPath: 'inset(0)' }], { duration: 160, delay: i * 35, easing: 'step-end', fill: 'backwards' })); if (on && id === 'lk') lockType(); };
$('#pw').onclick = e => { if (e.target.id === 'pw') scrim('pw', false); };
$$('.pw .c').forEach(c => c.classList.contains('hd') ? hold(c, h => $('.fill', c).style.setProperty('--h', h), () => setTimeout(() => scrim('pw', false), 160)) : c.onclick = () => { scrim('pw', false); if (c.dataset.p === 'L') scrim('lk', true); });
$('#lk').onclick = () => scrim('lk', false);
const KG = 'ｱｳｴｶｷｸｼｽﾀﾂﾃﾈﾊﾋﾎﾑﾒﾔﾗﾙﾜ0247+=*';
const slots = (n, m = 12) => Array.from({ length: m }, (_, i) => i < n ? `<span>${KG[Math.random() * KG.length | 0]}</span>` : '<span class="e">·</span>').join('');
let lkT; function lockType(i = 0) { clearTimeout(lkT); if (!isOpen('lk')) return; $('#pf').innerHTML = slots(i); if (i < 9) lkT = setTimeout(() => lockType(i + 1), 170); }

/* ---- wiring ---- */
$$('.cell', $('#ws')).forEach((c, i) => c.onclick = () => goWs(i));
$('#b-ln').onclick = openLn; $('#b-cal').onclick = () => flip('cal');
$$('#tray button').forEach(b => b.onclick = () => flip('ctlp'));
$('[data-n=vol]', S).addEventListener('wheel', e => { e.preventDefault(); setVol(vol + (e.deltaY < 0 ? 5 : -5)); }, { passive: false });
let playing = true; $('#pl').onclick = () => { playing = !playing; $('#pl').innerHTML = ico(playing ? 'pause' : 'play'); };
addEventListener('keydown', e => { if (e.key === 'Escape') { ['cal', 'ctlp', 'ln'].forEach(d => dock(d, false)); scrim('pw', false); scrim('lk', false); } });

/* ---- slow data: load barcode, timer ---- */
const boxes = () => $$('.code'); let tm = 1498;
setInterval(() => { loads.shift(); loads.push(1 + Math.round(Math.random() * (Math.random() > .85 ? 9 : 5))); boxes().forEach(b => b.innerHTML = codeHTML(loads)); }, 2000);
setInterval(() => { tm--; $('#tmr').textContent = `${two(tm / 60 | 0)}:${two(tm % 60)}`; }, 1000);

/* ---- autoplay ---- */
const typeCmd = (s, i = 0) => { $('#typed').textContent = s.slice(0, i); if (i < s.length) setTimeout(() => typeCmd(s, i + 1), 70); };
const SHOW = [[900, () => push('low')], [2200, () => typeCmd('qs reload')], [1500, () => setVol(55)], [350, () => setVol(60)], [350, () => setVol(65)], [2000, () => dock('cal', true)], [3200, () => dock('cal', false)], [500, () => push('normal')], [1600, openLn], [3000, () => dock('ln', false)], [600, () => goWs(1)], [2600, () => push('crit')], [3600, () => $$('#ls .note').forEach((n, i) => setTimeout(() => n._close(), i * 260))], [1200, () => goWs(2)], [1800, () => goWs(3)], [900, () => dock('ctlp', true)], [3000, () => dock('ctlp', false)], [700, () => scrim('pw', true)], [2200, () => scrim('pw', false)], [500, () => { goWs(0); setVol(52, false); typeCmd(''); }], [1600, () => {}]];
let auto = !still.matches, step = 0, autoT, seen = true;
function tick() { clearTimeout(autoT); if (!auto || !seen) return; const [d, f] = SHOW[step]; autoT = setTimeout(() => { f(); step = (step + 1) % SHOW.length; tick(); }, d); }
const setAuto = v => { auto = v; $('#d-auto').setAttribute('aria-pressed', v); tick(); };
$('#d-auto').onclick = () => setAuto(!auto); setAuto(auto);
new IntersectionObserver(e => { seen = e[0].isIntersecting; tick(); }, { threshold: .15 }).observe($('#wrap'));
S.addEventListener('pointerdown', () => auto && setAuto(false));
const manual = f => () => { if (auto) setAuto(false); f(); };
let nk = 0; const D = { note: () => push(['low', 'normal', 'done'][nk++ % 3]), crit: () => push('crit'), vol: () => setVol(vol >= 95 ? 30 : vol + 5), cal: () => flip('cal'), ctl: () => flip('ctlp'), ln: openLn, ws: () => goWs((ws + 1) % 5), pw: () => scrim('pw'), lk: () => scrim('lk') };
const setWall = k => { $$('.wp').forEach(i => i.src = WALL[k]); $$('#d-wall button').forEach(b => b.setAttribute('aria-pressed', b.dataset.k === k)); };
$$('#d-wall button').forEach(b => b.onclick = () => setWall(b.dataset.k));
for (const k in D) $('#d-' + k).onclick = manual(D[k]);

/* ---- fit ---- */
let actual = false;
function fit() { const w = $('#wrap'), fs = document.fullscreenElement === w, k = fs ? Math.min(innerWidth / 1600, innerHeight / 900) : actual ? 1 : Math.max(w.clientWidth / 1600, .44); S.style.transform = `scale(${k})`; $('#sizer').style.cssText = `width:${1600 * k}px;height:${900 * k}px`; }
const roFit = new ResizeObserver(fit); roFit.observe($('#wrap')); document.addEventListener('fullscreenchange', fit); fit();
$('#d-size').onclick = e => { actual = !actual; e.target.setAttribute('aria-pressed', actual); fit(); };
$('#d-full').onclick = () => $('#wrap').requestFullscreen?.().catch(() => {});

/* ================= board ================= */
$('#tier').innerHTML = [['#42a8fc', 'Low', 'blue'], ['#d9d9de', 'Normal', 'bone'], ['#f30041', 'Critical', 'red'], ['#00f084', 'Done', 'green'], ['#ffb020', 'Muted, hot', 'amber'], ['#c02afc', 'Focus mode', 'violet']].map(t => `<div style="--c:${t[0]}"><b>${t[1]}</b><span>${t[0].toUpperCase()}</span></div>`).join('');
const ST = [['Rest', ''], ['Hover', 'hov'], ['Pressed', 'act'], ['Keyboard focus', 'foc'], ['Unavailable', 'off']];
const KIND = [['Primary', 'pri', 'Connect', '↵'], ['Standard', '', 'Open', 'O'], ['Quiet', 'line', 'Later', ''], ['Hold', 'danger', 'Power off', 'P']];
$('#mx').innerHTML = '<span></span>' + ST.map(s => `<span class="h">${s[0]}</span>`).join('') + KIND.map(k => `<span class="h">${k[0]}</span>` + ST.map(s => { const d = k[1] === 'danger', a = d && s[1] === 'act', c = d && s[1] === 'act' ? 'held hov' : s[1]; return `<button class="btn ${k[1]} ${c}" ${s[1] === 'off' ? 'disabled' : ''}>${d ? `<i class="fill" style="--h:${a ? 60 : 0}"></i>` : ''}${k[2]}${k[3] ? `<i class="key">${k[3]}</i>` : ''}</button>`; }).join('')).join('');
$$('#mx .danger:not([disabled]):not(.held)').forEach(b => hold(b, h => { $('.fill', b).style.setProperty('--h', h); b.classList.toggle('held', h > 0); }, () => {}));
$('#sic').innerHTML = ico('vol'); $('#fic').innerHTML = ico('find'); $('#tic').innerHTML = ico('timer'); $('#slv').innerHTML = level(52);
$('#ns').innerHTML = [['low', 3, 'Low: 10 s, blue as in jadeframe.'], ['normal', 8, 'Normal: actions become real buttons.'], ['done', 0, 'Progress: any app that sends a value hint.'], ['crit', 0, 'Critical: no countdown, hazard strip instead.']].map(n => `<figure>${noteHTML(NOTE[n[0]], n[1])}<figcaption>${n[2]}</figcaption></figure>`).join('');
$('#an').innerHTML = [
  [`<span class="logo">${ico('tau')}</span>`, 'Launcher', 'The one permanent lime spot. Same menu as Super + Tab.'],
  [`<div class="ws">${wsHTML(1).replace(/button/g, 'span')}</div>`, 'Workspaces', 'Dots count the windows, up to four. A single faint dot is an empty workspace.'],
  [`<div class="code" style="height:44px">${codeHTML([3, 2, 5, 3, 4, 8, 2])}</div>`, 'Load lines', 'CPU over the last minute. Thicker lines mean more load, and amber means above 80%.'],
  [`<div class="clk">${HH}<br>${MM}</div>`, 'Clock', 'Opens calendar and music, as now.'],
  [`<div class="tray"><button tabindex="-1">${ico('vol')}<span>52</span></button></div>`, 'Tray', 'Bluetooth, volume, network, battery. Scroll on volume to change it.']
].map(a => `<div><div class="pc">${a[0]}</div><div><dt>${a[1]}</dt><dd>${a[2]}</dd></div></div>`).join('');
$('#ig').innerHTML = Object.keys(ICON).map(n => `<div>${ico(n)}${({ tau: 'launcher', bt: 'bluetooth', vol: 'volume', bat: 'battery', term: 'terminal', chip: 'firmware', box: 'packages', eye: 'focus', bolt: 'saver', find: 'search', sun: 'brightness', moon: 'night' })[n] || n}</div>`).join('');
$('#bcal').innerHTML = calendar();
$('#rows').innerHTML = [['globe', 'Firefox', 'Selected', 'on'], ['chip', 'Firmware', 'Hover', 'hv'], ['lock', 'Firewall', 'Rest', '']].map(r => `<div class="it ${r[3]}"><span class="ic">${ico(r[0])}</span><b>${r[1]}</b><em>${r[2]}</em></div>`).join('');
$('#tc').innerHTML = TERM.c.map((c, i) => `<div style="background:${c}">${i}<br>${con(c, TERM.bg).toFixed(1)}</div>`).join('');
$('#tm').innerHTML = `${prompt('~/src/nav')}<span class="cg">git</span> diff route.rs
<span class="cc">@@ -38,7 +38,7 @@</span> fn cost(a: Node, b: Node)
     let d = a.dist(b);
<span class="dr"><span class="cr">-    d * a.slope</span></span>
<span class="da"><span class="cg">+    d * (1.0 + a.slope.abs())</span></span>

<span class="cr">error[E0308]</span><span class="cw">: mismatched types</span>
  <span class="cb">--></span> src/route.rs:41:9
   <span class="cb">|</span>  <span class="cp">let</span> eps: <span class="cy">f32</span> = <span class="cg">"0.1"</span>;
   <span class="cb">|</span>             <span class="cr">^^^^^ expected f32, found &str</span>
<span class="cl">❯</span> <span class="sel">selected text</span> <span class="cur-b"></span>`;
$('#o1').innerHTML = ico('vol') + `<div>${level(65)}</div><b>65</b>`; $('#o2').innerHTML = ico('mute') + `<div>${level(65, 1)}</div><b class="cy">65</b>`; $('#o3').innerHTML = ico('sun') + `<div>${level(30)}</div><b>30</b>`;
$('#pf0').innerHTML = slots(6, 9);
const G = (b, t) => `<svg viewBox="0 0 160 110">${b}</svg>${t}`;
$('#sh').innerHTML = [
  G('<rect x="1" y="1" width="158" height="108" rx="10" fill="#b9c8ff"/><rect x="10" y="10" width="13" height="90" rx="5"/><rect x="32" y="10" width="118" height="54" rx="6"/><rect x="104" y="73" width="46" height="27" rx="6"/><g stroke="#f30041" stroke-width="1.5"><path d="M23 82H32M23 78V86M32 78V86M127 64V73M123 64H131M123 73H131"/></g>', '<b>Float</b><span>Every panel is a loose rectangle: radius 10, and a 10 px gap to the screen edge and its neighbours.</span>'),
  G('<g fill="none" stroke="#000" stroke-width="5" stroke-linecap="round" stroke-linejoin="round" transform="translate(38 13) scale(3.5)"><path stroke-width="1.75" d="' + ICON.sync + '"/></g>', '<b>Line</b><span>Icons are one stroke weight with round ends, so they stay quiet next to the type.</span>'),
  G('<g transform="translate(36 11)"><rect width="38" height="38" rx="9"/><rect x="50" width="38" height="38" rx="9"/><rect y="50" width="38" height="38" rx="9"/><rect x="51.5" y="51.5" width="35" height="35" rx="8" fill="none" stroke="#000" stroke-width="3"/></g>', '<b>Pips</b><span>Urgency on a notification, one to four.</span>'),
  G('<g><rect x="14" y="8" width="66" height="21"/><rect x="14" y="31" width="118" height="21"/><rect x="14" y="54" width="40" height="21"/><rect x="14" y="77" width="96" height="21"/></g><rect x="14" y="8" width="132" height="90" rx="10" fill="none" stroke="#000" stroke-width="2" stroke-dasharray="4 5"/>', '<b>Blocks</b><span>Only in motion. Panels land block by block, then settle into the soft shape.</span>'),
  G('<path d="M20 34V24a10 10 0 0 1 10 -10H40M120 14h10a10 10 0 0 1 10 10V34M140 76v10a10 10 0 0 1 -10 10H120M40 96H30a10 10 0 0 1 -10 -10V76" fill="none" stroke="#000" stroke-width="5"/><rect x="38" y="33" width="84" height="44" rx="10" fill="#7fae00"/>', '<b>Bracket</b><span>Hover. Starts 9 px out, lands 5 px out, then stays still.</span>')
].map(x => `<div>${x}</div>`).join('');

/* ================= motion ================= */
const M = [
  { n: 'Block assembly', d: 'Floating panels land as four slabs that jump forward out of step, then settle into one soft shape. Closing runs backwards at 65% of the time.', v: '<div style="position:absolute;inset:0;background:url(wall-anime.jpg) 20% 40%/260%"></div><div class="float" style="position:absolute;left:12px;top:12px;bottom:12px;width:22px"></div><div class="a float" style="position:absolute;left:44px;top:34px;width:220px;height:122px;padding:18px"><h4 style="font-size:16px">Controls</h4><div class="lvl" style="margin-top:16px;grid-template-columns:repeat(12,1fr)">' + '<i class="on"></i>'.repeat(7) + '<i class="hd"></i>' + '<i></i>'.repeat(4) + '</div></div>', t: [['slabs', 0, 230], ['title', 0, 240]], T: 360, r: async c => { const a = $('.a', c); a.style.visibility = 'visible'; decode($('h4', a)); await assemble(a, 'L'); }, o: async c => { await assemble($('.a', c), 'L', true); $('.a', c).style.visibility = 'hidden'; } },
  { n: 'Decode', d: 'Titles resolve left to right from block glyphs. The scrambled part is never more than five characters wide, so you can read along.', v: '<h4 class="a" style="font-size:24px;padding:0 14px;text-align:center;min-height:52px">Lab 4 grades are out</h4>', t: [['resolve', 0, 240]], T: 360, r: c => decode($('.a', c), 'Lab 4 grades are out') },
  { n: 'Workspace dash', d: 'Your stretching indicator, unchanged in timing. The front edge arrives first, and the cell you left burns out in three steps so you can see where you came from.', v: `<div class="ws" style="margin:0;transform:none">${wsHTML(0)}</div>`, t: [['stretch', 0, 108], ['catch up', 108, 240], ['afterimage', 240, 340]], T: 360, r: c => { const f = c._w || 0, n = [2, 4, 1, 0][c._i = ((c._i ?? -1) + 1) % 4]; c._w = n; dash($('.ws', c), f, n); $$('.cell', c).forEach((x, i) => { x.classList.toggle('on', i === n); if (!WN[i]) x.firstChild.textContent = i === n ? i + 1 : '·'; }); } },
  { n: 'Bracket snap', d: 'Hover pulls four corners in. Press inverts the button and drops it one pixel. Release is instant, so it never feels late.', v: '<button class="btn a" tabindex="-1">Connect<i class="key">↵</i></button>', t: [['corners', 0, 120], ['press', 200, 260]], T: 360, r: c => { const a = $('.a', c); a.classList.add('hov'); setTimeout(() => a.classList.add('act'), 800); setTimeout(() => a.classList.remove('act'), 920); setTimeout(() => a.classList.remove('hov'), 1700); } },
  { n: 'Hold to confirm', d: 'Reboot and power off fill in ten blocks while the key is down. Letting go empties them at once.', v: '<button class="btn danger a" tabindex="-1"><i class="fill"></i>Power off<i class="key">P</i></button>', t: [['ten blocks', 0, 700]], T: 760, r: c => { const a = $('.a', c); a.classList.add('hov'); let i = 0; clearInterval(c._h); c._h = setInterval(() => { i++; $('.fill', a).style.setProperty('--h', i * 10); a.classList.toggle('held', i > 4); if (i > 12) { clearInterval(c._h); $('.fill', a).style.setProperty('--h', 0); a.classList.remove('held', 'hov'); } }, 70); } },
  { n: 'Level strike', d: 'A new step on a slider or the volume display overshoots in height, then settles. Only the steps that changed move.', v: `<div style="width:78%">${level(40)}</div>`, t: [['strike', 0, 130]], T: 360, r: c => { const v = [55, 75, 40][c._i = ((c._i ?? -1) + 1) % 3]; setLevel($('.v div', c), v); } },
  { n: 'Countdown line', d: 'A notification loses one of sixteen segments at a time. Sped up here; on the desktop it takes the full timeout and pauses on hover.', v: `<div style="width:88%" class="a">${noteHTML(NOTE.low)}</div>`, t: [['16 segments over the timeout', 0, 360]], T: 360, r: c => { const s = $$('.seg i', c); s.forEach(i => i.classList.remove('out')); clearInterval(c._h); let n = 16; c._h = setInterval(() => { s[--n]?.classList.add('out'); if (n <= 0) clearInterval(c._h); }, 130); } },
  { n: 'Critical alert', d: 'Lands like any other card, inverts twice, then stays solid. Two flashes stays inside the WCAG limit of three a second.', v: `<div style="width:88%" class="a">${noteHTML({ ...NOTE.crit, a: null })}</div>`, t: [['land', 0, 230], ['flash', 420, 610], ['flash', 800, 990]], T: 1000, r: async c => { const n = $('.note', c); await assemble(n, 'R'); if (!still.matches) n.animate([{ filter: 'none' }, { filter: 'invert(1)', offset: .25 }, { filter: 'none', offset: .5 }, { filter: 'invert(1)', offset: .75 }, { filter: 'none' }], { duration: 760, easing: 'step-end' }); } },
  { n: 'Load lines', d: 'Moves up by one bar per sample, with no tween, so it costs one repaint every two seconds. Shown at four times that speed.', v: '<div class="a" style="display:flex;gap:4px;height:90px;align-items:stretch"></div>', t: [['shift', 0, 16]], T: 360, r: c => { clearInterval(c._h); const L = c._l ||= Array.from({ length: 24 }, () => 2 + Math.random() * 8), d = () => { L.shift(); L.push(2 + Math.random() * (Math.random() > .8 ? 16 : 8)); $('.a', c).innerHTML = L.map(v => `<i style="border-radius:3px;width:${v}px;background:${v > 13 ? '#ffb020' : '#d9d9de'}"></i>`).join(''); }; d(); if (!still.matches) c._h = setInterval(d, 500); } }
];
$('#mg').innerHTML = M.map((m, i) => `<article class="mo" data-i="${i}"><div class="v">${m.v}</div><div class="x"><div class="hd"><h3>${m.n}</h3><button class="rp" aria-label="Replay ${m.n}">Replay</button></div><p>${m.d}</p><div class="tl">${m.t.map(t => `<div><i style="left:${t[1] / m.T * 100}%;width:${Math.max(2, (t[2] - t[1]) / m.T * 100)}%">${(t[2] - t[1]) / m.T > .2 ? t[0] : ''}</i></div>`).join('')}<small>${m.t.map(t => t[0]).filter((x, j, a) => a.indexOf(x) === j).join(', ')}: ${i === 6 ? '10 s by default' : i === 8 ? 'one frame' : Math.max(...m.t.map(t => t[2])) + ' ms in all'}</small></div></div></article>`).join('');
const LOOP = 3400;
$$('.mo').forEach((c, i) => { const m = M[i]; c._go = async () => { if (m.o && c._done) { await m.o(c); await new Promise(r => setTimeout(r, 260)); } c._done = true; m.r(c); }; $('.rp', c).onclick = c._go; });
const ioM = new IntersectionObserver(es => es.forEach(e => { const c = e.target; clearInterval(c._iv); if (e.isIntersecting) { if (M[c.dataset.i].n === 'Load lines') return c._go(); if (still.matches) return; c._go(); c._iv = setInterval(c._go, LOOP); } }), { threshold: .3 });
$$('.mo').forEach(c => ioM.observe(c));

/* ================= port ================= */
$('#pt').innerHTML = [
  ['Bar.qml, TabBody.qml', 'Black frame, 34 px sidebar, concave joints', 'Frame and joints deleted. The bar stays 34 px as its own PanelWindow with 10 px margins and radius 10'],
  ['Every popup', 'Docked to the frame', 'Own window, 10 px from the bar or the screen edge, same radius and shadow'],
  ['Theme.qml', 'Jade, radius 14 and 8, spring curve', 'Lime as focus, gap 10, radius 10 and 8, stepped 230 ms token. Keep red, blue and amber roles'],
  ['Workspaces.qml', 'White rounded indicator, numbers only', 'Lime indicator, afterimage, window dots, faint dot for empty'],
  ['Notifications.qml', 'Bottom centre, dark tint, full colour on hover', 'Bottom right, clear of the terminal prompt. Header strip, countdown line, action buttons'],
  ['Osd.qml, DotBar.qml', '20 bars, dots', 'Same 20 steps. Lit in bone with a lime head, hollow amber when muted'],
  ['SquareButton, ToggleButton', 'Radius 14 and pills', 'Radius 8, soft corner brackets on hover, pill switches kept'],
  ['PowerMenu.qml', 'S, L, R, P act at once', 'S and L at once, R and P on a 0.7 s hold'],
  ['LockContent.qml', 'Thin clock, frosted bar', 'Expanded clock filling the left half, glyphs in soft slots'],
  ['hyprland.lua', 'rounding 13, gaps 1, border 1dd79dff', 'rounding 10, gaps 10, border c0fe04ff. Nothing is reserved at the top any more']
].map(r => `<tr>${r.map(c => `<td>${c}</td>`).join('')}</tr>`).join('');
$('#kit').textContent = `font_family      JetBrainsMono Nerd Font\nforeground       ${TERM.fg}\nbackground       ${TERM.bg}\ncursor           #c0fe04\ncursor_text_color #000000\nselection_background #c0fe04\nselection_foreground #000000\nactive_border_color  #c0fe04\n` + TERM.c.map((c, i) => `${('color' + i).padEnd(16)} ${c}`).join('\n');
$('#cpy').onclick = e => navigator.clipboard.writeText($('#kit').textContent).then(() => { e.target.textContent = 'Copied'; setTimeout(() => e.target.textContent = 'Copy', 1500); }, () => getSelection().selectAllChildren($('#kit')));
$('#ref').innerHTML = [['https://www.marathonthegame.com/', 'Marathon site', 'colours, fonts, bracket buttons'], ['https://magazine.artstation.com/2026/06/bungie-marathon-art-blast/', 'ArtStation: Marathon art blast', 'the team on geometry, accents and negative space'], ['https://www.artstation.com/search?sort_by=relevance&query=marathon%20bungie', 'ArtStation search', 'concept environments and characters'], ['https://wallhaven.cc/search?q=marathon+bungie', 'Wallhaven search', 'single-colour lighting, and wallpapers to paint'], ['https://abduzeedo.com/node/89113', 'Kurppa Hosk brand work', 'stepped lime blocks, barcodes'], ['https://fontsinuse.com/uses/67879/marathon-2026-video-game-1', 'Fonts In Use', 'typeface identification, read through search results'], ['https://www.pcgamer.com/games/fps/marathon-ui-designer-declares-himself-the-fontslop-merchant-and-promises-bungie-will-never-remove-the-sauce-from-the-ui', 'PC Gamer', 'inventory screenshot and the clutter debate'], ['https://github.com/Tom4sCruz/my_dotfiles/tree/main/jadeframe', 'jadeframe', 'your current rice, the starting point']].map(r => `<li><a href="${r[0]}">${r[1]}</a>: ${r[2]}</li>`).join('');
}
