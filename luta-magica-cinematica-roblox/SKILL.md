---
name: luta-magica-cinematica-roblox
description: Cria no Roblox Studio uma luta ou cutscene cinematográfica original em Luau puro (R6/CFrame, sem animações publicadas) com coreografia gerada por curvas de easing, hitstop/slow-mo, câmera orbital com cortes, VFX de magia em camadas, destruição de cenário, iluminação/céu/pós-processamento "pique filme" (preset Eclipse Carmesim + grade dinâmico por ato), UI cinematográfica, modelagem sem Blender, coisas grátis com segurança, estudo de jogos reais via MCP, áudio validado e loop. Use quando pedirem luta mágica, batalha cinematográfica, cutscene de feitiços (feiticeira vs brutamontes, Rubra vs Colosso), coreografia com hit stop, câmera de luta, impacto/explosão de magia, deixar o jogo realista/sem lag, melhorar luz/céu, ou para estudar/estender o projeto Magia em Animacoes/Magia.
---

# Luta Mágica Cinematográfica no Roblox (Luau puro)

Skill completa para **planejar, gerar e validar** uma luta/cutscene de ação original no Roblox Studio, do beat sheet ao playtest. Reúne o estudo de animação fluida (Spider-Verse, Jackie Chan, Skullgirls, Sakurai, VFX de Wanda/ILM, RoClicks) e a engenharia testada no projeto **Rubra vs Colosso** (`Animacoes/Magia`).

> Responda em português (pt-BR). Arquivos UTF-8 sem BOM.

## Quando usar
- "Cria uma luta mágica / cutscene de batalha / feiticeira vs titã no Studio".
- "Preciso de hitstop, slow-mo, tremor de câmera, impacto que parece bater".
- "Como animar fluido em Luau puro, sem upload de animação?".
- "Como fazer explosão/feixe/escudo/orbe/relâmpago com Parts e Partículas".
- "Como validar a animação no playtest e tirar screenshots?".
- Para **estudar `.rbxl` de terceiros** (medir curvas/ritmo), use também `criar-animacoes-roblox`.

## Arquivos da skill
| Arquivo | Conteúdo |
|---|---|
| `references/estudo-animacao-fluida.md` | O estudo completo: 15 fontes, 12 princípios, anatomia do golpe, hitstop/slow-mo, câmera, curvas, VFX, beat sheet, 14 planos, checklist. |
| `references/engine-arquitetura.md` | Como o motor é montado: módulos (dados, rig, fx, ui, main), pipeline de build, relógio `tAnim`, câmera orbital, loop/reset, APIs. |
| `references/convencoes-e-armadilhas.md` | Convenções de canais do rig (sinais!), easing de chegada, key `hold`, erros que já custaram tempo e como evitar. |
| `references/vfx-som-ui.md` | Receitas de VFX, paleta, orçamento, lista de SFX validados, especificação da UI e do card final. |
| `references/validacao-studio.md` | Fluxo MCP (build → enviar → playtest → monitor → screenshots → console → save), scripts e diagnóstico. Inclui abrir `open_place`/`close_place`, lidar com diálogo "Salvar alterações?" e recuperar lugar não salvo do AutoSave. |
| `references/estudo-nivel-filme.md` | **Estudo de imagem**: iluminação Roblox 2026 (Unified Lighting, LightningStyle), Atmosphere, Sky, Clouds, pós-processamento (Bloom/CC/SunRays/DOF/ColorGrading), color script por ato, modelagem SEM Blender (CSG, EditableMesh, generate_mesh/texture/material/procedural_model/avatar), coisas grátis com segurança, UI e orçamento de performance. |
| `references/estudo-jogos-baixados.md` | **Radiografia de 12 jogos reais** (Steal a Food/Cat, Iron Man Evolution, Be a JoJo Stand, Aura Monster, God Evolution, Steal A Meme Egg, DOOMSDAY SuperHero OUTFITS, Ragdoll System, SpongeBob Defenders, 4 DAYS Fearless Contract, Avengers Evolution, Goku Evolution): números de luz/bloom/CC/atmosfera, padrões que funcionam, armadilhas e decisões aplicadas (preset v2→v4, grade dinâmico com teto, luzes de VFX domadas, sem white-out, `Texture` em parts, cutscenes). |
| `scripts/` | `studio_mcp.mjs`, `luau.mjs`, `shot.mjs`, `monitor.mjs`, `q_magia.luau`, `q_estudo.luau` (radiografia de lugar), `estudar.mjs` (abre .rbxl e mede), `nao_salvar.ps1` (auto-clique no diálogo de fechar). |
| `exemplo/` | **Projeto completo que roda**: `lib.mjs`, `gerar.mjs`, `cor_rubra.mjs`, `cor_colosso.mjs`, `cor_cam.mjs`, `cor_eventos.mjs`, `chk_cam.mjs` (detector de colisão de câmera), `build.mjs`, `send.mjs`, `arena_magia.luau`, `visual_filme.luau`, `ajuste_luz.luau`, `dados.luau`, `src/*.luau`. |

