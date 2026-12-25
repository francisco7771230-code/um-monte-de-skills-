# Arquitetura do motor (MagiaEngine)

Referência do projeto `Animacoes/Magia`. O `engine.luau` final é montado por `build.mjs` concatenando:

```
local DADOS = (function() <dados.luau> end)()
local Rig   = (function() <src/r_rig.luau> end)()
local FX    = (function() <src/s_fx.luau> end)()
local UI    = (function() <src/d_ui.luau> end)()
<src/m_main.luau>   -- LocalScript em StarterPlayer.StarterPlayerScripts.MagiaEngine
```

`dados.luau` já é `return { DUR, RUBRA_BASE, COLOSSO_BASE, R, C, CAM, CUTS, WSC, WARPS, EV }`.
`r_rig.luau` termina em `return Rig`; `s_fx.luau` em `return FX`; `d_ui.luau` em `return UI`.

## 1. Geração (`gerar.mjs` + `lib.mjs`)
- `derivar(defaults, frames, DUR)` → para cada canal, lista `[t, v, ease]`; garante chave em `t=0` (default) e em `t=DUR`; arredonda t/v com 2 casas.
  - `frames = [ [t, {canal: valor, ...}, easeDeChegada], ... ]`.
  - O `ease` fica na chave de **chegada** (descreve o segmento anterior → esta chave). Default `io`.
  - Canais omitidos em um frame simplesmente seguram/interpolam até a próxima chave daquele canal — em poses longas (deitado, voado) declare explicitamente os canais importantes.
- `amostrar(chaves, t)` busca binária + easing; `avaliar(canais, t)` devolve todos os canais.
- `esqueleto(g, base, yawBase, S)` espelha a FK do rig: retorna `F, torso, cab, maoD, maoE, peito, cabeca, joelhoD/E, solaD/E, ombroDp/Ep, cotDp/Ep, autoUp, up`.
- Validações de `gerar.mjs`: eventos/warps/shakes dentro de `[0, DUR]`; `fim` em `t=DUR`; varredura de 0,01 s checando FK (ver seção 7).
- Saída Luau: `CAM` como `{t,tx,ty,tz,az,el,dist,fov,"ease"}`; `WSC` `{t,dur,amp,roll,fov}`; `WARPS` `{t,freeze,slowDur,slowVel}`; `EV` `{t,"nome",args...}`.

## 2. Rig (`r_rig.luau`)
- `Rig.criarRubra(nome)` / `Rig.criarColosso(nome)` → `lut` com `model`, partes nomeadas (`Torso`, `Cabeca`, ...), pontos de contato:
  - Rubra: `lut.maoDir = (cotD * C(0,-0.95S,0)).Position`, `lut.maoEsq`, `lut.peitoPos = (torso * C(0,0.4S,0)).Position`.
  - Colosso: idem com `0.95S`→`1.0S` na mão.
- `Rig.aplicarRubra(lut, canais, t, base, tReal, algo)` / `Rig.aplicarColosso(...)`: amostra canais em `t`, calcula FK e posiciona todas as partes via CFrame; efeitos procedurais (capa/cabelo/saia/aura) podem usar `tReal`.
- Tamanhos: Rubra `S=0.95`, base `(-1.8, 0, 3.6)` yaw 0 (frente −Z); Colosso `S=1.8`, base `(1.4, 0, -4.6)` yaw 180 (frente +Z). Ambos com `F = base + (0,3S,0) + rotBase*(rootSide, up, -rootFwd)`.
- Dimensões do esqueleto: ombroX 1.34, ombroY 0.86, braço 0.85, antebraço 0.95, cabeça pivô 1.02, cabeça 0.82, quadril 0.5, coxa 0.9, sola (−1.26, −0.26).
- `Rig.preparar/amostrar` auxiliam diagnóstico offline.

