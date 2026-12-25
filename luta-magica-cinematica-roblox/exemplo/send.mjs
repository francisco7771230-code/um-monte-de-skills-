// send.mjs — envia engine.luau ao Studio (LocalScript MagiaEngine)
// uso: node send.mjs first            (cria/sobrescreve a partir de old vazio)
//      node send.mjs tail <marcador>  (troca do marcador até o fim, usando engine_old.luau)
//      node send.mjs edit <oldFile> <newFile>  (troca exata de trechos)
import fs from "node:fs";
import path from "node:path";
import { execFileSync } from "node:child_process";
const HERE = import.meta.dirname;
const TMP = "C:/Users/Francisco/AppData/Local/Temp/opencode/anims";
const SID = fs.readFileSync(path.join(TMP, "mcp", "sid.txt"), "utf8").trim();
const rd = (f) => fs.readFileSync(f, "utf8").replace(/^\uFEFF/, "").replace(/\r\n/g, "\n");
const src = rd(path.join(HERE, "engine.luau"));
const modo = process.argv[2] || "full";
const args = { studio_id: SID, datamodel_type: "Edit", file_path: "game.StarterPlayer.StarterPlayerScripts.MagiaEngine" };
if (modo === "full") {
  // limpa o Source antes (old_string vazio APPENDA no Studio)
  const clearFile = path.join(TMP, "mcp", "clear.json");
  fs.writeFileSync(clearFile, JSON.stringify({ studio_id: SID, datamodel_type: "Edit", code: 'local s = game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("MagiaEngine"); if s then s.Source = "" end; return "limpo"', timeout: 30 }));
  const r = execFileSync(process.execPath, [path.join(TMP, "studio_mcp.mjs"), "call", "execute_luau", "@" + clearFile], { encoding: "utf8", maxBuffer: 16 * 1024 * 1024 });
  if (/"isError":\s*true/.test(r)) throw new Error("falha ao limpar: " + r.slice(0, 400));
  args.className = "LocalScript";
  args.edits = [{ old_string: "", new_string: src }];
} else if (modo === "tail") {
  const marcador = process.argv[3] || "local erros = 0";
  const old = rd(path.join(HERE, "engine_old.luau"));
  const i = src.lastIndexOf(marcador), j = old.lastIndexOf(marcador);
  if (i < 0 || j < 0) throw new Error("marcador nao encontrado");
  args.edits = [{ old_string: old.slice(j), new_string: src.slice(i) }];
} else if (modo === "edit") {
  const a = rd(process.argv[3]), b = rd(process.argv[4]);
  args.edits = [{ old_string: a, new_string: b }];
} else throw new Error("modo?");
const f = path.join(TMP, "mcp", "me.json");
fs.writeFileSync(f, JSON.stringify(args));
const out = execFileSync(process.execPath, [path.join(TMP, "studio_mcp.mjs"), "call", "multi_edit", "@" + f], { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
console.log(out.slice(0, 1200));
const ok = !/"isError":\s*true/.test(out);
if (ok) fs.copyFileSync(path.join(HERE, "engine.luau"), path.join(HERE, "engine_old.luau"));
