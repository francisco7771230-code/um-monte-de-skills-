// sync.mjs — sincroniza o studio_id atual do Studio em todos os scripts/args e (opcional) reabre o Rubra.
// Uso: node sync.mjs [--abrir]
import { execFileSync, spawn } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
const HERE = import.meta.dirname;
const MCP = path.join(HERE, "studio_mcp.mjs");
function call(tool, args) {
	const out = execFileSync(process.execPath, [MCP, "call", tool, JSON.stringify(args)], { encoding: "utf8", timeout: 180000 });
	try {
		const j = JSON.parse(out);
		return { ok: !j.isError, txt: (j.content || []).map((x) => x.text || "").join("\n") };
	} catch { return { ok: false, txt: out.slice(0, 400) }; }
}
const l = call("list_roblox_studios", {});
let sid = null;
try { sid = JSON.parse(l.txt).studios?.[0]?.id || null; } catch {}
if (!sid) { console.log("sem studio_id:", l.txt.slice(0, 300)); process.exit(1); }
const sidFile = path.join(HERE, "mcp", "sid.txt");
const old = fs.existsSync(sidFile) ? fs.readFileSync(sidFile, "utf8").trim() : "";
console.log(`sid atual=${sid} (antigo=${old})`);
if (old && old !== sid) {
	const walk = (d) => {
		for (const e of fs.readdirSync(d, { withFileTypes: true })) {
			const p = path.join(d, e.name);
			if (e.isDirectory()) { if (!/magia|estudo|node_modules/i.test(e.name)) walk(p); continue; }
			if (!/\.(mjs|json|txt|luau|ps1)$/.test(e.name)) continue;
			const c = fs.readFileSync(p, "utf8");
			if (c.includes(old)) { fs.writeFileSync(p, c.split(old).join(sid), "utf8"); console.log("  atualizado:", path.relative(HERE, p)); }
		}
	};
	walk(HERE);
	// skill scripts copiados também
	const sk = "C:\\Users\\Francisco\\.config\\opencode\\skills\\luta-magica-cinematica-roblox\\scripts";
	if (fs.existsSync(sk)) for (const f of fs.readdirSync(sk)) {
		const p = path.join(sk, f);
		const c = fs.readFileSync(p, "utf8");
		if (c.includes(old)) { fs.writeFileSync(p, c.split(old).join(sid), "utf8"); console.log("  skill:", f); }
	}
}
fs.writeFileSync(sidFile, sid, "utf8");
// args padrão
const mcpDir = path.join(HERE, "mcp");
const put = (n, o) => fs.writeFileSync(path.join(mcpDir, n), JSON.stringify(o), "utf8");
put("play.json", { studio_id: sid, is_start: true });
put("stop.json", { studio_id: sid, is_start: false });
put("save.json", { studio_id: sid });
put("console.json", { studio_id: sid, datamodel_type: "Client", tail: 40 });
put("console_edit.json", { studio_id: sid, datamodel_type: "Edit", tail: 40 });
put("empty.json", {});
put("estado.json", { studio_id: sid });
if (process.argv.includes("--abrir")) {
	const place = process.argv[process.argv.indexOf("--abrir") + 1] || "C:\\Users\\Francisco\\AppData\\Local\\Real\\workspace\\Animacoes\\Magia\\RubraVsColosso.rbxl";
	for (let i = 0; i < 8; i++) {
		const r = call("open_place", { studio_id: sid, file_path: place });
		console.log("open_place:", r.ok ? r.txt.slice(0, 200) : r.txt.slice(0, 200));
		if (r.ok) break;
		await new Promise((z) => setTimeout(z, 2000));
	}
}