## Regras de ouro (o que faz parecer "animação de estúdio")
1. **Fonte única da verdade**: poses, câmera, eventos, shakes e warps vivem em módulos `.mjs`; `gerar.mjs` valida FK e emite `dados.luau`. Nunca duplique números no Luau.
2. **Cada golpe tem 4 partes**: antecipação lenta (`in`) → golpe explosivo (`out`/`outq`) → hold de impacto → recuperação por outro caminho (`io`).
3. **Reação no quadro seguinte**: cabeça (0,02–0,04 s antes) → tronco → membros → pés. Pose de dano extrema e assimétrica.
4. **Contraste de timing**: pausa longa → rajada de chaves (0,05–0,12 s) → pausa. Nunca deixe tudo com a mesma duração.
5. **Hitstop e slow-mo só valem se o VFX continuar em tempo real** (poses e câmera em `tAnim`; partículas, tweens e sons em `dt` real).
6. **Câmera**: corte seco no início da ação (cut on action), 180° respeitado, plano largo para deslocamento/explosão, low angle para impor, close só no clímax. Shake só nos impactos grandes.
7. **VFX em camadas**: flash → bola(s) → ondas no chão → pilar → faíscas → destroços com física → fumaça/poeira que **cresce depois** que o brilho apaga → rachaduras persistentes.
8. **O cenário luta junto** (Jackie Chan): pilares, torre, lajotas e pedra arremessada participam da coreografia e são restaurados no reset.
9. **Originalidade**: personagens, nomes, visuais e código próprios. Sons só com IDs públicos validados por `PreloadAsync` (`IsLoaded=true`). Nunca copie scripts/sons/modelos de terceiros.
10. **Valide no Studio**: `loadstring` (sintaxe) → playtest → console sem erros → screenshots em vários instantes → reset/loop → `save_place` só no fim.

## Fluxo de trabalho
1. **Ler** `references/estudo-animacao-fluida.md` (princípios e beat sheet) e `references/convencoes-e-armadilhas.md` (sinais dos canais!).
2. **Beat sheet** com tempos em segundos (0 → DUR): quem age, quem reage, câmera, VFX, hitstop/slow-mo, som.
3. **Arena primeiro** (`arena_magia.luau` como modelo): chão em `y=0`, 4 pilares, torre, cristais, ruínas, eclipse; rode no Edit e confira iluminação. Anote as coordenadas dos objetos que a câmera pode colidir.
4. **Coreografia** em `cor_rubra.mjs` / `cor_colosso.mjs` (frames `[t, {canais}, ease]`), **câmera** em `cor_cam.mjs` (`CAM`, `CUTS`, `WSC`, `WARPS`) e **eventos** em `cor_eventos.mjs`.
5. **`node gerar.mjs`** até `>>> FK ok`: ele imprime mãos/cabeça/quadril/pés e checa chão, mãos enterradas, joelhos etc. Use `probe.mjs`/`dbg.mjs` para consultar poses em tempos específicos.
6. **Motor**: `src/r_rig.luau` (rig + FK), `src/s_fx.luau` (VFX/som/física/destruição), `src/d_ui.luau` (UI), `src/m_main.luau` (loop, câmera, eventos). `node build.mjs` concatena tudo em `engine.luau`.
7. **Enviar e testar** no Studio (`send.mjs`, scripts em `scripts/`): playtest, `monitor.mjs`, `shot.mjs`, `get_console_output`. Itere câmera/VFX até ficar legível em screenshots. Só então `save_place`.

