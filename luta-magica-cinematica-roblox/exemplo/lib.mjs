// ============================================================================
//  lib.mjs — álgebra de CFrame, easing por segmento, amostragem e FK (espelho do r_rig)
// ============================================================================
export const D2R = Math.PI / 180;
export const I3 = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];
export const add = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
export const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
export const scl = (a, s) => [a[0] * s, a[1] * s, a[2] * s];
export const len = (a) => Math.hypot(a[0], a[1], a[2]);
export const v3 = (x, y, z) => ({ X: x, Y: y, Z: z });
export const mm = (A, B) => {
  const R = [[0, 0, 0], [0, 0, 0], [0, 0, 0]];
  for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) {
    let s = 0; for (let k = 0; k < 3; k++) s += A[i][k] * B[k][j]; R[i][j] = s;
  }
  return R;
};
export const mv = (A, v) => [
  A[0][0] * v[0] + A[0][1] * v[1] + A[0][2] * v[2],
  A[1][0] * v[0] + A[1][1] * v[1] + A[1][2] * v[2],
  A[2][0] * v[0] + A[2][1] * v[1] + A[2][2] * v[2],
];
export const rotX = (d) => { const c = Math.cos(d * D2R), s = Math.sin(d * D2R); return [[1, 0, 0], [0, c, -s], [0, s, c]]; };
export const rotY = (d) => { const c = Math.cos(d * D2R), s = Math.sin(d * D2R); return [[c, 0, s], [0, 1, 0], [-s, 0, c]]; };
export const rotZ = (d) => { const c = Math.cos(d * D2R), s = Math.sin(d * D2R); return [[c, -s, 0], [s, c, 0], [0, 0, 1]]; };
export const ang = (x, y, z) => mm(mm(rotX(x || 0), rotY(y || 0)), rotZ(z || 0));
export const T = (x, y, z) => ({ R: I3, p: [x, y, z] });
export const RX = (d) => ({ R: rotX(d), p: [0, 0, 0] });
export const RY = (d) => ({ R: rotY(d), p: [0, 0, 0] });
const A3 = (x, y, z) => ({ R: ang(x, y, z), p: [0, 0, 0] });
export const mul = (A, B) => ({ R: mm(A.R, B.R), p: add(A.p, mv(A.R, B.p)) });
export const P = (C, v) => add(C.p, mv(C.R, v));
export const f1 = (n) => Math.round(n * 100) / 100;
export const f2 = (n) => Math.round(n * 1000) / 1000;

// ---------- curvas (código vai para o Luau em dados.luau) ----------
export const EASE = {
  lin: (u) => u,
  io: (u) => (u < 0.5 ? 4 * u * u * u : 1 - Math.pow(-2 * u + 2, 3) / 2),
  in: (u) => u * u * u,
  out: (u) => 1 - Math.pow(1 - u, 3),
  outq: (u) => 1 - Math.pow(1 - u, 5),
  out4: (u) => 1 - Math.pow(1 - u, 4),
  inq: (u) => u * u,
  outb: (u) => { const c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.pow(u - 1, 3) + c1 * Math.pow(u - 1, 2); },
  sm: (u) => u * u * (3 - 2 * u),
  hold: () => 0,
};

// ---------- trilhas: quadros de pose persistentes → chaves por canal ----------
// frame: [t, { canal: valor, ... }, easeDeChegada]
export function derivar(defaults, frames, DUR) {
  const canais = Object.keys(defaults);
  const out = {};
  for (const c of canais) out[c] = [[0, defaults[c], 'io']];
  const tem0 = {};
  for (const fr of frames) {
    const [t, ov, ease] = fr;
    for (const c of Object.keys(ov)) {
      if (!(c in defaults)) throw new Error('canal desconhecido: ' + c + ' @' + t);
      const v = ov[c];
      if (t <= 0) { out[c][0] = [0, v, ease || 'io']; tem0[c] = true; continue; }
      const prev = out[c][out[c].length - 1];
      if (Math.abs(prev[0] - t) < 1e-9) { out[c][out[c].length - 1] = [t, v, ease || 'io']; continue; }
      out[c].push([t, v, ease || 'io']);
    }
  }
  for (const c of canais) {
    const arr = out[c];
    if (arr[arr.length - 1][0] < DUR - 1e-9) arr.push([DUR, arr[arr.length - 1][1], 'io']);
    // remove chaves redundantes (mesmo valor e mesmo ease do segmento anterior, sem mudança)
    out[c] = arr.map(([t, v]) => [f2(t), typeof v === 'number' ? f2(v) : v, undefined]);
  }
  // re-anexa eases
  for (const c of canais) {
    const arr = out[c]; let k = 0; const src = [];
    const tempos = [];
    for (const fr of frames) { const [t, ov, ease] = fr; if (c in ov && t > 0) tempos.push([f2(t), ease || 'io']); }
    // reconstrói direto
    const res = [];
    let iniciado = false;
    for (const fr of frames) {
      if (!(c in fr[1])) continue;
      if (fr[0] <= 0) { res.push([0, f2(fr[1][c]), fr[2] || 'io']); iniciado = true; continue; }
      const prev = res[res.length - 1];
      if (prev && Math.abs(prev[0] - f2(fr[0])) < 1e-9) { res[res.length - 1] = [f2(fr[0]), f2(fr[1][c]), fr[2] || 'io']; continue; }
      res.push([f2(fr[0]), f2(fr[1][c]), fr[2] || 'io']);
    }
    if (!res.length || res[0][0] > 0) res.unshift([0, f2(defaults[c]), 'io']);
    if (res[res.length - 1][0] < DUR - 1e-9) res.push([f2(DUR), res[res.length - 1][1], 'io']);
    out[c] = res;
  }
  return out;
}

