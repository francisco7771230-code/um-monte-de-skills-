# ESTUDO DE JOGOS REAIS (baixados em Downloads) — o que os jogos grandes fazem
> Radiografia feita abrindo cada `.rbxl` no Roblox Studio (MCP `open_place` + `execute_luau`) e medindo luz, pós-processamento, céu, VFX, UI e contagem de instâncias. **Só estudo de técnica** — nenhum asset/script/modelo de terceiros foi copiado para o projeto.

## 0. Método (repetível)
1. `save_place` do nosso lugar → `close_place` (se aparecer diálogo "Salvar alterações?", o script `nao_salvar.ps1` clica em "Não salvar" via UI Automation).
2. `open_place { file_path }` → `get_studio_state` até `Edit` → `execute_luau` com `q_estudo.luau` (lê Lighting, efeitos, Sky, Atmosphere, Clouds, luzes, partículas, Beams/Trails/Highlights, SurfaceAppearance/MaterialVariant, materiais das BaseParts e ScreenGuis).
3. `close_place` e próximo arquivo; no fim reabrir `RubraVsColosso.rbxl` (o `studio_id` muda a cada fechamento → atualizar `sid.txt`/args).
4. Resultado bruto em `Temp\opencode\anims\estudo\*.txt`.

## 1. Quadro comparativo
| Jogo | Instâncias | LightingStyle | Clock/Bright | Ambient / OutdoorAmbient | Exposure | Bloom (I/S/T) | ColorCorrection (B/C/S/Tint) | Atmosphere (Dens/Off/Glare/Haze/Cor/Decay) | Luzes |
|---|---|---|---|---|---|---|---|---|---|
| Steal a Food | 4.4k | Soft | 15.6 / 2.8 | (70,70,70) / (140,140,150) | 0 | 0.60/28/1.20 | 0 / 0.10 / 0.30 / (255,248,240) | .28/.25/0/1.0 / (205,225,255)/(255,200,170) | 27 Point (med 1.0, r 19) |
| Steal a Cat | 19.4k | Soft | 14.5 / 3.0 | (255,206,218) / (225,255,255) | 0 | 1.0/24/2.0 | .03/.08/0 / white | .25/.25/1/1 / (170,221,229)/(148,148,119) | 79 (76 Spot) |
| Iron Man Evolution | 51.6k | Soft | 15.2 / 3.0 | (160,144,182) / (170,152,180) | 0 | desligado (0.45/24/2.2) | .03/.12/.30/(255,250,248) + 3 CC desligadas | .29/.10/.40/.80 / (255,216,226)/(196,170,224) | 142 (3 sombras, med 1.7, r 10.5) |
| Be a JoJo Stand | 123.9k | Soft | 0 / 1.3 | (95,80,150) / (115,95,185) | +0.25 | 0.15/20/1.6 | CC1: 0/0.20/-0.12/(255,248,238) + CC2 ligada: 0/0/.08/(225,210,255) | .22/.05/.30/.74 / (165,95,240)/(150,59,220) | 672 Point (med 1.0, r 14, 0 sombra) |
| Aura Monster Simulator | 34.8k | Soft | 0 / 8.0 | (70,70,70) / (11,210,255) | 0 | 1.0/24/2.0 | desligada (0.8/1/1/red) | .395/0/2/1 / (62,108,80)/(22,92,69) | 218 Point (r 8, sombras) |
| God Evolution | 157.9k | Realistic | 14.08 / 3.0 | (78,93,115) / (70,70,70) | 0 | 1.0/42/3.07 | .05/.45/.50/(220,224,255) | .37/0/0/0 / (199,199,199)/(124,124,125) | 68 Point (med 1.9, r 13.5, 0 sombra) |
| Steal A Meme Egg | 96.8k | Soft | 12 / 3.0 | (165,165,165) / (70,70,70) | 0 | desligado (1/24/2) | 0/0/.10/white | — | 6 Point (r 8.3, 0 sombra) |
| DOOMSDAY SuperHero OUTFITS | 144.4k | Soft | 14.4 / 2.5 | (105,147,189) / (63,63,63) | 0 | 1/24/2 | .05/.20/.10/(202,213,229) | .34/1/.30/0 / (46,10,139)/(38,8,113) | 118 (116 Spot **todas com sombra**, r 6.6) |
| Ragdoll System (RoxzyFX) | 7.2k | Soft | 14 / 2.0 | (115,115,120) / (145,145,150) | 0 | — | .05/.10/.15/white | — | 2 Spot (r 16, 0 sombra) |
| SpongeBob Defenders | 21.3k | Soft | 11 / 3.0 | (85,85,127) / (199,197,229) | −0.20 | 1.0/29/1.843 | 0/.40/.10/white | .45/1/.50/2.1 / (17,40,104)/(37,177,220) | 201 (115 Point, 78 Surface, 8 Spot; 27 sombras; med 2.3, r 16.8, max 50) |
| 4 DAYS Fearless Contract | 4.5k | Soft | 14 / 1.98 | (127,127,127) / (127,127,127) | 0 | 0/24/0.95 | ColorGrading **Retro** tonemapper | — | 0 |
| Avengers Evolution | 126.5k | Realistic | 14 / 3.0 | (78,93,115) / (70,70,70) | 0 | 1/42/3.07 | .05/.45/.50/(220,224,255) | .371/0/0/0 / (199,199,199)/(124,124,125) | 43 Point (med 1.8, r 13.2, 0 sombra) |
| **Nosso (Eclipse Carmesim v4)** | ~2.9k | **Realistic** | 0.2 / 1.45 | (18,20,42) / (50,58,108) | **+0.12** (teto +0.26) | **0.45/24/1.20** (teto +0.26) | **0.0/.20/.08**/(236,240,255) | .26/.18/.30/1.3 / (96,116,196)/(132,44,84) | 17 Point (0.9–1.4, r 14–20) + 7 Point "Lua" frias (0.4–1.0, r 40–82, 0 sombra) |