## Pipeline de arquivos (projeto de referência)
```
Animacoes/Magia/
  lib.mjs            álgebra de CFrame, EASE, derivar(), amostrar(), esqueleto() (FK espelho do rig)
  cor_rubra.mjs      RUBRA_BASE (Vector3), RUBRA_DEF (defaults), RUBRA_FRAMES
  cor_colosso.mjs    COLOSSO_BASE, COLOSSO_DEF, COLOSSO_FRAMES
  cor_cam.mjs        CAM[], CUTS[], WSC[], WARPS[]
  chk_cam.mjs        detector off-line: amostra 20 Hz e reprova câmera dentro/sem visada de pilares/torre/chão
  cor_eventos.mjs    EV[]  [t, nome, args...]
  gerar.mjs          valida FK + escreve dados.luau (DUR, R, C, CAM, CUTS, WSC, WARPS, EV)
  src/r_rig.luau     Rig.criarRubra/aplicarRubra/criarColosso/aplicarColosso (FK + rig estilizado)
  src/s_fx.luau      FX.* (orbe, feixe, escudo, relâmpago, explosão, estilhaçar, destruir, tick)
  src/d_ui.luau      UI.* v2 (MagiaUI: letterbox, barras com fantasma, cards com faixa em gradiente, botão MAGIA! com fundo separado)
  src/m_main.luau    LocalScript: relógio + warps + eventos + câmera + CLIMA/pulsos + qualidade adaptativa + nuvens + loop
  build.mjs          concatena dados + r_rig + s_fx + d_ui + m_main em engine.luau
  send.mjs           envia engine.luau ao LocalScript MagiaEngine via Studio MCP
  arena_magia.luau   construtor da arena (aplicado no Edit; inclui preset de luz embutido)
  visual_filme.luau  preset "Eclipse Carmesim" idempotente (Lighting, Atmosphere, Sky, Clouds, pós, Lua coroa/halo, luzes)
  ajuste_luz.luau    refino de luzes locais + preset v2 (rodar após visual_filme)
  acabamento_arena.luau  pedra cinza-neutra + 126 peças (plinto/cornija/faixa/coroa/contraforte) nas ruínas + 7 PointLights "Lua" (rodar DEPOIS de visual_filme/ajuste_luz)
  RubraVsColosso.rbxl  lugar salvo (abrir com RobloxStudioBeta.exe -task EditFile -localPlaceFile)
```
No `engine.luau`, cada módulo vira `local NOME = (function() ... end)()`; `dados.luau` já retorna a tabela; os demais terminam com `return Rig/FX/UI`.

## Formatos de dados (contrato)
- **Canais de pose**: `{t, valor, easeDeChegada}` — o `ease` descreve a interpolação **do key anterior até este key** (`in`, `out`, `outq`, `out4`, `io`, `lin`, `inq`, `outb`, `sm`, `hold`). `hold` segura o valor anterior até o key e salta nele.
- **Câmera**: `CAM = { {t, tx, ty, tz, az, el, dist, fov, ease}, ... }`; posição orbital `alvo + (sin(az)cos(el), sin(el), cos(az)cos(el)) * dist`. `CUTS` = primeiros `t` de cada plano (corte seco; não interpola entre planos). `WSC = {t, dur, amp, roll, fovPunch}`. `WARPS = {t, freeze, slowDur, slowVel}`.
- **Eventos**: `EV = { {t, "nome", arg1, ...}, ... }` ordenado por `t`. `fim` deve ter `t == DUR`. Ao cruzar `tAnim >= ev.t`, `disparar(ev)` é chamado (com `pcall`).
- **Atenção**: eventos com só 3 campos (ex.: `{6.52,"arremesso",6.82}`) colocam o tempo-alvo em `a1`/`ev[3]`, não em `a2`/`ev[4]`.

## Câmera — lições do playtest
- **Detector off-line obrigatório** (`chk_cam.mjs`): importe `{ CAM, CUTS }` do `cor_cam.mjs`, amostre a cada 0,05 s com o mesmo `poseCam` do motor e reprove: câmera a < r+1,2 de um pilar/torre, **linha de visada** câmera→alvo cruzando pilar (r−0,2, abaixo de y 16,5) ou câmera abaixo de y 1,6. Pilares: (−13,5,−6,5), (13,5,−6,5), (−16,8), (16,8) r≈2,9; torre (0,−19) r≈7,0. Se o **próprio alvo** está no pilar (plano do pilar destruído), pule o teste de LOS daquele pilar. Só publique câmera com `TODOS OS PLANOS OK`.
- **Evite colisão com o cenário**: câmera a até ~8 studs de um pilar com ele na linha de visada = tela bloqueada. Corredores livres comprovados: az ≈ −40°..−45° (sudoeste) e az ≈ +30°..+46° (sudeste) para wides de dist 21–27.
- Planos "over-the-shoulder atrás da Rubra" com az ≈ −20° e dist 12 deixam o corpo dela cobrindo o alvo: prefira **3/4 lateral** (az ≈ +45° a +55°, el 8–10, dist 13–14) ou desloque bem o alvo.
- O pilares de **primeiro plano** (ex.: az −33° para alvo (0,9,3) passa raspando em (−16,8)) comem 1/3 da tela: az −20°..−22° afasta a lente deles.
- A **torre** (0,−19, altura 25) fica atrás do Colosso quando a câmera olha do sul para o norte (az≈40–50): vira "coluna saindo da cabeça" dele. Aceitável como fundo; se incomodar, gire az para +30° ou desça `el`.
- Domos de escudo com raio 6+ engolem a câmera e pintam a tela de rosa: use raio ~3,2–3,8 e transparência alta.
- Low angle (el negativo) funciona para impor o Colosso e para a Rubra contra o eclipse; `el` de 3–12° para wides.
- Shakes: `amp` 0,06–0,25 para impactos leves/médios, 0,7–1,7 para esmagamento/nova/julgamento; `roll` 2–4°, `fov` −3 a −8. **Micro-deriva** de operador de câmera: `ox += sin(t*0.9)*0.035`, `oy += cos(t*0.63)*0.025`, `roll += sin(t*0.45)*0.12°` (só na luta).

