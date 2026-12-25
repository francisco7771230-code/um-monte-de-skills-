// Captura screenshot do Studio via MCP e grava PNG.
// Uso: node shot.mjs <Client|Edit> <capture_id> <saida.png> [--cam x y z --look x y z]
import { execFileSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";
const HERE = import.meta.dirname;
const SID = fs.readFileSync(path.join(HERE, "mcp", "sid.txt"), "utf8").trim();
const a = process.argv.slice(2);
const [dm, name, out] = a;
const args = { studio_id: SID, datamodel_type: dm, capture_id: name };
const ci = a.indexOf("--cam"), li = a.indexOf("--look");
if (ci >= 0) args.camera_position = a.slice(ci + 1, ci + 4).map(Number);
if (li >= 0) args.look_at_position = a.slice(li + 1, li + 4).map(Number);
const argsFile = path.join(HERE, "mcp", "shot_args.json");
fs.writeFileSync(argsFile, JSON.stringify(args));
let raw = "";
try {
	raw = execFileSync(process.execPath, [path.join(HERE, "studio_mcp.mjs"), "call", "screen_capture", "@" + argsFile], { encoding: "utf8", maxBuffer: 64 * 1024 * 1024, timeout: 120000 });
} catch (e) { raw = String(e.stdout || "") + String(e.stderr || ""); }
try {
	const j = JSON.parse(raw);
	const c = j.content || [];
	let saved = false;
	for (const it of c) {
		if (it.type === "image") { fs.writeFileSync(out, Buffer.from(it.data, "base64")); saved = true; }
		else if (it.type === "text") console.log(it.text.slice(0, 400));
	}
	if (j.isError) console.log("isError=true");
	console.log(saved ? "IMG " + out + " " + fs.statSync(out).size : "sem imagem");
} catch (e) { console.log("RAW", raw.slice(0, 400)); }