## 3. FX (`s_fx.luau`) — API
Estado: `FX.SFX` (tabela de IDs), `FX.COR`, `FX.pasta` (`Workspace.MagiaVFX`), `FX.tick(dt)` (física dos destroços + limpeza), `FX.limpar()`, `FX.prepararCenario(arena)`, `FX.restaurarCenario()`.
- `FX.som(id, volume, vel, atraso)` — cria Sound em SoundService, destrói após 7 s.
- `FX.tw(obj, dur, props, estilo, dir)` — TweenService.
- `FX.peca(size, cor, cf, mat, trans, pai)` — Part ancorada, sem colisão/query/shadow.
- `FX.estalo(pos, cor, forca, corTracos)` — flash + estrelas/faíscas.
- `FX.onda(pos, cor, r0, r1, dur, trans)` — anel de choque no chão (cilindro fino).
- `FX.pilar(pos, cor, altura, raio)` — coluna de luz vertical.
- `FX.poeira(pos, raio, cor)`, `FX.fumaca(pos, raio, qtd)`, `FX.brilhos(pos, cor, qtd, raio)`.
- `FX.rachaduras(pos, cor, n, comp)` — fissuras persistentes até `limpar`.
- `FX.popup(pos, texto, cor, tamanho)` — texto flutuante em BillboardGui (ex.: "NOVA!", "JULGAMENTO!").
- `FX.criarOrbe(pos, cor, raio) → o`, `FX.moverOrbe(o, pos, giro)`, `FX.destruirOrbe(o)` — cabeça neon + núcleo + luz + partículas.
- `FX.feixe(a, b, cor, largura, dur, corCentro)` — 3 cilindros concêntricos (halo/corpo/núcleo) + luz + faíscas; duração curta (0,12–0,15 s), recriado a cada ~0,05 s para pulsar.
- `FX.escudo(pos, raio, cor, dur, anexar)` — domo + ForceField + luz (use raio 3,2–3,8).
- `FX.relampago(pos, cor, alt)` — 5–7 blocos em ziguezague + flicker + anel.
- `FX.explosao(pos, raio, cor, forca, opcoes)` — ver `vfx-som-ui.md`.
- `FX.estilhacar(centro, raio, forca)`, `FX.destruirPilares(centro, raio, forca, dirPreferida)`, `FX.desabarTorre(dir, forca)`, `FX.destruirExtras(centro, raio, forca)`.
- `FX.adicionarCorpo(part, vel, spin, vida, grav, quica, fixo)` — física simples (gravidade 46, quique, atrito; peças `fixo` viram escombros parados).

### Física/destruição
- `corpos` e `emCorpo` (por parte) atualizados em `FX.tick(dt)`; destroços acumulam no chão até `FX.limpar()`.
- `prepararCenario(arena)` guarda CFrame/transparência originais dos objetos destrutíveis (e pais); `restaurarCenario()` devolve tudo e zera listas.
- `limpar()` destrói filhos de `MagiaVFX` e zera corpos; `restaurarCenario()` deve ser chamado no reset da luta.

## 4. UI (`d_ui.luau`)
- `UI.criar()` cria `PlayerGui.MagiaUI` (ScreenGui DisplayOrder 30, IgnoreGuiInset, ResetOnSpawn=false): barras de vida `BarraRubra`/`BarraColosso` (Frame contêiner com atributo `Valor`), cards, botão `BotaoMagia`, barras de letterbox. **Chamar uma vez antes de qualquer `UI.reset`.**
- `UI.vida("rubra"|"colosso", pct)`, `UI.letterbox(bool)`, `UI.cardInicialVis(bool)`, `UI.cardFinalVis(bool)`, `UI.reset(mostrarInicial)`, `UI.aoClicar = fn`.
- Cores: carmesim `255,70,96`, rosa `255,176,196`, vinho `96,12,40`, verde `160,255,100`, verde-água `80,220,190`, roxo `150,90,255`, tinta `12,8,22`, branco quente `255,246,240`, ouro `255,200,110`.
- Fonte de título: `Bangers` com fallback `GothamBlack`; corpo `GothamBold`.

## 5. Main (`m_main.luau`)
### Estados
- `parado`: atores em idle (canais em t=0); câmera com `poseCam(0)` + respiração orbital; `tempoParado > 2.4` → `iniciarLuta()`.
- `luta`: relógio/warps/eventos/poses/câmera.
- `fim`: `tAnim = DUR` congelado; brilhos periódicos; `tempoFim > 3.4` → `irParaParado()`.
- `irParaParado()` / `iniciarLuta()`: limpam atores e FX, restauram cenário, criam atores de novo, resetam UI/letterbox e índices (`evIdx=1, warpIdx=1`).

