// Monitora o playtest da Magia: estado da UI/atores + screenshots.
// Uso: node monitor.mjs <pasta_saida> <iteracoes> <intervalo_ms>
import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
const HERE = import.meta.dirname;
const [outDir, iterStr, intStr] = process.argv.slice(2);
fs.mkdirSync(outDir, { recursive: true });
const qfile = path.join(HERE, "mcp", "q_magia.luau");
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const run = (args) => { try { return execFileSync(process.execPath, args, { encoding: "utf8", maxBuffer: 16 * 1024 * 1024, timeout: 60000 }).trim(); } catch (e) { return "ERR " + String(e.stdout || "").slice(0, 120); } };
const t0 = Date.now();
const iters = Number(iterStr || 24), gap = Number(intStr || 200);
for (let i = 0; i < iters; i++) {
	const st = run([path.join(HERE, "luau.mjs"), "Client", qfile, "15"]);
	const t = ((Date.now() - t0) / 1000).toFixed(1);
	const nm = "m" + String(i).padStart(2, "0");
	const shot = run([path.join(HERE, "shot.mjs"), "Client", nm, path.join(outDir, nm + ".png")]);
	const okImg = shot.includes("IMG") ? "img" : "noimg";
	console.log(t.padStart(5) + "s " + okImg + " " + st.replace(/\s+/g, " "));
	await sleep(gap);
}