## Luz, céu e pós-processamento ("pique filme")
- **Preset Eclipse Carmesim v4** (aplicado por `visual_filme.luau`/`ajuste_luz.luau` no Edit; os valores ficam em sincronia com `arena_magia.luau` e com o `BASE` do `m_main.luau`):
  - `LightingStyle = Realistic`, `PrioritizeLightingQuality = true` (o script conseguiu setar via `pcall` nesta versão — se falhar, definir no painel).
  - `ClockTime 0.2`, `GeographicLatitude 14`, `Brightness 1.45`, `Ambient (18,20,42)`, `OutdoorAmbient (50,58,108)`, `ExposureCompensation **0.12**`, `EnvironmentDiffuseScale 0.6`, `EnvironmentSpecularScale 0.9`, `GlobalShadows true`, `ShadowSoftness 0.4`, `ColorShift_Top (30,26,74)`, `ColorShift_Bottom (64,24,60)` (estes dois últimos vêm do `visual_filme`; `Ambient`/`OutdoorAmbient` finais são setados pelo `acabamento_arena.luau`).
  - `Atmosphere`: Density 0.26, Offset 0.18, Glare 0.3, Haze 1.3, Color (96,116,196), Decay (132,44,84).
  - `Sky`: texturas padrão `rbxasset://textures/sky/sky512_*.tex`, StarCount 6000, `CelestialBodiesShown=false` (o eclipse é a Part Lua), Moon/Sun angular 0.
  - `Clouds` (filho do **Terrain**): Enabled, Cover 0.55, Density 0.5, Color (118,104,168); **animar devagar** no `m_main` (±0,05 cover / ±0,06 density com senos de períodos longos).
  - `ColorGradingEffect` Default; `ColorCorrectionEffect` **B 0.0 / C 0.20 / S 0.08** / Tint (236,240,255); `BloomEffect` **0.45 / 24 / Threshold 1.20**; `SunRays` 0.04 / 0.4; `DOF` Far 0.22 / Focus 46 / InFocusRadius 90 / Near 0.
  - "Grade rica" (v4, lição SpongeBob/Avengers): exposição base **menor** (0.12 em vez de 0.25) + contraste 0.20 + saturação 0.08 + threshold de bloom 1.20 → noite profunda, pedra definida, sem leitoso. Não subir a exposição base de volta sem revalidar (com pedra clara, 0.25 volta a lavar).
  - Lua de sangue: Part Neon (255,70,96) + `LuaCoroa` (1,10×, (255,150,160), trans 0.82) + `LuaHalo` (1,38×, (200,60,110), trans 0.93), tudo `CastShadow=false`.
