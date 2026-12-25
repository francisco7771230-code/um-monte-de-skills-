# Validação no Studio (MCP) — fluxo testado

Ferramentas de apoio em `scripts/` (copiadas do ambiente onde o projeto rodou). Ajuste caminhos/IDs ao seu ambiente.

## 1. Pré-requisitos
- Roblox Studio aberto com o place (aqui `Place1`, `studio_id` obtido em `list_roblox_studios`).
- MCP embutido do Studio acessível por `C:\Users\<você>\AppData\Local\Roblox\mcp.bat` (o `studio_mcp.mjs` fala JSON-RPC por stdin/stdout com ele).
- Pasta de trabalho temporária com `mcp\sid.txt` (contém o `studio_id`), `mcp\play.json`, `mcp\stop.json`.

`scripts/studio_mcp.mjs`:
```
node studio_mcp.mjs list                       # ferramentas disponíveis
node studio_mcp.mjs schema <tool>              # schema da ferramenta
node studio_mcp.mjs call <tool> '<json>'       # chamada direta
node studio_mcp.mjs call <tool> @arquivo.json  # JSON grande via arquivo (evita quoting do shell)
```
Ferramentas úteis: `execute_luau` (rode em Edit/Client/Server), `multi_edit`, `inspect_instance`, `start_stop_play`, `get_console_output`, `screen_capture`, `get_studio_state`, `save_place`, `script_read`, `script_grep`.

`scripts/luau.mjs`: executa um arquivo `.luau` em um DataModel e imprime o retorno:
```
node luau.mjs Edit   consulta.luau 60
node luau.mjs Client consulta.luau 30
```
O retorno é o valor final do chunk (`return ...`), não `print`.

## 2. Construir a arena (primeira vez, no Edit)
1. Escreva `arena_magia.luau` (construtor idempotente: apaga `Workspace.ArenaMagia` se existir e recria; `Chao` com topo em y=0; `Lajotas` 36; `Pilares` 4 em (−13,5,0,−6,5), (13,5,0,−6,5), (−16,0,8), (16,0,8) — tambores r=1,9 a cada 3 studs, runa neon em y=10,5, capitel em y=17; `Torre/TorreCentral` em T0=(0,0,−19); `Cristais` 8 aglomerados (r=24/29) + 4 braseiros (r=17,5); `Ruinas`; eclipse `Lua` em (0,165,−265); `SpawnOculto`; iluminação noturna).
2. `execute_luau` (Edit) com o código do construtor (divida em pedaços < ~12 KB se necessário).
3. Confira com `q_arena.luau` (lista pastas, posições dos pilares e cristais).

## 3. Enviar o engine
- `node gerar.mjs` → `dados.luau`.
- `node build.mjs` → `engine.luau` (dados + rig + fx + ui + main).
- `node send.mjs full` → **zera** o `Source` do `StarterPlayer.StarterPlayerScripts.MagiaEngine` (via `execute_luau` Edit) e faz `multi_edit` com `old_string: ""` e `new_string: engine`. (Sem zerar, o Studio acrescenta e o script duplica.)
- Verifique sintaxe: `luau.mjs Edit q_sintaxe.luau` (carrega `loadstring(src)` e retorna `SINTAXE OK` ou o erro).
- `send.mjs tail <marcador>` troca do marcador até o fim (usando `engine_old.luau` como anterior) e `send.mjs edit a.luau b.luau` troca um trecho exato — mais leve para iterações.

### Consultas úteis (Edit)
```lua
-- fonte única?
local s = game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("MagiaEngine")
local src = s.Source
local c, i = 0, 1
while true do local j = string.find(src, "--!nocheck", i, true); if not j then break end; c += 1; i = j + 1 end
return "len=" .. #src .. " ocorrencias=" .. c
```
```lua
-- propriedades válidas de ParticleEmitter
local p = Instance.new("ParticleEmitter")
local out = {}
for _, n in ipairs({"Shape","ShapeRadius","ShapeLength","ShapeStyle","ShapeInOut"}) do
  local ok = pcall(function() local _ = p[n] end); out[#out+1] = n .. "=" .. (ok and "OK" or "X")
end
return table.concat(out, " ")
```

## 4. Playtest e observação
```
node studio_mcp.mjs call start_stop_play @mcp\play.json     # {"studio_id":"...","is_start":true}
node monitor.mjs <pasta_saida> <iteracoes> <intervalo_ms>   # estado + screenshots (m00.png, m01.png...)
node studio_mcp.mjs call start_stop_play @mcp\stop.json     # parar
```
`monitor.mjs` consulta `q_magia.luau` no Client e tira screenshot com `shot.mjs`:
```
estado=luta t=6.51 vfx=95 atores=2 cam=8.7,9.0,-13.2 fov=50.1 | rubra=-2.0,6.8,8.4 colosso=1.5,5.8,-6.3 | vidaR=100 vidaC=46 | cardIni=false cardFim=false botao=true
```
- `q_magia.luau` lê atributos `Estado`, `TAnim`, `VFX` de `MagiaUI`, posições dos Torsos, `Valor` das barras e visibilidade de cards/botão.
- Use intervalo 150–250 ms; um ciclo completo (standoff 2,4 s + luta ~16 s + fim 3,4 s + parado 2,4 s) dura ~25 s. Monitore **2 ciclos** para confirmar loop/reset.
- Para pegar um instante específico, faça um loop de consultas rápidas até `TAnim >= alvo` e então `shot.mjs`.
- **Console**: `node studio_mcp.mjs call get_console_output @mcp\console.json` com `{"studio_id":"...","datamodel_type":"Client","tail":60}`. O log costuma vir vazio depois que o playtest para; leia durante/após a sessão. Procure por `[Magia] evento ...` e `[Magia] erro no quadro:` — erros em `pcall` não derrubam a cena, mas aparecem aí.
- `get_studio_state` com `{"studio_id":"..."}` informa o modo (Edit/Play) e DataModels disponíveis. Se aparecer `Client datamodel is not available in Edit mode`, o playtest caiu/reiniciou: verifique o estado, aguarde e recomece.

