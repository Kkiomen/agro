// Silnik rysunkow rozstrzelonych: bryly w rzucie aksonometrycznym -> czysty SVG (kreska + lekki cien).
// Osie swiata: X w prawo-w gore (w glab), Y w prawo-w dol (do widza), Z pionowo w gore.
// Elementy rysujemy od najdalszych do najblizszych (algorytm malarza).
const rad = (d) => (d * Math.PI) / 180;
const n1 = (v) => Math.round(v * 10) / 10;

export class Scene {
  constructor({ phi = -18, theta = 32, width = 2400, height = 1536 } = {}) {
    this.W = width; this.H = height; this.extra = [];
    const f = rad(phi), t = rad(theta), k = Math.sin(t);
    const e = [Math.cos(f), Math.sin(f)], n = [Math.sin(f), -Math.cos(f)];
    const rho = Math.atan(-Math.tan(f) / k), c = Math.cos(rho), s = Math.sin(rho);
    this.rc = c; this.rs = s;
    this.M = { x: [e[0] * Math.cos(t), e[1] * Math.cos(t)], y: [-s * n[0] + c * k * e[0], -s * n[1] + c * k * e[1]], z: [c * n[0] + s * k * e[0], c * n[1] + s * k * e[1]] };
    this.away = { x: Math.sin(t), y: -c * Math.cos(t), z: -s * Math.cos(t) };
    this.o = [0, 0]; this.defs = []; this.lines = []; this.parts = []; this.labels = []; this.cur = null; this.uid = 0;
  }
  origin(x, y) { this.o = [x, y]; return this; }
  p(x, y, z) { const m = this.M; return [this.o[0] + x * m.x[0] + y * m.y[0] + z * m.z[0], this.o[1] + x * m.x[1] + y * m.y[1] + z * m.z[1]]; }
  /** Punkt o wspolrzednych (t wzdluz osi, a, b w plaszczyznie prostopadlej). */
  q(ax, o, t, a = 0, b = 0) {
    const v = { x: [t, a, b], y: [a, t, b], z: [a, b, t] }[ax];
    return this.p(o[0] + v[0], o[1] + v[1], o[2] + v[2]);
  }
  part(num, fn) { const g = { num: String(num), out: [] }; this.parts.push(g); this.cur = g; fn(); this.cur = null; return this; }
  add(s) { this.cur.out.push(s); }
  frame(ax) {
    const m = this.M[ax], len = Math.hypot(...m), sign = this.away[ax] > 0 ? 1 : -1; // w: na ekranie od blizszego do dalszego konca
    const w = [(m[0] / len) * sign, (m[1] / len) * sign];
    return { w, m: [-w[1], w[0]], k: Math.abs(this.away[ax]), len, sign, rot: n1((Math.atan2(w[1], w[0]) * 180) / Math.PI) };
  }
  pt(F, c, r, a) { const u = r * F.k * Math.cos(a), v = r * Math.sin(a); return [c[0] + F.w[0] * u + F.m[0] * v, c[1] + F.w[1] * u + F.m[1] * v]; }
  arc(F, r, large, end) { return `A${n1(r * F.k)} ${n1(r)} ${F.rot} ${large ? 1 : 0} 1 ${n1(end[0])} ${n1(end[1])}`; }
  ell(F, c, r, cls = 'f', extra = '') { this.add(`<ellipse class="${cls}" cx="${n1(c[0])}" cy="${n1(c[1])}" rx="${n1(r * F.k)}" ry="${n1(r)}" transform="rotate(${F.rot} ${n1(c[0])} ${n1(c[1])})"${extra}/>`); }
  grad(F, c, r, dark = false) {
    const id = `g${++this.uid}`, a = [c[0] - F.m[0] * r, c[1] - F.m[1] * r], b = [c[0] + F.m[0] * r, c[1] + F.m[1] * r];
    // Swiatlo zawsze z gory po lewej.
    const flip = a[1] + a[0] * 0.4 > b[1] + b[0] * 0.4, [p, q] = flip ? [b, a] : [a, b];
    const st = dark ? ['#8b948e', '#c5cbc7', '#79827c', '#565e59'] : ['#e9edea', '#ffffff', '#dfe4e0', '#b9c1bb'];
    this.defs.push(`<linearGradient id="${id}" gradientUnits="userSpaceOnUse" x1="${n1(p[0])}" y1="${n1(p[1])}" x2="${n1(q[0])}" y2="${n1(q[1])}"><stop offset="0" stop-color="${st[0]}"/><stop offset=".28" stop-color="${st[1]}"/><stop offset=".68" stop-color="${st[2]}"/><stop offset="1" stop-color="${st[3]}"/></linearGradient>`);
    return `url(#${id})`;
  }
  /** Bryla obrotowa: profil [[t, r], ...] wzdluz osi. */
  rev(ax, o, profile, { dark = false, cap = true } = {}) {
    const F = this.frame(ax), pr = [...profile].sort((a, b) => 0);
    if ((pr[pr.length - 1][0] - pr[0][0]) * F.sign > 0) pr.reverse(); // teraz od najdalszego do najblizszego
    for (let i = 0; i < pr.length - 1; i++) {
      const [tf, rf] = pr[i], [tn, rn] = pr[i + 1];
      const cf = this.q(ax, o, tf), cn = this.q(ax, o, tn);
      const D = (Math.abs(tf - tn) * F.len) / F.k, ca = D ? (rn - rf) / D : 9, R = Math.max(rf, rn);
      if (Math.abs(ca) < 1) {
        const a0 = Math.acos(ca), p1 = this.pt(F, cn, rn, a0), p2 = this.pt(F, cn, rn, -a0), p3 = this.pt(F, cf, rf, -a0), p4 = this.pt(F, cf, rf, a0);
        this.add(`<path class="f" fill="${this.grad(F, cn, R, dark)}" d="M${n1(p1[0])} ${n1(p1[1])}${this.arc(F, rn, 2 * Math.PI - 2 * a0 > Math.PI, p2)}L${n1(p3[0])} ${n1(p3[1])}${this.arc(F, rf, 2 * a0 > Math.PI, p4)}Z"/>`);
      }
      if (rn > 0.5 && (cap || i < pr.length - 2)) this.ell(F, cn, rn, dark ? 'f k' : 'f w');
    }
    return this;
  }
  near(ax, t0, t1) { return this.away[ax] > 0 ? Math.min(t0, t1) : Math.max(t0, t1); }
  /** Otwor w blizszym czole; depth = widoczna glebokosc. */
  bore(ax, o, t, r, depth = 30, { a = 0, b = 0, through = true } = {}) {
    const F = this.frame(ax), c = this.q(ax, o, t, a, b), c2 = this.q(ax, o, t + depth * F.sign, a, b), id = `c${++this.uid}`;
    this.defs.push(`<clipPath id="${id}"><ellipse cx="${n1(c[0])}" cy="${n1(c[1])}" rx="${n1(r * F.k)}" ry="${n1(r)}" transform="rotate(${F.rot} ${n1(c[0])} ${n1(c[1])})"/></clipPath>`);
    this.ell(F, c, r, 'f h');
    this.add(`<g clip-path="url(#${id})">`); this.ell(F, c2, r, through ? 'f w t' : 'f s t'); this.add('</g>');
    this.ell(F, c, r, 'n');
    return this;
  }
  ring(ax, o, t, r, cls = 't') { const F = this.frame(ax); this.ell(F, this.q(ax, o, t), r, `n ${cls}`); return this; }
  /** Luki na widocznej polowie walca (gwint, rowki). */
  arcs(ax, o, t0, t1, r, step, cls = 'n t') {
    const F = this.frame(ax); let d = '';
    for (let t = Math.min(t0, t1) + step / 2; t < Math.max(t0, t1); t += step) {
      const c = this.q(ax, o, t), a = this.pt(F, c, r, Math.PI / 2), b = this.pt(F, c, r, (3 * Math.PI) / 2);
      d += `M${n1(a[0])} ${n1(a[1])}${this.arc(F, r, false, b)}`;
    }
    this.add(`<path class="${cls}" d="${d}"/>`); return this;
  }
  /** Linie wzdluz walca (wielowypust, radelko). */
  splines(ax, o, t0, t1, r, count = 9, cls = 'n t') {
    const F = this.frame(ax); let d = '';
    for (let i = 1; i < count; i++) { const an = Math.PI / 2 + (Math.PI * i) / count, a = this.pt(F, this.q(ax, o, t0), r, an), b = this.pt(F, this.q(ax, o, t1), r, an); d += `M${n1(a[0])} ${n1(a[1])}L${n1(b[0])} ${n1(b[1])}`; }
    this.add(`<path class="${cls}" d="${d}"/>`); return this;
  }
  /** Graniastoslup o dowolnym obrysie [[a, b], ...]; smooth = nie rysuj krawedzi na lukach. */
  prism(ax, o, t0, t1, contour, { fill = '#f7f9f7', holes = [], dark = false } = {}) {
    const tn = this.near(ax, t0, t1), tf = tn === t0 ? t1 : t0, N = contour.length;
    let area = 0; contour.forEach((p, i) => { const q = contour[(i + 1) % N]; area += p[0] * q[1] - q[0] * p[1]; });
    const ab = { x: ['y', 'z'], y: ['x', 'z'], z: ['x', 'y'] }[ax], A = this.away[ab[0]], B = this.away[ab[1]];
    const S = (t, p) => this.q(ax, o, t, p[0], p[1]), P = (p) => `${n1(p[0])} ${n1(p[1])}`;
    const quads = contour.map((p, i) => {
      const q = contour[(i + 1) % N], l = Math.hypot(q[0] - p[0], q[1] - p[1]) || 1, s = Math.sign(area);
      const nn = [((q[1] - p[1]) / l) * s, (-(q[0] - p[0]) / l) * s];
      return { p, q, nn, vis: nn[0] * A + nn[1] * B < 0, depth: ((p[0] + q[0]) * A + (p[1] + q[1]) * B) / 2, lum: nn[1] * 0.75 - nn[0] * 0.35 + (ax === 'z' ? nn[0] * -0.2 : 0) };
    });
    const vis = quads.map((q, i) => ({ ...q, i })).filter((q) => q.vis).sort((a, b) => b.depth - a.depth);
    for (const f of vis) {
      const g = Math.round((dark ? 105 : 212) + f.lum * (dark ? 45 : 38)), col = `rgb(${g - 3},${Math.min(255, g + 2)},${g - 1})`;
      this.add(`<path class="b" fill="${col}" stroke="${col}" d="M${P(S(tn, f.p))}L${P(S(tn, f.q))}L${P(S(tf, f.q))}L${P(S(tf, f.p))}Z"/>`);
      let d = `M${P(S(tf, f.p))}L${P(S(tf, f.q))}`;
      const prev = quads[(f.i + N - 1) % N], next = quads[(f.i + 1) % N];
      const edge = (o2) => !o2.vis || o2.nn[0] * f.nn[0] + o2.nn[1] * f.nn[1] < 0.8;
      if (edge(prev)) d += `M${P(S(tf, f.p))}L${P(S(tn, f.p))}`;
      if (edge(next)) d += `M${P(S(tf, f.q))}L${P(S(tn, f.q))}`;
      this.add(`<path class="n" d="${d}"/>`);
    }
    this.add(`<path class="f" fill="${dark ? '#7d8680' : fill}" d="M${contour.map((p) => P(S(tn, p))).join('L')}Z"/>`);
    for (const h of holes) this.bore(ax, o, tn, h.r, h.depth ?? Math.abs(t1 - t0), { a: h.a, b: h.b, through: h.through ?? true });
    return this;
  }
  /** Sprezyna srubowa wzdluz osi X: najpierw tylne polzwoje, potem przednie. */
  spring(o, t0, t1, R, w, turns) {
    const half = [[], []], N = 14, steps = turns * 2;
    for (let h = 0; h < steps; h++) {
      const pts = [];
      for (let i = 0; i <= N; i++) { const u = (h + i / N) / steps, a = Math.PI * (h + i / N); const q = R * Math.sin(a), nn = R * Math.cos(a), c = this.rc, s = this.rs; pts.push([o[0] + t0 + (t1 - t0) * u, o[1] + q * c - nn * s, o[2] + q * s + nn * c]); }
      half[h % 2 === 0 ? 1 : 0].push(pts);
    }
    half[0].forEach((p) => this.tube(p, w, { dark: true })); return { front: () => half[1].forEach((p) => this.tube(p, w)) };
  }
  /** Lamana 3D rura/drut o srednicy ekranowej w. */
  tube(pts, w, { dark = false, closed = false } = {}) {
    const d = 'M' + pts.map((p) => { const s = this.p(...p); return `${n1(s[0])} ${n1(s[1])}`; }).join('L') + (closed ? 'Z' : '');
    this.add(`<path class="r" stroke="#1f2623" stroke-width="${w}" d="${d}"/><path class="r fl" stroke="${dark ? '#59615c' : '#e6eae7'}" stroke-width="${w - 4}" d="${d}"/><path class="r" stroke="${dark ? '#8b948e' : '#fff'}" stroke-width="${n1(w * 0.22)}" transform="translate(${n1(-w * 0.1)} ${n1(-w * 0.14)})" d="${d}"/>`);
    return this;
  }
  line3(pts, cls = 'n t') { this.add(`<path class="${cls}" d="M${pts.map((p) => { const s = this.p(...p); return `${n1(s[0])} ${n1(s[1])}`; }).join('L')}"/>`); return this; }
  axis(a, b) { const p = this.p(...a), q = this.p(...b); this.lines.push(`<path class="ax" d="M${n1(p[0])} ${n1(p[1])}L${n1(q[0])} ${n1(q[1])}"/>`); return this; }
  axis2(pts) { this.lines.push(`<path class="ax" d="M${pts.map((p) => p.map(n1).join(' ')).join('L')}"/>`); return this; }
  label(num, anchor, x, y) { this.labels.push({ num: String(num), a: this.p(...anchor), l: [x, y] }); return this; }