## 2. Padrões que valem copiar (técnica, não asset)
### 2.1 Look noturno "premium" (JoJo Stand é a referência mais próxima do nosso ato)
- `LightingStyle = Soft` (ou Realistic) com `ClockTime = 0`, `Brightness` **baixo (1.3)**, `Ambient` e `OutdoorAmbient` **roxo-azulados** (95,80,150 / 115,95,185), `ExposureCompensation +0.25`, `GeographicLatitude 41` — o luar vem inclinado.
- **Bloom contido**: `Intensity 0.15 / Size 20 / Threshold 1.6` — só neon realmente forte floreia; o resto fica nítido.
- **Atmosphere roxa** (165,95,240) com `Glare 0.3`, `Haze 0.738`, `Density 0.22`, `Offset 0.05` — profundidade sem lavar a cena.
- **DOF suave**: `FarIntensity 0.12 / FocusDistance 90 / InFocusRadius 170 / NearIntensity 0` (nem parece DOF, só tira a dureza do fundo).
- `SunRays 0.06 / Spread 0.6` — raios discretos.
- **Duas ColorCorrections empilhadas**: uma "desbota e contrasta" (Sat -0.12, Contrast +0.2), outra "tinge" (Sat +0.08, Tint lilás 225,210,255). Resultado: split-tone cinematográfico sem shader externo.
- **672 luzes locais pequenas** (r 14, brilho 1.0, sem sombra) — luz de balada/lanterna por objeto; custo controlado porque são baratas e sem sombra.

### 2.2 "Modo ataque" com efeitos pré-criados e desligados (Iron Man Evolution)
- Mantêm **vários** `ColorCorrectionEffect`, `BloomEffect`, `BlurEffect` como filhos do Lighting, **Enabled = false**, e ligam/desligam por ataque (hit flash, slow-mo, rage). Assim não criam/destroem instâncias em combate e o grade vira parte do VFX.
- Nosso equivalente: 1 CC + 1 Bloom + pills de `CLIMA`/`pulso` no `m_main` (mais leve). Se quiser mais "punch", criar 1 CC "impacto" e 1 Bloom "impacto" desligados no Edit e ligar 0,1–0,3 s nos eventos grandes (não é necessário: o pulso já dá o efeito sem custo de troca de estado).
- `DOF` com `FocusDistance 200 / InFocusRadius 400 / FarIntensity 0.10` = quase imperceptível, só "amolece" o horizonte. Bom para gameplay sem atrapalhar leitura.