### Relógio e warp
```
quadro(dt): dt = min(dt, 1/20); tReal += dt
 if estado == "luta":
   vel = 1
   if warpAtual: cong>0 → cong-=dt, vel=0; senão slow>0 → slow-=dt, vel=slowVel; senão warpAtual=nil
   if not warpAtual and warpIdx <= #WARPS:
      w = WARPS[warpIdx]
      if tAnim < w[1] and tAnim + dt >= w[1]:
         vel = (w[1]-tAnim)/dt; warpAtual = {cong=w[2], slow=w[3], vel=w[4]}; warpIdx+=1
   tAnim = min(DUR, tAnim + dt*vel)
   while evIdx <= #EV and tAnim >= EV[evIdx][1]: pcall(disparar, EV[evIdx]); evIdx+=1
   Rig.aplicarRubra/Colosso(..., tAnim, ...); atualizarOrbes(); atualizarPedra(); atualizarFeixe(dt); FX.tick(dt); aplicarCam(tAnim, tReal)
```
- `disparar(ev)` é um `if/elseif` por `nome = ev[2]`, args `a1=ev[3], a2=ev[4]`. **Eventos com 3 campos** (`arremesso`, `rebater`): o tempo-alvo está em `a1`.
- Orbes: `orbes[id] = {o, ini, t0, dur}`; em `atualizarOrbes`, posição = `ini:Lerp(alvoOrbe(id), u) + (0, sin(uπ)*1.15, 0)`.
- Pedra: estados `"mao"` (segue `lutC.maoDir`), `"voo"` (arco `ini→alvo` com giro), parada; formada por 4 peças relativas a uma base.
- Feixe: entre 5,44 e 6,03 s, a cada 0,05 s cria `FX.feixe` das mãos da Rubra ao peito do Colosso (+0,85 em Z), alternando feixes extras das mãos individuais; estalos a cada 0,14 s; `UI.vida("colosso", 62)` em 5,72 e 53 em 5,90.
- Orbe da vitória: segue `lutR.maoDir + (0, 0.62 + sin(tReal*3.2)*0.12, 0)` no estado `fim`.