- **Luzes locais domadas (fim do "pink wash")**: cristais brilho 0.9 / range 15; chamas dos pilares 1.0 / 14; braseiros 1.3 / 18; cristal da torre 1.4 / 20; **todas Shadows=false**; `CastShadow=false` em partes pequenas/translúcidas/Neon. Slate roxo + luz rosa forte (2.0+) = pedra toda magenta; com luz ≤1.3 a pedra fica azul-escura e os neons viram acentos.
- **Acabamento da arena (`acabamento_arena.luau`, Edit, idempotente, rodar DEPOIS de `visual_filme.luau`/`arena_magia.luau`)**: a arena nasce com 495 de 609 partes Neon e as ruínas (21 muros Slate `(26,22,40)`) sem luz → silhuetas pretas. O script: (1) clareia a pedra para **cinza-neutro levemente quente** (ruínas `(82,78,88)/(100,96,106)/(120,116,124)`, chão `(52,48,64)/(26,24,38)`, lajotas `(84,80,96)`) com mapa de todas as gerações de cor (rodar 2× não muda nada) — pedra roxa + luz azul = azul saturado, pedra neutra + luz azul = pedra ao luar; (2) adiciona 126 peças de arquitetura no Folder `DetalhesRuinas` (Plinto, Cornija, Faixa a 62% da altura, Coroa em WedgePart inclinada para dentro, 2 Contrafortes na face que olha a arena) com `CastShadow=false`; (3) acende 7 PointLights frias "Lua" no Folder `LuzesLua` (hosts 0,2 invisíveis, `Shadows=false`): LuaAlta (0,34,−28) (150,168,255) b1.0 r82, LuaNorte (0,28,−50) b0.7 r62, LuaOeste/Leste (±32,26,8) b0.55 r50, LuaSul (0,14,26) b0.4 r40, LuaSulOeste/Leste (±14,16,30) b0.6 r42; (4) `OutdoorAmbient (50,58,108)`, `Ambient (18,20,42)`. Resultado: ruínas lavanda com relevo em vez de blocos pretos (ver `visao5.png`/`parado_c.png`).
- **Grade dinâmico por ato** (`CLIMA` no `m_main.luau`): tabela `{t, exp, bloom, sat, contra, tintR, tintG, tintB}` = **desvios sobre `BASE`**, interpolada por `tAnim` com smoothstep; `aplicarClima(t, dt)` soma `pulso` (máx por evento, decai `exp(-4.5*dt)`). **Teto obrigatório** (`eDev = min(k[1]+pulso.exp, 0.26)`, `bDev = min(k[2]+pulso.bloom, 0.26)`) — sem o teto, grade no topo (0.34) + pulso de evento (0.34) = exp 0.93 e a cena estoura em branco/rosa quando a pedra é clara. Pulsos v3: orbeHit (0.04,0.05,0.01,0), escudoImpacto (0.03,0.05,0.02,0.01), esmagar (0.12,0.10,0.04,0.02), feixeFim (0.14,0.12,0.04,0.02), rebater (0.07,0.08,0.03,0.01), pilar (0.14,0.12,0.05,0.02), nova (0.22,0.20,0.08,0.04), queda (0.05,0.05,0.02,0), relampago (0.09,0.10,0.02,0.01), julgamento (0.16,0.12,0.08,0.04), torre (0.05,0.05,0.02,0), card (0.04,0.06,0.03,0). CLIMA v3 topo: 0.20/0.22 em 8.42, 0.22/0.25 em 10.02, 0.18/0.18 em 10.62, 0.16/0.14 em 11.45, 0.14/0.11 em 14.95.
- **Sem white-out (parte 2 — luzes de VFX)**: as PointLights temporárias do `s_fx.luau` eram a verdadeira causa do "lavado rosa/branco" no feixe/explosão (brilho 7–16, raio 40–70 iluminam meia arena, sem sombra). Orçamento v4: estalo `3.2×força` / r `11×força`; orbe `3.5` / r `12`; feixe `4` / r `min(30, 10+largura×3.5)`; domo `2.6` / r `raio×2.4`; impacto `6.5` / r `28`; explosão `6×força` / r `min(46, raio×3.4)`. Regra: luz de VFX ≤ 6–7 de brilho e ≤ 46 de raio; quem faz o "flash" é o bloom/grade, não a PointLight.
- **Sem white-out**: não use `FX.pilar` branco gigante (130 studs) + explosão 16,5 com fundo branco juntos; o Julgamento usa pilares carmesim/rosa mais finos (120×5, 88×1,8, 70×9), explosão 14 com `fundo = COR.rosa`, `FX.pilar` começa com transparência 0.32 e pico 0.08. Brilhos brancos → rosa.
- **Qualidade adaptativa**: `UserSettings:GetService("UserGameSettings").SavedQualityLevel` (EnumItem → `.Value`); se ≤4 → DOF/SunRays `Enabled=false`, Bloom.Size 20, Atmosphere.Density ×0.75.
- **Toda vez que mudar o preset**: atualize `visual_filme.luau`, `ajuste_luz.luau`, o bloco de Lighting do `arena_magia.luau` **e** o `BASE` do `m_main.luau` (senão o grade dinâmico "pula" ao iniciar a luta). Se mexer na cor da pedra ou nas luzes Lua, rode `acabamento_arena.luau` por último.
- **Card inicial / establishing (S1)**: a câmera antiga (az 18, el 4, dist 34, fov 66) olhava o corredor sul de ruínas não iluminadas → card sobre fundo preto. Use **3/4 sudeste mais alta e com lente longa**: `k(0, 0, 6.6, -1.5, az 30, el 10, dist 30, fov 54)` (câmera ≈ (14,8, 11,8, 24,1)) → mostra o mosaico de lajotas, o anel de pilares, as ruínas iluminadas e a torre; empurra para `k(2.1, 0, 5.7, 0.4, az 7, el 8, dist 22, fov 58)`. O drift do `parado` (±9° az, ±2,2 dist) mantém tudo em quadro. Sempre passar pelo `chk_cam`.
- **Medição de luz**: os primeiros ~2 s depois de `Game Started` (0,4–1,6 s) o viewport do playtest ainda renderiza **escuro** (aquecimento de luz/streaming do Studio) — julgue luz com captura ≥3 s depois ou no meio do ciclo (em jogo publicado o jogador passa pelo carregamento, não afeta). Para testar ângulos/grade sem gastar playtest: `shot.mjs Edit <nome> <png> --cam x y z --look x y z` no Edit renderiza a mesma iluminação (sem atores/UI). Foi assim que a S1 nova e a grade v4 foram escolhidas (testar `12.5 11.9 25` look `0 6.6 -1.5`; `setP` de teste em `mcp/teste_grade.luau`).
- **Ferramentas que leem `mcp/sid.txt` dinamicamente**: `luau.mjs` e `shot.mjs` (não têm SID fixo). `sync.mjs` atualiza todos os `*.mjs/*.json/*.luau` e o `sid.txt` a partir de `list_roblox_studios` — **nunca** corte a saída do `sync.mjs`/`estudar.mjs` com `Select-Object -First` (mata o node antes de gravar o `sid.txt`); redirecione para arquivo e leia depois. Se o diálogo "Salvar as alterações?" travar o `close_place`, use `clica_nao_salvar.ps1` (mouse em 725,454 para tela 1360×768) ou o `nao_salvar.ps1` reescrito (nomes UIA por char code + fallback por mouse).