  // ---------- gotowe elementy zlaczne ----------
  hexPts(r, rot = 0) { return Array.from({ length: 6 }, (_, i) => [r * Math.cos(rad(60 * i + rot)), r * Math.sin(rad(60 * i + rot))]); }
  shift(ax, o, a, b) { return { x: [o[0], o[1] + a, o[2] + b], y: [o[0] + a, o[1], o[2] + b], z: [o[0] + a, o[1] + b, o[2]] }[ax]; }
  nut(ax, o, t, h, r, hole = r * 0.55) { return this.prism(ax, o, t, t + h, this.hexPts(r, 15), { holes: [{ a: 0, b: 0, r: hole }] }).ringNear(ax, o, t, t + h, hole * 1.18); }
  ringNear(ax, o, t0, t1, r) { return this.ring(ax, o, this.near(ax, t0, t1), r, 't'); }
  washer(ax, o, t, h, r, hole) { this.rev(ax, o, [[t, r], [t + h, r]]); return this.bore(ax, o, this.near(ax, t, t + h), hole, h); }
  /** Sruba: leb od strony t, trzpien w kierunku dir. */
  bolt(ax, o, t, dir, len, r, { head = r * 1.9, hh = r * 1.3, plain = 0.35, socket = false } = {}) {
    const s0 = t, s1 = t + dir * len, F = this.frame(ax);
    const shank = () => { this.rev(ax, o, dir > 0 ? [[s0, r], [s1 - r * 0.4, r], [s1, r * 0.75]] : [[s1, r * 0.75], [s1 + r * 0.4, r], [s0, r]]); this.arcs(ax, o, t + dir * len * plain, s1 - dir * r * 0.4, r, Math.max(4, r * 0.42)); };
    const cap = () => { if (socket) { this.rev(ax, o, [[t - dir * hh, head * 0.86], [t, head * 0.86]]); } else this.prism(ax, o, t - dir * hh, t, this.hexPts(head, 15)); if (dir === F.sign) { this.ring(ax, o, t - dir * hh, head * (socket ? 0.45 : 0.78)); } };
    if (dir === F.sign) { shank(); cap(); } else { cap(); shank(); } // blizszy koniec na wierzchu
    return this;
  }
  bearing(ax, o, t, b, R, r, { balls = 0, sealed = true } = {}) {
    const tn = this.near(ax, t, t + b), F = this.frame(ax), ro = R - (R - r) * 0.24, ri = r + (R - r) * 0.24;
    const c = Math.min(4, b * 0.12);
    this.rev(ax, o, [[t, R - c], [t + c, R], [t + b - c, R], [t + b, R - c]]);
    const cn = this.q(ax, o, tn);
    this.ell(F, cn, ro, sealed ? 'f k' : 'f h');
    if (!sealed) for (let i = 0; i < balls; i++) { const p = this.pt(F, cn, (ro + ri) / 2, (2 * Math.PI * i) / balls); this.add(`<ellipse class="f w t" cx="${n1(p[0])}" cy="${n1(p[1])}" rx="${n1((ro - ri) * 0.46 * (F.k + 0.25))}" ry="${n1((ro - ri) * 0.5)}" transform="rotate(${F.rot} ${n1(p[0])} ${n1(p[1])})"/>`); }
    else this.ell(F, cn, (ro + ri) / 2, 'n t');
    this.ell(F, cn, ri, 'f w');
    return this.bore(ax, o, tn, r, b);
  }
  seal(ax, o, t, b, R, r) {
    const tn = this.near(ax, t, t + b), F = this.frame(ax); this.rev(ax, o, [[t, R], [t + b, R]], { dark: true });
    this.ell(F, this.q(ax, o, tn), R * 0.93, 'n lt'); this.ell(F, this.q(ax, o, tn), r + (R - r) * 0.45, 'f k'); return this.bore(ax, o, tn, r, b);
  }
  circlip(ax, o, t, R, w, gap = 38, ext = true) {
    const pts = [], a0 = rad(90 + gap / 2), a1 = rad(450 - gap / 2), N = 40, ri = R - w;
    for (let i = 0; i <= N; i++) { const a = a0 + ((a1 - a0) * i) / N; pts.push([R * Math.cos(a), R * Math.sin(a)]); }
    const e = w * (ext ? 0.9 : 0.2), ear = (a, s) => [[(R + e) * Math.cos(a), (R + e) * Math.sin(a)], [(R + e) * Math.cos(a + s * 0.16), (R + e) * Math.sin(a + s * 0.16)]];
    pts.push(...ear(a1, 0.6)); for (let i = N; i >= 0; i--) { const a = a0 + ((a1 - a0) * i) / N; pts.push([ri * Math.cos(a), ri * Math.sin(a)]); } pts.push(...ear(a0, -0.6).reverse());
    return this.prism(ax, o, t, t + 6, pts);
  }
  oring(ax, o, t, r, w = 11) { const pts = []; for (let i = 0; i < 48; i++) { const a = (i / 48) * 2 * Math.PI, v = [r * Math.cos(a), r * Math.sin(a)]; pts.push({ x: [o[0] + t, o[1] + v[0], o[2] + v[1]], y: [o[0] + v[0], o[1] + t, o[2] + v[1]], z: [o[0] + v[0], o[1] + v[1], o[2] + t] }[ax]); } return this.tube(pts, w, { dark: true, closed: true }); }
  /** Punkty na okregu w plaszczyznie prostopadlej do osi, posortowane od najdalszych. */
  circle(ax, n, r, rot = 0) {
    const ab = { x: ['y', 'z'], y: ['x', 'z'], z: ['x', 'y'] }[ax];
    return Array.from({ length: n }, (_, i) => [r * Math.cos(rad((360 * i) / n + rot)), r * Math.sin(rad((360 * i) / n + rot))]).sort((p, q) => q[0] * this.away[ab[0]] + q[1] * this.away[ab[1]] - p[0] * this.away[ab[0]] - p[1] * this.away[ab[1]]);
  }