### 2.3 VFX em escala (Iron Man / JoJo)
- Iron Man: 2.550 MeshParts, 753 Beams, 1.739 ParticleEmitters, 310 SurfaceAppearance — tudo **por personagem/habilidade**. A lição é **orçamento por efeito**: cada ataque tem seu "kit" (partículas + beam + flash + som) e some em <1,5 s. Não é um sistema global.
- JoJo: 2.862 Animations, 2.834 WrapTarget, 2.646 BallSocketConstraint, 2.310 AnimationConstraint, 233 Accessory + 228 AccessoryDescription — personagens são rigs R15 com **AnimationConstraint** e roupas/acessórios via `AccessoryDescription` (UGC). 50k Parts + 12.762 Textures: cenário é "kit-bash" de peças texturizadas, não malhas únicas.
- God Evolution: 1701 `Configuration` + 1701 `ObjectValue`/`CFrameValue` = **catálogo data-driven** de estágios/ovos; 733 Humanoids com HumanoidDescription (avatares reais como NPCs). 1190 ParticleEmitters com `Rate 300`, `Lifetime 0.25–0.3`, `LightEmission 1` — bursts curtos e baratos.
- Aura Monster: `Folder:Effects` com 2.594 objetos e `Folder:Obstacles/Stairs/Spawn` enormes — separação clara de pastas por função (igual nosso `ArenaMagia/Chao|Lajotas|Pilares|Torre|Ruinas|Cristais|Ceu`).
- **Steal A Meme Egg**: 58.603 `Part` + 4.178 `WedgePart` + 1.000 `MeshPart` com **3.652 `Texture`** aplicadas em parts de Plastic/SmoothPlastic — detalhe visual barato (textura em part em vez de malha). 1.521 `ParticleEmitter` (sparkles_main, Rate 22–27, Lifetime 2–3,5) + 670 `Beam` + 1.289 `UIGradient` + 2.497 `UIStroke`. Truque: `BlurEffect Enabled=true Size=0` (pronto para ligar por tween) e `BlurEffect` Size 0 também no DOOMSDAY.
- **DOOMSDAY SuperHero OUTFITS**: catálogo de **4.753 `AccessoryDescription` + 4.746 `Accessory`** (padrão de vitrine de roupas/acessórios), 242 `SurfaceAppearance` nos heróis, 1504 Neon. Atmosfera roxo-profunda `(46,10,139)/(38,8,113)` com `Offset=1, Glare=0.3, Haze=0` — véu índigo denso. **Armadilha**: 116 SpotLights *todas* com `Shadows=true` (caríssimo; não copiar em cena com muitas luzes).
- **Ragdoll System (RoxzyFX)**: 462 `Animation`, 60 `AnimationConstraint`, 56 `BallSocketConstraint`, 299 `NoCollisionConstraint`, 245 `Pose` — ragdoll de verdade é rig R15 com constraints (não CFrame puro); partículas de poeira/impacto com **Rate 300–400 e Lifetime 0,5–1 s** (bursts), CC suave `.05/.10/.15`.
- **SpongeBob Defenders (tower defense com "cara de desenho premium")**: 240 `Beam`, 122 `SurfaceAppearance`, 1187 Models, 1962 Bones, 2179 MeshParts, 58 ParticleEmitters com Rate **160–200** e Lifetime 1,5–3 s (fumaça/rastro), 201 luzes (78 **SurfaceLight** + 115 Point + 8 Spot, 27 com sombra). Primeiro jogo da amostra com **ExposureCompensation negativo (−0.20)** + `Contrast 0.40` + `Bloom 1/29/1.843` (threshold alto) + `Atmosphere Density 0.45 / Haze 2.1` azul-petróleo `(17,40,104)/(37,177,220)` + `Clouds Cover 0.8 Density 0.05` verde — cartum noturno "rico" sem estourar. DOF com `InFocusRadius 200` (o segundo DOF desligado com raio 5 é só template).
- **4 DAYS Fearless Contract**: 4,5k instâncias, quase tudo lógica (1225 ScriptDebugger/1215 ModuleScript — o jogo nem carrega cenário no save); única lição: `ColorGradingEffect.TonemapperPreset = Retro` como look global (não usar em cena realista).
- **Avengers Evolution**: 126,5k instâncias, `Realistic`, **3969 `Animation` + 3964 `AnimationConstraint` + 3696 `BallSocketConstraint`** (rigs R15 com animação real + constraints), 5552 MeshParts, 3696 WrapTarget, pasta `Cutscenes` (693) + `Camera` (624) — **cutscenes dirigidas por câmera** com 43 PointLights sem sombra (med 1.8, r 13.2), 774 ParticleEmitters em **bursts curtos** (Rate 300, Lifetime 0,25–0,3, LightEmission 1, Orientação VelocityParallel — faíscas/rastros), CC `.05/.45/.50/(220,224,255)` + Bloom `1/42/3.07` + DOF `Far 1/125/0` + 2 Blurs (um Size 2, outro Size 0). Mesmo look "HDR agressivo" de simulador do God Evolution; serve como referência de orçamento de VFX (poucas luzes, muitas partículas baratas).
- **Goku Evolution (10,7 MB)**: `open_place` estourou o timeout (>120 s) — pular; lugares >8–10 MB não abrem pelo MCP com confiança.