## UI v2 (lições)
- Botão `MAGIA!`: `TextButton` com `BackgroundTransparency=1`, `Text=""`, `AutoButtonColor=false`; filhos: `Frame "Fundo"` (gradiente carmesim→roxo + `UICorner` + `UIStroke` rosa + `Frame "Brilho"` translúcido) e `TextLabel "Texto"` branco com `TextStrokeColor3` vinho; hover/press via `UIScale` no botão (1 → 1,06 → 0,95).
- Barras de vida: `Fantasma` (branco translúcido) mantém o valor anterior e desce 0,16 s depois em 0,42 s; `Preenchimento` desce rápido (0,18 s); fundo pisca claro e volta.
- Cards: faixa com `UIGradient` de **Transparency** (1 → 0.1 → 0.1 → 1, rotação 90) em vez de tarja sólida; entrada escalonada dos textos (0,05 + i×0,07 s, `Quint Out`, sobem 0,025 da altura); guardar `Y` original em atributo no label.
- Diagnóstico: `q_magia.luau` lê `Estado/TAnim/VFX`, vidas, cards, `botao` + `Texto`, `ExposureCompensation`, `Bloom.Intensity`, `CC.Saturation`, `Clouds.Cover`.
- Screenshot do MCP atrasa ~1 s em relação à consulta de estado: para pegar o card inicial, capture com o estado `parado` estável (não confie no número do frame).

## Estudar jogos reais no Studio (MCP `open_place`) e recuperar lugar
- **AutoSave**: lugar nunca salvo fechado sem salvar → abrir `%LOCALAPPDATA%\Roblox\RobloxStudio\AutoSaves\*_AutoRecovery_0.rbxl` (mais recente), copiar para o projeto como `.rbxl` e abrir com `RobloxStudioBeta.exe -task EditFile -localPlaceFile "caminho.rbxl"`. (Foi assim que a arena + engine sobreviveram.)
- **Trocar de lugar**: `save_place` → `close_place` (o Studio pergunta "Salvar as alterações?" e o MCP espera até 60 s → rodar `nao_salvar.ps1` em paralelo, que clica em "Não salvar" via UIAutomation) → `list_roblox_studios` (o `studio_id` muda a cada fechamento!) → `open_place {file_path}` → `execute_luau` no Edit com `q_estudo.luau` → repetir. Reabrir nosso `.rbxl` no fim.
- Lugares muito grandes (>10 MB) às vezes estouram o timeout do `open_place`; o Studio fica sem lugar aberto → `list_roblox_studios` para novo id e `open_place` no nosso arquivo.
- `execute_luau` com `PlayerGui`/`LocalPlayer` **só no Client durante playtest**; no Edit dá "attempt to index nil with 'PlayerGui'".
- Achados (detalhes em `references/estudo-jogos-baixados.md`): JoJo Stand = noite com Brightness 1.3, Ambient roxo-azul, bloom 0.15/20/1.6, DOF 0.12/90/170, 2 ColorCorrections empilhadas (Sat −0.12 + tint lilás), atmosphere roxa, 672 PointLights r14 sem sombra; Iron Man = vários CC/Bloom/Blur **desligados** e ligados por ataque; God Evolution = Realistic + catálogo data-driven (Configuration + ObjectValue); todos usam luzes sem sombra e partículas com Rate alto só em bursts curtos.