// ---------- amostragem ----------
export function amostrar(chaves, t) {
  const n = chaves.length;
  if (t <= chaves[0][0]) return chaves[0][1];
  if (t >= chaves[n - 1][0]) return chaves[n - 1][1];
  let lo = 0, hi = n - 1;
  while (lo < hi) {
    const mid = (lo + hi + 1) >> 1;
    if (chaves[mid][0] <= t) lo = mid; else hi = mid - 1;
  }
  const a = chaves[lo], b = chaves[lo + 1];
  const dur = b[0] - a[0];
  if (dur <= 0) return b[1];
  const u = (t - a[0]) / dur;
  const e = (EASE[b[2]] || EASE.io)(u);
  return a[1] + (b[1] - a[1]) * e;
}
export function avaliar(canais, t) {
  const o = {};
  for (const c of Object.keys(canais)) o[c] = amostrar(canais[c], t);
  return o;
}

// ---------- FK (espelho do r_rig.luau) ----------
export const DIM = { ombroX: 1.34, ombroY: 0.86, braco: 0.85, antebraco: 0.95, cabPivY: 1.02, cabY: 0.82, quadrilX: 0.5, coxa: 0.9, solaY: -1.26, solaZ: -0.26 };
export function esqueleto(g, base, yawBase, S) {
  const rotBase = rotY(yawBase);
  const RR = mm(rotBase, ang(g.rootPitch, g.rootYaw, g.rootRoll));
  const perna = (side, sw, ra, kn) => {
    const quadril = mul(T(side * DIM.quadrilX, -1, 0), A3(sw, 0, side * ra));
    const joelho = mul(mul(quadril, T(0, -DIM.coxa, 0)), RX(-kn));
    const sola = P(joelho, [0, DIM.solaY, DIM.solaZ]);
    return { quadril, joelho, sola };
  };
  const pR = perna(1, g.legRSwing, g.legRRaise, g.kneeR);
  const pL = perna(-1, g.legLSwing, g.legLRaise, g.kneeL);
  const solaMin = pR.sola[1] < pL.sola[1] ? pR.sola : pL.sola;
  const lowW = mv(RR, scl(solaMin, S))[1];
  const autoUp = -(3 * S + lowW);
  const ge = Math.min(1, Math.max(0, g.groundEnv));
  const up = g.rootUp * (1 - ge) + autoUp * ge;
  const desloc = mv(rotBase, [g.rootSide, up, -g.rootFwd]);
  const F = { R: RR, p: add(add(base, [0, 3 * S, 0]), desloc) };
  const torso = mul(F, A3(g.torsoPitch, g.torsoYaw, g.torsoRoll));
  const cabPiv = mul(mul(torso, T(0, DIM.cabPivY * S, 0)), A3(g.headPitch, g.headYaw, g.headRoll));
  const cab = mul(cabPiv, T(0, DIM.cabY * S, 0));
  const ombroD = mul(mul(torso, T(DIM.ombroX * S, DIM.ombroY * S, 0)), A3(g.armRSwing, g.armRYaw, g.armRRaise));
  const cotD = mul(mul(ombroD, T(0, -DIM.braco * S, 0)), RX(g.elbowR));
  const ombroE = mul(mul(torso, T(-DIM.ombroX * S, DIM.ombroY * S, 0)), A3(g.armLSwing, -g.armLYaw, -g.armLRaise));
  const cotE = mul(mul(ombroE, T(0, -DIM.braco * S, 0)), RX(g.elbowL));
  return {
    F, torso, cab, autoUp, up,
    maoD: P(cotD, [0, -0.95 * S, 0]), maoE: P(cotE, [0, -0.95 * S, 0]),
    peito: P(torso, [0, 0.4 * S, 0]), cabeca: cab.p,
    joelhoD: add(F.p, mv(RR, scl(pR.joelho.p, S))), joelhoE: add(F.p, mv(RR, scl(pL.joelho.p, S))),
    solaD: add(F.p, mv(RR, scl(pR.sola, S))),
    solaE: add(F.p, mv(RR, scl(pL.sola, S))),
    ombroDp: ombroD.p, ombroEp: ombroE.p, cotDp: cotD.p, cotEp: cotE.p,
    lowW, autoUp,
  };
}
export const fmt = (v) => `(${v.map((x) => x.toFixed(1)).join(', ')})`;
