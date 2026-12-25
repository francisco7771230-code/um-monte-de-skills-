// ============================================================================
//  gerar.mjs — gera dados.luau (canais com easing por segmento, câmera, eventos)
//  + confere a FK (pés no chão, mãos, contatos) imprimindo uma tabela de sanidade
// ============================================================================
import fs from 'node:fs';
import path from 'node:path';
import { derivar, avaliar, esqueleto, fmt } from './lib.mjs';
import { RUBRA_BASE, RUBRA_DEF, RUBRA_FRAMES } from './cor_rubra.mjs';
import { COLOSSO_BASE, COLOSSO_DEF, COLOSSO_FRAMES } from './cor_colosso.mjs';
import { CAM, CUTS, WSC, WARPS } from './cor_cam.mjs';
import { EV } from './cor_eventos.mjs';

const HERE = import.meta.dirname;
const DUR = 14.6;

const R = derivar(RUBRA_DEF, RUBRA_FRAMES, DUR);
const C = derivar(COLOSSO_DEF, COLOSSO_FRAMES, DUR);

// valida eventos e warps dentro da duração
for (const e of EV) if (e[0] < 0 || e[0] > DUR) throw new Error('EV fora da duração: ' + JSON.stringify(e));
for (const w of WARPS) if (w.t < 0 || w.t > DUR) throw new Error('WARP fora: ' + JSON.stringify(w));
for (const w of WSC) if (w.t < 0 || w.t > DUR) throw new Error('WSC fora: ' + JSON.stringify(w));
if (EV.some((e) => e[1] === 'fim' && e[0] !== DUR)) console.log('AVISO: fim != DUR');

// ---------------- FK: sanidade ----------------
function rk(t) { return esqueleto(avaliar(R, t), RUBRA_BASE, 0, 0.95); }
function ck(t) { return esqueleto(avaliar(C, t), COLOSSO_BASE, 180, 1.8); }
const baixo = (E) => Math.min(E.solaD[1], E.solaE[1], E.joelhoD[1], E.joelhoE[1]);
function linha(nome, E, extra) {
  console.log(`${nome.padEnd(14)} F=${fmt(E.F.p)} cab=${fmt(E.cabeca)} mD=${fmt(E.maoD)} mE=${fmt(E.maoE)} peito=${fmt(E.peito)} joelhos=${fmt(E.joelhoD)}/${fmt(E.joelhoE)} min=${baixo(E).toFixed(2)} auto=${E.autoUp.toFixed(2)} ${extra || ''}`);
}
console.log('=== RUBRA (base ' + RUBRA_BASE + ', S=0.95) ===');
for (const t of [0, 1.0, 2.3, 2.6, 3.0, 3.58, 3.7, 4.16, 4.29, 4.32, 4.9, 5.1, 5.46, 5.8, 6.04, 6.3, 6.46, 6.64, 6.82, 7.0, 7.72, 8.1, 8.36, 8.42, 8.7, 9.12, 9.36, 9.6, 9.85, 9.97, 10.02, 10.3, 10.7, 11.1, 11.4, 11.64, 11.8, 12.0, 13.0, 14.6]) linha('R ' + t.toFixed(2), rk(t));
console.log('=== COLOSSO (base ' + COLOSSO_BASE + ', S=1.8) ===');
for (const t of [0, 1.0, 2.3, 2.62, 2.8, 2.95, 3.16, 3.5, 3.68, 4.0, 4.44, 4.52, 4.6, 4.7, 4.8, 4.88, 4.92, 4.96, 5.2, 5.4, 5.48, 5.66, 5.9, 6.04, 6.12, 6.26, 6.4, 6.48, 6.52, 6.7, 7.05, 7.4, 7.64, 7.8, 7.88, 8.0, 8.1, 8.28, 8.42, 8.47, 8.6, 8.82, 9.02, 9.06, 9.16, 9.3, 9.4, 9.8, 10.02, 10.08, 10.3, 10.6, 12.0]) linha('C ' + t.toFixed(2), ck(t));