## Modelagem sem Blender e coisas grátis (resumo; detalhes em `references/estudo-nivel-filme.md` §6–7)
- Rotas no próprio Roblox: **Parts + CSG** (`UnionAsync/SubtractAsync`, GeometryService), **EditableMesh** (malha procedural em Luau, `CreateEditableMesh` + `CreateMeshPartAsync`), **`generate_mesh`** (MCP/Assistant, MeshPart texturizado a partir de prompt/imagem, ~10k tris), **`generate_texture`** (PBR/estilo), **`generate_material`** (MaterialVariant), **`generate_procedural_model`** (ProceduralModel paramétrico, ~50/24 h), **`generate_scene`**, **`generate_avatar`** (R15 rigado, demora minutos, `async:true`), Avatar Auto-Setup/Accessory Fitting. Arquitetura = CSG/parts; orgânico = generate_mesh + generate_texture; repetitivo = ProceduralModel; personagens = rigs próprios R6.
- Grátis de verdade: Marketplace filtro Preço 0 (0 Robux, botão **Get**), Creator Store filtro **Free** (models/meshes/images/audio/plugins), `search_asset {scope:"creator_store", maxPriceCents:0}` + `insert_asset`, acervo próprio (`GetHumanoidDescriptionFromUserId/OutfitId`). **Nunca** geradores de "Robux/skin grátis", sites com login/cookie/download, nem reupload de asset alheio. Itens free = detalhes/acessórios, não o núcleo da luta.

## Rig e FK (`r_rig.luau` / `lib.mjs`)
- Rigs R6 estilizados criados em runtime no cliente (`Players.CharacterAutoLoads=false`); tudo em `CFrame`, determinístico. `workspace.StreamingEnabled=false`. Câmera via `RunService:BindToRenderStep` prioridade `Camera+1`.
- Estrutura FK: `F` (raiz) → `torso` → `cabPiv`/cabeça e ombros → cotovelos → mãos; pernas saem de `F` com joelho. Braços: `ombro + T(±ombroX, ombroY, 0) * A3(armSwing, armYaw, armRaise)`; cotovelo `RX(elbow)`.
- **Sinais (para frente = −Z na base yaw 0; Colosso yaw 180 → frente +Z)**:
  - `rootPitch +` = cair de costas (para trás); `−` = para frente.
  - `torsoPitch/headPitch +` = inclinar/olhar para TRÁS/CIMA; `−` = para FRENTE/BAIXO.
  - `armSwing +` = braço para frente; `armRaise +` = abrir para o lado; `armYaw +` = para dentro; `elbow +` = dobrar antebraço para frente/cima.
  - `legSwing +` = perna para frente (deitado: levanta; `−` afunda no chão); `knee +` dobra para trás.
  - `torsoYaw +` = ombro direito à frente; `torsoRoll` = lateral; `rootFwd` avança na frente; `rootSide +` = para a direita local (Rubra x = −1.8 + rootSide; Colosso x = 1.4 − rootSide).
  - `groundEnv = 1` faz auto-chão (pés no y=0; joelhos dobrados levantam/deitam o corpo); `0` usa `rootUp` absoluto. Em poses deitadas/voando use `groundEnv: 0` **explicitamente** (com rampa curta de 0,02–0,04 s na aterrissagem) e especifique TODOS os canais relevantes na pose — canais omitidos interpolam lentamente até a próxima chave e causam enterramento/rampas.
- `rootUp` com `groundEnv=1`: automático (pés no chão). Em pé ≈ +0,3; agachado fundo ≈ −0,9; deitado Colosso ≈ −3,86 (F.y≈1,54).

