// Cliente MCP stdio para o StudioMCP embutido. Uso:
//   node studio_mcp.mjs list
//   node studio_mcp.mjs call <tool> '<json>'   |  node studio_mcp.mjs call <tool> @arquivo.json
import { spawn } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const cmd = path.join(os.homedir(), "AppData/Local/Roblox/mcp.bat");
const child = spawn("cmd.exe", ["/c", cmd], { stdio: ["pipe", "pipe", "pipe"] });
let buf = "", id = 0;
const pending = new Map();
child.stdout.on("data", (d) => {
	buf += d.toString("utf8");
	let i;
	while ((i = buf.indexOf("\n")) >= 0) {
		const line = buf.slice(0, i).trim(); buf = buf.slice(i + 1);
		if (!line) continue;
		let msg; try { msg = JSON.parse(line); } catch { console.error("[non-json]", line.slice(0, 200)); continue; }
		if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
	}
});
child.stderr.on("data", (d) => process.stderr.write("[err] " + d.toString("utf8").slice(0, 500)));
child.on("exit", (c) => console.error("[mcp exit]", c));
const send = (method, params) => new Promise((res, rej) => {
	const myId = ++id;
	const t = setTimeout(() => { pending.delete(myId); rej(new Error("timeout " + method)); }, 120000);
	pending.set(myId, (m) => { clearTimeout(t); res(m); });
	child.stdin.write(JSON.stringify({ jsonrpc: "2.0", id: myId, method, params }) + "\n");
});
const notify = (method, params) => child.stdin.write(JSON.stringify({ jsonrpc: "2.0", method, params }) + "\n");

const [mode, a1, a2] = process.argv.slice(2);
try {
	const init = await send("initialize", { protocolVersion: "2025-03-26", capabilities: {}, clientInfo: { name: "opencode", version: "1.0" } });
	if (init.error) { console.log("INIT ERR", JSON.stringify(init.error)); process.exit(1); }
	notify("notifications/initialized", {});
	if (mode === "list") {
		const r = await send("tools/list", {});
		console.log((r.result?.tools || []).map((t) => t.name).join("\n"));
	} else if (mode === "schema") {
		const r = await send("tools/list", {});
		const t = (r.result?.tools || []).find((x) => x.name === a1);
		console.log(JSON.stringify(t || null, null, 1).slice(0, 6000));
	} else if (mode === "call") {
		const raw = a2.startsWith("@") ? fs.readFileSync(a2.slice(1), "utf8").replace(/^\uFEFF/, "") : a2;
		const args = JSON.parse(raw);
		const r = await send("tools/call", { name: a1, arguments: args });
		console.log(JSON.stringify(r.result ?? r.error, null, 1));
	} else if (mode === "raw") {
		const r = await send(a1, JSON.parse(a2 || "{}"));
		console.log(JSON.stringify(r, null, 1));
	}
} catch (e) { console.error("ERRO:", e.message); process.exitCode = 1; }
child.kill();
process.exit();