// checagens automáticas
let problemas = 0;
for (let t = 0; t <= DUR; t += 0.01) {
  const r = rk(t);
  if (baixo(r) < 0.3) { problemas++; if (problemas < 14) console.log('!! Rubra baixa demais t=' + t.toFixed(2) + ' min=' + baixo(r).toFixed(2)); }
  const c = ck(t);
  const ge = avaliar(C, t).groundEnv;
  if (ge > 0.98) {
    const m = Math.min(c.solaD[1], c.solaE[1]);
    if (m < -0.05 || m > 0.05) { problemas++; if (problemas < 14) console.log('!! Colosso auto-ground errado t=' + t.toFixed(2) + ' m=' + m.toFixed(2)); }
    const jm = Math.min(c.joelhoD[1], c.joelhoE[1]);
    if (jm < 0.55) { problemas++; if (problemas < 14) console.log('!! Colosso joelho no chão (ge=1) t=' + t.toFixed(2) + ' jm=' + jm.toFixed(2)); }
  } else if (ge < 0.02) {
    const h = Math.min(c.maoD[1], c.maoE[1]), j = Math.min(c.joelhoD[1], c.joelhoE[1]), s = Math.min(c.solaD[1], c.solaE[1]), e = Math.min(c.cotDp[1], c.cotEp[1]);
    if (h < 0.5 || j < 0.45 || s < -0.05 || e < 0.45 || c.cabeca[1] < 0.7 || c.F.p[1] < 0.5) {
      problemas++;
      if (problemas < 14) console.log(`!! Colosso enterrado t=${t.toFixed(2)} mao=${h.toFixed(2)} joelho=${j.toFixed(2)} sola=${s.toFixed(2)} cot=${e.toFixed(2)} cab=${c.cabeca[1].toFixed(2)} F=${c.F.p[1].toFixed(2)}`);
    }
  }
}
console.log(problemas ? `>>> ${problemas} amostras com problema` : '>>> FK ok (nenhum problema automático)');

// ---------------- saída Luau ----------------
const n = (v) => { const r = Math.round(v * 1000) / 1000; return String(Object.is(r, -0) ? 0 : r); };
const q = (s) => '"' + s + '"';
function canaisLuau(tab) {
  const linhas = [];
  for (const c of Object.keys(tab)) {
    const ks = tab[c].map(([t, v, e]) => `{${n(t)},${n(v)},${q(e)}}`).join(',');
    linhas.push(`\t\t${c} = {${ks}},`);
  }
  return `{\n${linhas.join('\n')}\n\t}`;
}
const camL = CAM.map((c) => `{${n(c.t)},${n(c.tx)},${n(c.ty)},${n(c.tz)},${n(c.az)},${n(c.el)},${n(c.dist)},${n(c.fov)},${q(c.ease)}}`).join(',\n\t');
const wscL = WSC.map((w) => `{${n(w.t)},${n(w.dur)},${n(w.amp)},${n(w.roll)},${n(w.fov)}}`).join(',');
const warpsL = WARPS.map((w) => `{${n(w.t)},${n(w.fre)},${n(w.slow ? w.slow[0] : 0)},${n(w.slow ? w.slow[1] : 0)}}`).join(',');
const evL = EV.map((e) => '{' + [n(e[0]), q(e[1]), ...e.slice(2).map(n)].join(',') + '}').join(',\n\t');
const out = `-- ============================================================================
--  DADOS (gerado por gerar.mjs — não editar à mão)
--  R = Rubra (S=0.95, base ${RUBRA_BASE.join(',')}); C = Colosso (S=1.8, base ${COLOSSO_BASE.join(',')})
--  chaves: { t, valor, easeDeChegada } — hits e clímax em WARPS
-- ============================================================================
return {
	DUR = ${DUR},
	RUBRA_BASE = Vector3.new(${RUBRA_BASE.join(', ')}),
	COLOSSO_BASE = Vector3.new(${COLOSSO_BASE.join(', ')}),
	R = ${canaisLuau(R)},
	C = ${canaisLuau(C)},
	CAM = {
	${camL},
	},
	CUTS = { ${CUTS.map(n).join(', ')} },
	WSC = { ${wscL} },
	WARPS = { ${warpsL} },
	EV = {
	${evL},
	},
}
`;
fs.writeFileSync(path.join(HERE, 'dados.luau'), out.replace(/\n/g, '\r\n'), 'utf8');
console.log('dados.luau escrito:', out.length, 'bytes,', EV.length, 'eventos,', CAM.length, 'quadros de câmera');