### 2.4 Céu e nuvens
- 4 de 6 usam `Clouds` ligado no Terrain com `Cover 0.5–0.55`, `Density 0.5`; Steal a Food/Cat usam texto de nuvem branca; nosso `(118,104,168)` violeta combina com o eclipse.
- Sky com skybox custom (`rbxassetid://...`) ou texturas padrão `rbxasset://textures/sky/sky512_*.tex`; JoJo usa `StarCount 5000`, `MoonTextureId 6444320592`, `SunTextureId 6196665106` (assets públicos gratuitos do catálogo Roblox).
- Aura Monster zera `StarCount`, põe `MoonAngularSize 0` e `Atmosphere Density 0.395` + `Glare 2` para um céu "esverdeado de energia" (outdoorAmbient (11,210,255) e ColorShift verde) — truque de grade por cor de ambiente.

### 2.5 Números de performance observados
- Jogos de sucesso com 20k–160k instâncias usam **luzes sem sombra** (0–3 com sombra em 68–672 luzes) — igual nosso preset (0 sombras).
- UIs: 300–3.249 `UIStroke`, 227–1.825 `UIGradient` — UI rica pesa pouco em triângulos; o custo é draw call de imagem.
- Partículas: `Rate` alto só em bursts de 0,25–0,5 s; `Lifetime` curto (0.3–1.5). Nós usamos `Rate = 0` + `Emit(n)` (mais barato ainda).

## 3. O que NÃO copiar / armadilhas
- `Lighting.Brightness = 8` (Aura Monster) e `Sky` sem estrelas: funciona só porque o cenário todo é neon; em pedra real estoura.
- `Bloom.Intensity 1 / Threshold 2` do God Evolution com `ColorCorrection Contrast 0.45, Saturation 0.5` = visual "HDR agressivo" de simulador; em cena cinematográfica fica "IA/amador".
- `Atmosphere.Density 0.395 + Glare 2` = névoa densa; em arena fechada tira contraste.
- `DOF Enabled=true` com `FocusDistance 0.05` (default) borra tudo — sempre configurar antes de ligar.
- Dezenas de `ColorCorrection` extras desligadas: ok como padrão, mas lembre de manter **só um** ligado por vez (o último parenteado vale em `ColorGradingEffect`).
- Vários desses `.rbxl` são `saveinstance` de jogos de terceiros — **não redistribuir** nada; usar só como referência de estudo.

## 4. Decisões aplicadas ao Rubra vs Colosso nesta rodada
1. **Preset Eclipse Carmesim v2** (mais frio, menos rosa): `Brightness 1.45`, `Ambient (16,18,42)`, `OutdoorAmbient (46,56,112)`, `Atmosphere Color (96,116,196) / Decay (132,44,84) / Haze 1.3`, `Bloom 0.5/24/1.12`, `CC .02/.16/.04/(236,240,255)`, `DOF 0.22/46/90`, `SunRays .04/.4`.
2. **Luzes locais da arena domadas**: cristais 2.0→0.9 (r 15), chamas dos pilares 2.2→1.0 (r 14), braseiros 2.4→1.3 (r 18), cristal da torre 3.0→1.4 (r 20). Fim do "pink wash" na pedra.
3. **Grade dinâmico por ato** (`CLIMA` + `pulso` no `m_main`): exposição/bloom/saturação/contraste/tint interpolados por `tAnim` e pulsos exponenciais nos eventos (Nova +0.34 exp, Julgamento +0.24, Pilar +0.22, Feixe +0.20...).
4. **Qualidade adaptativa**: se `SavedQualityLevel <= 4` → DOF/SunRays off, Bloom.Size 20, Atmosphere.Density ×0.75.
5. **Nuvens animadas** lentamente (`Cover 0.55 ± 0.05`, `Density 0.5 ± 0.06`) — barato, dá vida ao céu.
6. **Julgamento sem white-out**: pilar branco gigante (130 studs) trocado por pilares rosa/carmesim mais finos e transparentes; explosão principal com `fundo = COR.rosa` e raio 14 (era 16,5 branco).
7. **Botão MAGIA!** com fundo em Frame interno (corrige texto invisível por UIGradient no TextButton), texto branco com stroke; hover/press por `UIScale`.
8. **UI v2**: ghost bar (dano segurado 0,16 s e desce em 0,42 s), cards com faixa em gradiente de alfa (transparente→tinta→transparente) e entrada escalonada dos textos, letreiro 7,5%.