  svg(title, code) {
    const lab = this.labels.map(({ num, a, l }) => { const d = Math.hypot(l[0] - a[0], l[1] - a[1]) || 1, e = [l[0] - ((l[0] - a[0]) / d) * 27, l[1] - ((l[1] - a[1]) / d) * 27];
      return `<path class="ld" d="M${n1(a[0])} ${n1(a[1])}L${n1(e[0])} ${n1(e[1])}"/><circle class="dt" cx="${n1(a[0])}" cy="${n1(a[1])}" r="5"/><g class="co"><circle cx="${n1(l[0])}" cy="${n1(l[1])}" r="27"/><text x="${n1(l[0])}" y="${n1(l[1] + 10)}">${num}</text></g>`; }).join('\n');
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${this.W} ${this.H}" class="cat-svg" font-family="Arial, Helvetica, sans-serif">
<title>${title}</title>
<!-- Rysunek wlasny, wygenerowany z bryl: tools/catalog-diagrams. -->
<style>.cat-svg .f{stroke:#1f2623;stroke-width:2.1;stroke-linejoin:round}.cat-svg .w{fill:#fbfcfb}.cat-svg .h{fill:#9aa39d}.cat-svg .s{fill:#d3d9d5}.cat-svg .k{fill:#6d7670}.cat-svg .n{fill:none;stroke:#1f2623;stroke-width:2.1;stroke-linejoin:round;stroke-linecap:round}.cat-svg .t{stroke-width:1.1}.cat-svg .lt{stroke:#c5cbc7;stroke-width:1.1}.cat-svg .b{stroke-width:.8}.cat-svg .r{fill:none;stroke-linecap:round;stroke-linejoin:round}.cat-svg .ax{fill:none;stroke:#8a948e;stroke-width:1.3;stroke-dasharray:22 6 4 6}.cat-svg .ld{fill:none;stroke:#1f2623;stroke-width:1.3}.cat-svg .dt{fill:#1f2623;stroke:#fff;stroke-width:1.2}.cat-svg .co circle{fill:#fff;stroke:#1f2623;stroke-width:1.8}.cat-svg .co text{font-size:29px;font-weight:700;text-anchor:middle;fill:#1f2623}.cat-svg .cd{font-size:18px;fill:#6b756f;letter-spacing:.5px}</style>
<defs>${this.defs.join('')}</defs>
<rect width="${this.W}" height="${this.H}" fill="#fff"/>
${this.lines.join('')}
${this.parts.map((g) => `<g data-part="${g.num}">${g.out.join('')}</g>`).join('\n')}
${this.extra.join('')}
<g class="lbl">${lab}</g>
<text class="cd" x="${this.W - 30}" y="${this.H - 14}" text-anchor="end">${code}</text>
</svg>
`;
  }
  spots() { const out = {}; this.labels.forEach(({ num, l }) => (out[num] ??= []).push([n1((l[0] / this.W) * 1000) / 10, n1((l[1] / this.H) * 1000) / 10])); return out; }
}
export const arcPts = (cx, cy, r, a0, a1, n = 16) => Array.from({ length: n + 1 }, (_, i) => { const a = rad(a0 + ((a1 - a0) * i) / n); return [cx + r * Math.cos(a), cy + r * Math.sin(a)]; });
export const gear = (R, r, z) => { const out = []; for (let i = 0; i < z; i++) for (const [f, q] of [[0, r], [0.22, R], [0.5, R], [0.72, r]]) { const a = ((i + f) / z) * 2 * Math.PI; out.push([q * Math.cos(a), q * Math.sin(a)]); } return out; };
export const ellipsePts = (a, b, n = 48) => Array.from({ length: n }, (_, i) => [a * Math.cos((i / n) * 2 * Math.PI), b * Math.sin((i / n) * 2 * Math.PI)]);