## Relógio, hitstop e slow-mo (`m_main.luau`)
- `tAnim` avança `dt * vel`; `WARPS` disparam ao cruzar `tAnim`: `freeze` segura `tAnim` por N segundos reais (`vel=0`); depois `slowDur` a `slowVel` (ex.: 0,42 s a 0,30×; 0,55 s a 0,28×). O último frame antes do warp não pode "pular": calcule `vel = (w.t - tAnim)/dt` no quadrinho da travessia.
- Poses e câmera usam `tAnim`; `FX.tick(dt)` e sons usam tempo real. Exponha `tAnim/estado` em atributos de `UI.gui` (`Estado`, `TAnim`, `VFX`) para diagnóstico no playtest.
- Eventos: `while evIdx <= #EV and tAnim >= EV[evIdx][1] do pcall(disparar, EV[evIdx]); evIdx += 1 end`.
- Fim: `EV` com `"fim"` em `t=DUR` → `estado="fim"`, card final, após ~3,4 s → `irParaParado()` (limpa atores/VFX, restaura cenário, UI inicial) e após ~2,4 s parado → `iniciarLuta()` (loop). Triggers: botão `MAGIA!`, chat contendo "magia" (`LocalPlayer.Chatted`), auto-start.
- Ancore VFX em pontos do rig em runtime (`lut.maoDir/maoEsq/peitoPos/cabecaPos`) para mãos/orbes/feixes baterem exatamente com a pose.

## VFX, UI e som (resumo; detalhes em `references/vfx-som-ui.md`)
- `FX.explosao(pos, raio, cor, forca, opcoes)` já compõe ~12 camadas (flash, bola, ondas, pilar, faíscas, pedras, fumaça, poeira, rachaduras). Opções: `{fundo, semRachadura, semFumaca, yaw}`.
- `FX.estilhacar(centro, raio, forca)`, `FX.destruirPilares(centro, raio, forca, dir)`, `FX.desabarTorre(dir, forca)`, `FX.destruirExtras(centro, raio, forca)`, `FX.restaurarCenario()` (guarda CFrame/transparência originais e restaura no reset).
- Partículas: use `em:Emit(n)` com `Rate=0`. **Nesta versão do Roblox não existem `ParticleEmitter.ShapeRadius` nem `ShapeLength`** — não atribua (erro em Runtime); regule por `SpreadAngle`, `Speed`, `Size`, posição.
- UI `MagiaUI`: letterbox 7,5%, barras de vida (Rubra carmesim, Colosso verde; `UI.vida(lado, pct)`), card inicial "RUBRA vs COLOSSO", card final "RUBRA VENCEU!", botão `MAGIA!`. Cuidado: `UIGradient` no próprio `TextButton` tinge o texto e o deixa invisível — use fundo em `Frame` separado com gradiente e texto branco por cima.
- Sons: `FX.SFX` com IDs validados; `FX.som(id, volume, vel, atraso)`; camadas transiente + corpo + cauda, pitch ±6%, pequenos atrasos.

## Armadilhas que já custaram tempo
- `multi_edit` com `old_string: ""` **acrescenta** ao Source; para reenviar o engine, zere `Source = ""` antes (o `send.mjs full` faz isso).
- `UI.criar()` precisa ser chamado **antes** de `UI.reset()` (senão `UI.barras` é nil).
- Eventos com aridade variável: confira `a1/a2` (ver acima).
- `pcall` por evento para um bug de VFX não matar a cena, mas **sempre leia o console** — erros em `pcall` são engolidos silenciosamente.
- Cuidado com atributos/posições logo após `iniciarLuta()` (primeiro quadro ainda zera posições).
- Teste sempre em ciclos completos: início → clímax → fim → card → reset → novo início; observe memória/`#MagiaVFX` e limpeza.

## Checklist de entrega
- [ ] `node gerar.mjs` termina com `>>> FK ok`; `node chk_cam.mjs` termina com `TODOS OS PLANOS OK`.
- [ ] `loadstring(Source)` → `SINTAXE OK`; playtest sem warns `[Magia]` no console.
- [ ] Screenshots cobrindo: card inicial, standoff, orbes, escudo/rugido, esmagamento, feixe, pedra/rebote, pilar, nova, queda, relâmpagos, julgamento (sem white-out), torre, card final, retorno ao card inicial.
- [ ] `BASE` do grade dinâmico == valores atuais do Lighting (Bloom/CC/Exposure/Tint) e luzes da arena domadas (≤1.4).
- [ ] Nenhum plano bloqueado por pilar/parede; lutadores legíveis; UI sem texto invisível; botão `MAGIA!` com texto visível.
- [ ] Reset restaura arena (pilares, torre, lajotas) e `MagiaVFX`/`MagiaAtores` são recriados limpos; nuvens e grade voltam ao `parado` (exp 0.25, bloom 0.50).
- [ ] `save_place` executado (salvar não é publicar); cópia em `RubraVsColosso.rbxl` atualizada.

## Skills irmãs
`criar-animacoes-roblox` (estudar `.rbxl`, curvas medidas), `roblox-cinematic-animation`, `roblox-vfx-animation`, `roblox-animation-vfx`, `roblox-camera`, `roblox-audio`, `roblox-ui`, `roblox-studio-mcp`, `roblox-luau`, `roblox-testing`, `building-maps`.