## 4b. Passe v3 — "acabamento" (o que mudou depois do playtest run3/run4)
**Diagnóstico (visão de cima + playtest):** 495 das 609 partes da arena eram Neon e só 75 Slate + 36 Concrete — as ruínas (21 muros de 10–20 studs) eram blocos Slate `(26,22,40)` sem luz nenhuma em cima → **silhuetas pretas** contra o céu; a pedra era um "vazado" entre neons. No card inicial (câmera S1 antiga, az 18/el 4/dist 34) o fundo era quase todo preto.
1. **`acabamento_arena.luau`** (Edit, idempotente, roda DEPOIS de `visual_filme.luau`/`arena_magia.luau`):
   - **Pedra cinza-neutra levemente quente** (não roxa!) para a luz azul do luar não saturar tudo em azul: ruínas `(26,22,40)→(82,78,88)`, `(44,38,64)→(100,96,106)`, `(62,54,88)→(120,116,124)`; chão `(52,48,64)` e `(26,24,38)`; lajotas `(84,80,96)`. O script aceita todas as gerações anteriores de cor (mapa) → rodar 2× não altera nada.
   - **126 peças de arquitetura baratas** (Folder `DetalhesRuinas`, filho de `ArenaMagia`): por muro → `Plinto` (base +1,8), `Cornija` (topo +1,6×1,3), `Faixa` a 62% da altura, `Coroa` (WedgePart inclinada para dentro, tamanho/offset determinísticos por índice) e 2 `Contraforte` na face voltada para a arena (detectada por normalizada(-pos)). `CastShadow=false` em tudo (só custo de geometria, ~126 parts).
   - **7 PointLights "Lua"** (Folder `LuzesLua`, hosts invisíveis 0,2×0,2×0,2, `Shadows=false`): `LuaAlta (0,34,−28) 150,168,255 b1.0 r82`, `LuaNorte (0,28,−50) b0.7 r62`, `LuaOeste/Leste (±32,26,8) b0.55 r50`, `LuaSul (0,14,26) b0.4 r40`, `LuaSulOeste/Leste (±14,16,30) b0.6 r42`. Total arena = 24 PointLights (17 originais + 7 luar), todas sem sombra.
   - `OutdoorAmbient → (50,58,108)`, `Ambient → (18,20,42)`.
2. **Teto de exposição/bloom no grade (`m_main.luau`)**: com a pedra mais clara o topo do CLIMA + pulsos estourava em branco (feixe/nova/julgamento). Agora `eDev = min(k[1]+pulso.exp, 0.26)` e `bDev = min(k[2]+pulso.bloom, 0.26)` → exposição máxima 0.51, bloom máximo 0.76. CLIMA v3 mais contido (topo 0.22 exp / 0.25 bloom em 10.02) e pulsos reduzidos (esmagar 0.12/0.10, feixeFim 0.14/0.12, pilar 0.14/0.12, nova 0.22/0.20, julgamento 0.16/0.12, rebater 0.07/0.08, relâmpago 0.09/0.10, queda/torre 0.05/0.05, card 0.04/0.06).
3. **Câmera S1 (establishing + card inicial)**: primeiro quadro mudou de `(tx 0, ty 5.8, tz −0.8, az 18, el 4, dist 34, fov 66)` para **`(0, 6.6, −1.5, az 30, el 10, dist 30, fov 54)`** → câmera a ~(14.8, 11.8, 24.1) em 3/4 sudeste, mostrando o mosaico de lajotas, o anel de pilares, as ruínas iluminadas e a torre; empurra para `(0,5.7,0.4, az 7, el 8, dist 22, fov 58)` em 2,1 s. `chk_cam` OK.
4. **Lições de medição**:
   - A primeira captura logo após `Game Started` (0,4–1,6 s) pode sair **escura** (luzes/streaming ainda assentando); espere ~2–3 s ou capture no meio do ciclo para julgar luz.
   - Para julgar a luz de um ângulo sem gastar playtest: `shot.mjs Edit <nome> <png> --cam x y z --look x y z` no Edit dá a mesma iluminação (sem personagens/UI).
   - `Set-Content -Encoding UTF8` do PowerShell 5.1 grava **BOM** — remover com `[IO.File]::WriteAllText(path, text, (New-Object Text.UTF8Encoding($false)))` (o build aguenta, mas a regra é UTF-8 sem BOM).

