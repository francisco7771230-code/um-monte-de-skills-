// Executa Luau no Studio aberto via MCP.
// Uso: node luau.mjs Edit arquivo.luau [timeout]
//      node luau.mjs Client arquivo.luau [timeout]   (ou Server)
import { execFileSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
const HERE = import.meta.dirname;
const MCP = path.join(HERE, "studio_mcp.mjs");
const SID_FILE = path.join(HERE, "mcp", "sid.txt");
const SID = fs.existsSync(SID_FILE) ? fs.readFileSync(SID_FILE, "utf8").trim() : "39d367fe-bff9-48e5-93d7-f03075999f6c";

const [dm, file, tmo] = process.argv.slice(2);
const code = fs.readFileSync(file, "utf8").replace(/^\uFEFF/, "");
const argsFile = path.join(HERE, "mcp", "args.json");
fs.writeFileSync(argsFile, JSON.stringify({ studio_id: SID, datamodel_type: dm || "Edit", code, timeout: Number(tmo || 120) }));
try {
	const out = execFileSync(process.execPath, [MCP, "call", "execute_luau", "@" + argsFile], { encoding: "utf8", maxBuffer: 32 * 1024 * 1024, timeout: 600000 });
	// extrai o texto do resultado MCP
	let txt = out;
	try {
		const j = JSON.parse(out);
		const c = j.content || [];
		txt = c.map((x) => (x.type === "text" ? x.text : "[" + x.type + "]")).join("\n");
	} catch {}
	console.log(txt);
} catch (e) {
	console.log("ERRO:", String(e.stdout || "") + String(e.stderr || "") + String(e.message || ""));
}
