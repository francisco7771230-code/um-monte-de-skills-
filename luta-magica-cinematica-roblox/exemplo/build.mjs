// build.mjs — concatena dados + r_rig + s_fx + d_ui + m_main em engine.luau
import fs from "node:fs";
import path from "node:path";
const HERE = import.meta.dirname;
const rd = (f) => fs.readFileSync(path.join(HERE, f), "utf8").replace(/^\uFEFF/, "").replace(/\r\n/g, "\n");
function wrap(nome, arquivo) {
  return `local ${nome} = (function()\n${rd(arquivo)}\nend)()\n`;
}
const partes = [
  "--!nocheck\n-- ============================================================================\n--  MOTOR DA LUTA MAGICA (gerado por build.mjs: dados + rig + fx + ui + main)\n-- ============================================================================\n",
  wrap("DADOS", "dados.luau"),
  wrap("Rig", "src/r_rig.luau"),
  wrap("FX", "src/s_fx.luau"),
  wrap("UI", "src/d_ui.luau"),
  rd("src/m_main.luau"),
];
const out = partes.join("\n");
fs.writeFileSync(path.join(HERE, "engine.luau"), out.replace(/\n/g, "\r\n"), "utf8");
console.log("engine.luau", out.length, "bytes,", out.split("\n").length, "linhas");