## 4c. Passe v4 — "grade rica" + luzes de VFX domadas (playtest run8/run9)
**Diagnóstico:** mesmo com o teto de exposição, o frame do feixe (t≈5,5 s) e o da explosão ainda saíam lavados de rosa/branco. A causa não era o `CLIMA`: eram as **PointLights temporárias do `s_fx.luau`** (estalo 7×força / r 15×força; orbe 6 / r 14; feixe 9 / r 34; domo 5 / r 3×raio; luz de impacto 16 / r 40; explosão 14×força / r até 70) iluminando a pedra agora clara. Luz de VFX em Roblox não tem sombra nem falloff físico: 16 de brilho com raio 40 "acende" meia arena.
1. **Orçamento das luzes de VFX** (`src/s_fx.luau`): estalo `3.2×força` / r `11×força`; orbe `3.5` / r `12`; feixe `4` / r `min(30, 10+largura×3.5)`; domo `2.6` / r `raio×2.4`; impacto `6.5` / r `28`; explosão `6×força` / r `min(46, raio×3.4)`.
2. **Grade v4 "rica"** (lição SpongeBob Defenders: `ExposureCompensation −0.20`, `Contrast 0.40`, `Bloom threshold 1.84`; Avengers: `Contrast 0.45`, `Threshold 3.07`): baixar a exposição base e subir contraste/threshold deixa a noite profunda sem leitoso. Valores finais (sincronizados em `visual_filme.luau`, `ajuste_luz.luau`, `arena_magia.luau` e no `BASE` do `m_main.luau`): `Exposure 0.12`, `CC Brightness 0.0 / Contrast 0.20 / Saturation 0.08 / Tint (236,240,255)`, `Bloom 0.45 / 24 / Threshold 1.20`. Com o teto (+0.26) a exposição máxima vira 0.38 e o bloom máximo 0.71.
3. **Resultado no playtest (run9)**: card inicial (`parado`, câmera S1 nova) rico e legível; feixe (t≈5,5) sem estouro; Nova (t≈8,5) dramática com coluna de luz central; pós-Nova e card final coloridos e nítidos; HUD (barras + fantasma + botão MAGIA!) ok.
4. **Observação de captura**: nos primeiros ~2 s depois de `Game Started` o viewport do playtest ainda renderiza **escuro** (aquecimento de luz/streaming do Studio); a partir de ~6–8 s fica normal. Em jogo publicado o jogador passa pelo carregamento, então não afeta; para julgar, capture depois de ~3 s ou no meio do ciclo.
5. **Ordem dos scripts no Edit**: `visual_filme.luau` (ou `arena_magia.luau`) → `ajuste_luz.luau` → `acabamento_arena.luau` → `save_place` → `send.mjs full` (engine) → `save_place`.

## 5. Próximos estudos sugeridos (quando quiser)
- Abrir `TowerDefense.rbxlx` (Documents\Projeto Padrão) e `SpongeBob Defenders`/`Avengers Evolution`/`Goku Evolution` (10 MB, cuidado com timeout do `open_place`) para mais números de luz/VFX.
- Medir draw calls/triângulos no MicroProfiler (Ctrl+Alt+F6) no pico da Nova e do Julgamento.
- Testar `EditableMesh` (cristais/estátuas) e `generate_mesh`/`generate_material` do Assistant para cenário sem Blender; ou `Texture` em parts (padrão Meme Egg) para relevo de pedra sem malha.
- Criar 1–2 CC/Bloom "impacto" desligados (padrão Iron Man) se quiser punch extra sem custo de script.
- Ideia de acabamento 2: arcos romanos entre pilares usando WedgeParts/Unions e estandartes (Parts finas) no topo das ruínas; vinhas emissivas (Beams) nas paredes.
