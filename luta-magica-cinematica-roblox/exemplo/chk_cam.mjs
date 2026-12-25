// chk_cam.mjs — valida TODOS os planos (amostragem 20 Hz) contra pilares, torre e chão.
import { CAM, CUTS } from "./cor_cam.mjs";
const P = [
	{ x: -13.5, z: -6.5, r: 2.9, nome: "P1" }, { x: 13.5, z: -6.5, r: 2.9, nome: "P2" },
	{ x: -16, z: 8, r: 2.9, nome: "P3" }, { x: 16, z: 8, r: 2.9, nome: "P4" },
	{ x: 0, z: -19, r: 7.0, nome: "Torre" },
];
const D = Math.PI / 180;
const EASE = { lin: (u) => u, io: (u) => (u < 0.5 ? 4 * u ** 3 : 1 - (-2 * u + 2) ** 3 / 2), in: (u) => u ** 3, out: (u) => 1 - (1 - u) ** 3, outq: (u) => 1 - (1 - u) ** 5, out4: (u) => 1 - (1 - u) ** 4, inq: (u) => u * u, outb: (u) => { const c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * (u - 1) ** 3 + c1 * (u - 1) ** 2; }, sm: (u) => u * u * (3 - 2 * u), hold: () => 0 };
const B0 = {}, B1 = {};
for (let i = 0; i < CUTS.length; i++) for (let j = 0; j < CAM.length; j++) if (Math.abs(CAM[j].t - CUTS[i]) < 1e-6) { if (B0[i] === undefined) B0[i] = j; B1[i] = j; }
function poseCam(t) {
	let p = 0;
	for (let i = 0; i < CUTS.length; i++) if (t >= CUTS[i]) p = i;
	const a = B1[p] ?? 0, b = B0[p + 1] ?? CAM.length - 1;
	const ka = CAM[a];
	if (b <= a || t <= ka.t) return ka;
	for (let j = a; j < b; j++) {
		const c0 = CAM[j], c1 = CAM[j + 1];
		if (t <= c1.t) {
			const u = Math.min(1, Math.max(0, (t - c0.t) / Math.max(c1.t - c0.t, 1e-6)));
			const e = (EASE[c1.ease] || EASE.io)(u);
			const m = (k) => c0[k] + (c1[k] - c0[k]) * e;
			return { tx: m("tx"), ty: m("ty"), tz: m("tz"), az: m("az"), el: m("el"), dist: m("dist") };
		}
	}
	return CAM[b];
}
function segDist(ax, az, bx, bz, px, pz) {
	const dx = bx - ax, dz = bz - az, L = dx * dx + dz * dz;
	let t = L ? ((px - ax) * dx + (pz - az) * dz) / L : 0;
	t = Math.max(0, Math.min(1, t));
	return Math.hypot(ax + dx * t - px, az + dz * t - pz);
}
const DUR = CAM[CAM.length - 1].t;
let erros = 0;
const porPlano = {};
for (let t = 0; t <= DUR; t += 0.05) {
	const k = poseCam(t);
	const pos = [k.tx + Math.sin(k.az * D) * Math.cos(k.el * D) * k.dist, k.ty + Math.sin(k.el * D) * k.dist, k.tz + Math.cos(k.az * D) * Math.cos(k.el * D) * k.dist];
	const pi = CUTS.reduce((acc, c, i) => (t >= c - 1e-6 ? i : acc), 0);
	for (const p of P) {
		const alvoNoPilar = Math.hypot(k.tx - p.x, k.tz - p.z) < 3.5;
		const dc = Math.hypot(pos[0] - p.x, pos[2] - p.z);
		const dl = segDist(pos[0], pos[2], k.tx, k.tz, p.x, p.z);
		const camInP = dc < p.r + 1.2 && pos[1] < 18;
		const losBlocked = !alvoNoPilar && dl < p.r - 0.2 && Math.min(pos[1], k.ty) < 16.5;
		const chao = pos[1] < 1.6;
		if (camInP || losBlocked || chao) {
			if (!porPlano[pi]) porPlano[pi] = { q: 0, ex: "" };
			porPlano[pi].q++;
			porPlano[pi].ex = `t=${t.toFixed(2)} ${p.nome} pos=(${pos.map((v) => v.toFixed(1)).join(",")}) dc=${dc.toFixed(1)} dl=${dl.toFixed(1)}${camInP ? " CAM" : ""}${losBlocked ? " LOS" : ""}${chao ? " CHAO" : ""}`;
			erros++;
		}
	}
}
const planos = ["S1 estabelecer", "S2 orbes", "S3 rugido", "S4 salto+esmagar", "S5 carga", "S6 feixe", "S7 ajoelhado", "S8 tracking pedra", "S9 pilar", "S10 nova", "S11 julgamento low", "S12 wide julgamento", "S13 torre", "S14 vitoria"];
for (let i = 0; i < CUTS.length; i++) console.log(`S${i + 1} (${planos[i] || ""}): ${porPlano[i] ? "PROBLEMA x" + porPlano[i].q + " -> " + porPlano[i].ex : "ok"}`);
console.log(erros === 0 ? "TODOS OS PLANOS OK" : "TOTAL AMOSTRAS COM PROBLEMA: " + erros);