### Diagnóstico típico (tabela)
| Sintoma no log | Causa | Correção |
|---|---|---|
| `attempt to index nil with 'rubra'` em `UI.reset` | `UI.criar()` não foi chamado | chamar antes de `irParaParado()`/`UI.reset` |
| `attempt to call a nil value` em `UI.vida` | `UI.vida` removida/não definida no módulo | definir `function UI.vida(lado, pct)` |
| `ShapeRadius is not a valid member` | propriedade inexistente | remover/pcall (ver seção 3) |
| `attempt to perform arithmetic (sub) on nil` em `arremesso/rebater` | evento de 3 campos | usar `a1` como tempo-alvo |
| `erro no quadro` repetido | bug em `quadro` (ex.: partícula inválida no `FX.tick`) | ler a mensagem, corrigir e reenviar; o `pcall` limita a 4 warns |
| script duplicado / lógica rodando 2× | `multi_edit` com `old_string:""` sem limpar | `send.mjs full` (zera Source) |
| prints de erro de `q_magia` (`invalid argument #14 to 'format'`) | boolean em `%s` | `tostring(...)` em tudo que for boolean |

## 5. Revisão visual por screenshots
Após rodar, abra as imagens (`m00.png`…) e avalie:
1. **Enquadramento**: algum pilar, ruína, escombro ou domo de escudo bloqueia os lutadores? A silhueta dos dois é legível? A câmera está baixa/alta demais?
2. **Escala/pose**: os pés estão no chão (ou deitado corretamente)? Braços/mãos apontam para onde o VFX nasce?
3. **UI**: textos visíveis (título, nomes, dica, botão "MAGIA!", card final)? Barras de vida caindo nos momentos certos? Letterbox presente na luta e ausente no card inicial?
4. **VFX**: o impacto tem flash + bola + anel + destroços? Fumaça/poeira continuam após o clarão? Excesso de brilho cobrindo os personagens?
5. **Ritmo**: os planos têm duração variada? Há pausa após impactos grandes?

## 6. Verificação geométrica de câmera (antes do playtest)
Calcule a posição de cada chave de `CAM` e teste contra os obstáculos da arena:
```js
const pos = (c) => [c.tx + Math.sin(c.az*Math.PI/180)*Math.cos(c.el*Math.PI/180)*c.dist, c.ty + Math.sin(c.el*Math.PI/180)*c.dist, c.tz + Math.cos(c.az*Math.PI/180)*Math.cos(c.el*Math.PI/180)*c.dist];
// pilares: [(-13.5,-6.5),(13.5,-6.5),(-16,8),(16,8)] raio ~2.5, altura ~20
// para cada plano: distância da câmera ao pilar e distância do segmento câmera→alvo ao eixo do pilar (ignorando y>20)
```
Critério prático: câmera a menos de ~6 studs de um pilar com o pilar entre câmera e alvo → troque o `az`/`dist`; linha de visada passando a menos de ~3,5 studs do eixo de um pilar (com câmera y < 20) → reposicione. Evite também mirar através da torre (`x≈0, z≈−19`).

## 7. Salvar
- `save_place` (`{"studio_id":"..."}`) — **só salva**, não publica. Faça depois de validar (a arena e o `MagiaEngine` ficam no place).
- Não apague o place, não faça upload de assets, não feche o Studio.

## 8. Roteiro de teste mínimo (2 ciclos)
1. Estado `parado`, `cardIni=true`, `vidaC=100`, `vfx=0`, câmera no establishing.
2. Auto-start (~2,4 s) → `luta t=0`; letterbox visível; card some.
3. `t≈2.3–2.9` orbes; `vidaC` 93 → 86 → 78.
4. `t≈3.6–4.0` escudo/rugido.
5. `t≈4.3` teleporte; `t≈4.9` esmagamento (vidaC 78).
6. `t≈5.5–6.0` feixe; `vidaC` 70 → 62 → 53 → 46.
7. `t≈6.4–7.2` pedra/rebote/pilar.
8. `t≈7.9–8.4` salto 2 + nova; `vidaC=30`; slow-mo perceptível.
9. `t≈9.1` queda (`24`); `t≈9.35/9.56/9.76` relâmpagos (`21/16/12`); `t≈10.0` julgamento (`0`, slow-mo).
10. `t≈10.45–11.6` torre desaba + poeiras.
11. `t≈11.45` card final "RUBRA VENCEU!"; `t=14.6` → `estado=fim`; ~3,4 s depois → `parado` com card inicial, arena restaurada (pilares/torre de volta), `vfx=0`; ~2,4 s depois → novo ciclo.
