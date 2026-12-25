// estudar.mjs — abre cada .rbxl no Studio via MCP, roda q_estudo.luau, grava resumo e fecha.
// Uso: node estudar.mjs <arquivo1.rbxl> [arquivo2...]
//       node estudar.mjs --abrir "C:\...\RubraVsColosso.rbxl"
import { spawn } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const HERE = import.meta.dirname;
const MCP = path.join(HERE, "studio_mcp.mjs");
const SCRIPT = fs.readFileSync(path.join(HERE, "mcp", "q_estudo.luau"), "utf8").replace(/^\uFEFF/, "");
const OUTDIR = path.join(HERE, "estudo");
fs.mkdirSync(OUTDIR, { recursive: true });

function mcpCall(tool, args) {
	return new Promise((resolve, reject) => {
		const child = spawn(process.execPath, [MCP, "call", tool, JSON.stringify(args)], { stdio: ["ignore", "pipe", "pipe"] });
		let out = "", err = "";
		child.stdout.on("data", (d) => (out += d.toString("utf8")));
		child.stderr.on("data", (d) => (err += d.toString("utf8")));
		child.on("close", () => {
			try {
				const j = JSON.parse(out);
				const txt = (j.content || []).map((x) => (x.type === "text" ? x.text : "[" + x.type + "]")).join("\n");
				resolve({ ok: !j.isError, txt, raw: j });
			} catch { resolve({ ok: false, txt: "PARSE FAIL: " + out.slice(0, 300) + err.slice(0, 300) }); }
		});
	});
}
async function sidAtual() {
	const r = await mcpCall("list_roblox_studios", {});
	try { const j = JSON.parse(r.txt); return j.studios?.[0]?.id || null; } catch { return null; }
}

const argv = process.argv.slice(2);
if (argv[0] === "--abrir") {
	const sid = await sidAtual();
	const r = await mcpCall("open_place", { studio_id: sid, file_path: argv[1] });
	console.log("ABRIR:", r.ok ? "ok" : r.txt.slice(0, 400));
	process.exit(0);
}

async function fechar() {
	const s = await sidAtual();
	const clicador = spawn("powershell", ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", path.join(HERE, "nao_salvar.ps1")], { stdio: "ignore" });
	const r = await mcpCall("close_place", { studio_id: s });
	try { clicador.kill(); } catch {}
	await new Promise((z) => setTimeout(z, 1200));
	return r;
}
for (const arq of argv) {
	const base = path.basename(arq).replace(/[^A-Za-z0-9_-]+/g, "_").slice(0, 60);
	await mcpCall("save_place", { studio_id: await sidAtual() });
	let sid = await sidAtual();
	let r = await fechar();
	for (let i = 0; i < 6; i++) {
		await new Promise((z) => setTimeout(z, 1200));
		sid = await sidAtual();
		if (!sid) continue;
		r = await mcpCall("open_place", { studio_id: sid, file_path: arq });
		if (r.ok) break;
		if (!/already open/i.test(r.txt)) break;
		await mcpCall("close_place", { studio_id: sid });
	}
	if (!r.ok) { console.log("FALHA abrir " + arq + ": " + r.txt.slice(0, 300)); continue; }
	// espera o place carregar
	let pronto = false;
	for (let i = 0; i < 20; i++) {
		const st = await mcpCall("get_studio_state", { studio_id: sid });
		if (st.ok && /Edit/.test(st.txt)) { pronto = true; break; }
		await new Promise((z) => setTimeout(z, 1500));
	}
	r = await mcpCall("execute_luau", { studio_id: sid, datamodel_type: "Edit", code: SCRIPT, timeout: 120 });
	const txt = r.txt;
	fs.writeFileSync(path.join(OUTDIR, base + ".txt"), txt, "utf8");
	console.log("=== " + path.basename(arq) + " ===\n" + txt.slice(0, 2600));
	r = await fechar();
}
await fechar();
let sid = await sidAtual();
let r;
for (let i = 0; i < 5; i++) {
	r = await mcpCall("open_place", { studio_id: sid, file_path: path.join(HERE, "..", "..", "Real", "workspace", "Animacoes", "Magia", "RubraVsColosso.rbxl") });
	if (r.ok) break;
	await new Promise((z) => setTimeout(z, 1500));
	sid = await sidAtual();
}
console.log("REABRIR RubraVsColosso:", r.ok ? "ok" : r.txt.slice(0, 300));