### Câmera (`poseCam` + `aplicarCam`)
- `poseCam(t)`: acha o plano `p` pelo maior `CUTS[i] <= t`; acha `a = B1[p]` (último quadro do plano) e `b = B0[p+1]` (primeiro do próximo, ou #CAMK); interpola de `CAMK[a]` até `CAMK[b]` (com easing do quadro de chegada) ou segura `kb`.
- `aplicarCam(posT, agora)`:
  - `parado`: `az += sin(agora*0.24)*9`, `dist += sin(agora*0.17)*2.2`, `tx += sin(agora*0.13)*1.4`, `ty += cos(agora*0.21)*0.35`; `fim`: `az += sin(agora*0.3)*3.0`, `dist += sin(agora*0.23)*0.5`.
  - posição orbital: `alvo + dir(az,el)*dist`, `dir = (sin(az)cos(el), sin(el), cos(az)cos(el))`.
  - shakes `WSC`: para cada `w` com `d = posT - w[1] ∈ [0, w[2]]`, `q = (1 - d/w[2])²`; `ox, oy, roll, punch` por soma de 2 senos em frequências diferentes (`agora*46 + i*2.1` etc.).
  - `CFrame.lookAt(pos + off, alvo + off) * CFrame.Angles(0,0,roll)`; `FieldOfView = clamp(fov + punch + sin(agora*0.9)*0.12, 20, 105)`; `CameraType = Scriptable`.
- Câmera do estado `parado` fica em `CAM[1]` (wide establishing).

### Diagnóstico
- `UI.gui:SetAttribute("Estado", estado)`, `"TAnim"`, `"VFX"` (nº de filhos de MagiaVFX) a cada quadro.
- `q_magia.luau` lê esses atributos + posições de Torso + `cardIni/cardFim/botao` + FOV.

## 6. Eventos e âncoras (luta de referência, DUR = 14,6 s)
| t | evento | args | âncora / efeito |
|---|---|---|---|
| 2,30 / 2,45 / 2,60 | `orbe` | id 0..2, tHit | sai de `lutR.maoDir`; alvo `lutC.peitoPos + (0,2.35,0.45)/(1.05,1.15,0.7)/(−0.1,0.3,0.95)`; voa até tHit |
| 2,60 / 2,75 / 2,90 | `orbeHit` | id | estalo + poeira no alvo; `UI.vida("colosso", 93/86/78)` |
| 3,58 | `escudo` | — | `FX.escudo(lutR.peitoPos, 6.4→usar 3,4, car, 0.42)` + sino |
| 3,62 | `rugido` | — | ondas verdes no Colosso + poeira + brilhos + rugido |
| 3,70 | `escudoImpacto` | — | estalo/onda no escudo + som |
| 3,98 | `escudoFim` | — | clique |
| 4,28 / 4,30 | `fuga` / `fugaChega` | — | estalo/onda na origem e no destino (teleporte já está na pose: z≈3,4 → 9,0, rootUp 4,8) |
| 4,52 | `salto1` | — | poeira/onda no impulso |
| 4,92 | `esmagar` | — | centro entre mãos do Colosso no chão ≈(1.4,0,6.6); explosão 8,2 + ondas + estilhaçar 10,5 + poeira/fumaça + popup "ESMAGOU!"; vida 78; bake de rachaduras |
| 5,46 | `feixeIni` | — | som de feixe + estalo no peito |
| (loop) | feixe | — | 5,44–6,03; vidas 62 e 53 |
| 6,04 | `feixeFim` | — | explosão 7,4 no peito + onda + estilhaçar 8,5 em (1.4,0,−6.4); vida 46 |
| 6,36 | `pedra` | — | cria pedra na mão direita do Colosso + poeira |
| 6,52 | `arremesso` | 6,82 | voo da pedra até o peito da Rubra (arco 1,3) |
| 6,82 | `rebater` | 7,15 | flash/onda na Rubra; redireciona pedra para (14.3,8.6,7.95) (arco 0,6); popup "REBATEU!" |
| 7,15 | `pilar` | — | destrói pedra; explosão 7,2 em (15,8.6,8) + estilhaçar + `FX.destruirPilares((16,0,8), 4.5, 1.15, (-0.8,0,0.5))`; popup "PILAR!" |
| 7,44 | `rugido2` | — | ondas + brilhos |
| 7,88 | `salto2` | — | poeira/onda/estilhaço em (1.4,0.3,−6.3) |
| 8,42 | `nova` | — | centro entre mãos erguidas e peito do Colosso (≈(−0.3,10.1,4.6)); explosões 11,5 + 6,5 + 5,5, pilar, estilhaçar 11,5 em (0.5,0,5.2), ondas 38/22, poeira, fumaça, brilhos, popup "NOVA!"; vida 30 |
| 9,06 | `queda` | — | centro no Colosso deitado; poeira/fumaça/ondas/estalo + estilhaçar 9,0; vida 24 |
| 9,35 / 9,56 / 9,76 | `relampago` | 0..2 | alvos ao redor do corpo: `(−1.9,0,+1.3)`, `(+1.3,0,+0.5)`, `(−0.5,0,+3.2)` relativos ao peito; `FX.relampago`, estilhaçar 2,8, trovão; vidas 21/16/12 |
| 10,02 | `julgamento` | — | 3 pilares de luz no chão do Colosso, explosão 16,5 + 2 extras, estilhaçar 17, destruir pilares (−6,0,−4.5) r9, destruirExtras (0,0,−3) r24, poeira/fumaça/ondas/brilhos, popup "JULGAMENTO!"; vida 0 |
| 10,45 | `torre` | — | `desabarTorre((-0.72,0,0.62), 0.95)` + poeira/fumaça/estilhaço/sons (creak, tremor, desabamento, pedras) |
| 10,78 / 11,08 / 11,38 / 11,62 | `poeiraTorre` | 0..3 | nuvens ao longo da queda: `T0 + dir*{8,13.5,18.5,23}` com alturas {2,6;3,6;2,8;1,8}; índice 3 = brilhos roxos + estalo |
| 11,45 | `card` | — | `UI.cardFinalVis(true)` + sino |
| 11,72 | `orbeVitoria` | — | orbe pequeno na mão direita |
| 11,78 / 12,35 / 12,95 / 13,50 | `brilhos` | 0..3 | brilhos rosa/roxo/carmesim em pontos ao redor |
| 14,60 | `fim` | — | `estado="fim"`, `tempoFim=0` |

Warps de referência: orbes 0,035/0,035/0,09 s; escudoImpacto 0,05; esmagar 0,11; feixeIni 0,03; feixeFim 0,07; arremesso 0,03; rebater 0,045; pilar 0,085; nova 0,13 + slow 0,42 s @0,30×; queda 0,10; relâmpagos 0,03; julgamento 0,15 + slow 0,55 s @0,28×; torre 0,06; card 0,04.

## 7. Checagens automáticas de FK (`gerar.mjs`)
- Rubra: `min(solaD.y, solaE.y, joelhoD.y, joelhoE.y) >= 0.3` em todo t.
- Colosso com `groundEnv > 0.98`: solas em `[-0.05, 0.05]` (auto-chão) e joelhos ≥ 0,55.
- Colosso com `groundEnv < 0.02` (pose livre/deitado): mãos ≥ 0,5; joelhos ≥ 0,45; solas ≥ −0,05; cotovelos ≥ 0,45; cabeça ≥ 0,7; `F.y` ≥ 0,5. (Ajuste esses Pisos se o seu rig tiver outras proporções.)
- Entre 0,02 e 0,98 (rampas de aterrissagem/decolagem) não checa — mantenha as rampas em 0,02–0,04 s.

## 8. Orçamento e desempenho
- 1 RenderStep (prioridade Camera+1) faz tudo; `pcall` por quadro com limite de 4 warns.
- `FX.tick(dt)` em passada única; partículas com `Emit()` e `Rate=0`; PointLights com Range curto; `task.delay` destrói hosts temporários (1,2–4 s).
- Pico observado no clímax: ~170 partes em `MagiaVFX`; limpeza total no reset.
- `dt` limitado a 1/20 s para não estourar a física/curvas em quedas de FPS.
