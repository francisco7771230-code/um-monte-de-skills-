# Estudos (dezembro de 2026)

Medições feitas com `scripts/analisar.mjs` e leitura dos scripts extraídos dos `.rbxl` do workspace.
"Quadro" = 1/60 s quando não dito outra coisa. Onde é leitura de código (e não estatística do arquivo), está marcado.

## Jogos e projetos

| Arquivo | Instâncias | Scripts | Animação | Para estudar |
|---|---|---|---|---|
| `place 77301670644441 GRIZZLY BEAR Luuynixs Animations.rbxl` | 893 | 130 (2,6 MB) | IDs em `AnimationConfig` (61 cenas), sem KeyframeSequence | câmera, flash, filtros, letterbox, VFX por cena |
| `place 85637243815193 Trending Animations Hub.rbxl` | 3.056 | 679 (6,4 MB, muito React) | clipes binários próprios (não salvos no arquivo) | formato de timeline, easings, motor de VFX |
| `place 136460419181484 LEGACY UMA Unknown Meme Animation.rbxl` | 18.017 | 98 (718 KB) | 880 `Animation`, 404 IDs distintos, 384 Motor6D | animação por marcadores, palco, luzes |
| `RoubaOBrainrot/RoubaOBrainrot.rbxl` (+ `src/`) | 1.240 | 3 (44 KB) | nenhuma (scripts próprios) | golpe em 3 tempos, texto flutuante, toasts |
| `Animacoes/Estelar` (projeto local) | — | 1 engine (≈50 KB) + gerador | engine própria, 9,8 s a 60 fps | referência completa de animação + VFX |

Nenhum dos três `.rbxl` de hub guarda `KeyframeSequence`/`CurveAnimation`: as poses do corpo não foram estudadas; tudo abaixo é ritmo, câmera, UI e VFX.

## GRIZZLY BEAR — Luuynixs Animations

**Catálogo (`AnimationConfig`, 61 cenas)**
- Toda cena tem `RigAnimations` (poses vêm de animações publicadas por ID); 57 têm `Lighting`, 55 `DepthOfField`, 12 `FOV`, 5 marcadas `Flashing`, 2 `PartIcles`, 1 `CameraPumps` (2 faixas), 1 `StageLight`, 1 `ImpactFrames`, 1 `ViewportEffect`, 1 `MirrorFlip`, 1 `EdgeScribbles`.
- Tweens (fora de libs): 156; duração mín 0,05 s · p25 0,15 · **mediana 0,22** · p75 0,35 · máx 20. Curvas: Quad Out 80, Quint Out 34, Back Out 23, Quad In 5, Sine InOut 5, Quint In 3.

**Efeitos de tela (`VisualEffects`, lidos em `EffectsController`)**
| Tipo | Ocorrências | Medida | Regra |
|---|---|---|---|
| WhiteFlash | 5 | total 0,133–0,167 s; subida **0,033 s** (2 quadros); queda 0,10–0,133 s | transparência 1→0 até `Peak`, depois 0→1 até `End`. Com `reduceFlash`, alfa vira 30% |
| Fade | 2 | `FadeDuration` 0,083 s e 2,2 s | preto entrando linear (`1 - clamp((f-Start)/FadeDuration)`) |
| FadeOut | 1 | 0,25 s | preto saindo linear no intervalo |
| Black | 2 | 2,5 s e longo | preto opaco fixo |
| Flicker | 1 | 3,0 s | `Flashlight.Enabled = 0.5 < math.random()` a cada 1–6 centésimos (0,01–0,06 s) |
| EndCard / DiscordCall | 1 / 2 | — | UI de créditos / chamada com avatares |

**Tremor e FOV (`SceneRenderController`, `EclipseFX`)**
- `CameraShakes` por faixa de quadros: `CFrame.Angles(rad(noise(t·Speed,1,1)·2·I), rad(noise(2,t·Speed,2)·2·I), rad(noise(3,3,t·Speed)·2·I))`; `Speed` padrão 30, `Intensity` padrão 1 (graus).
- Tremor do EclipseFX (por efeito, valores animáveis): posição = `noise·0,25·Strength` studs em X/Y; rotação = `noise·0,04363·Strength` rad (≈2,5°·Strength) em X/Y e metade no roll; `v = quadro/60·Speed` (Speed padrão 10).
- `CameraPumps` (cena "COME TO BRAZIL"): 126 BPM, Intensity 3, duas faixas de 4,7 s e 5,2 s. Fórmula: `FOV -= ((1 - (t·BPM/60 % 1))^3 · Intensity)` — o FOV afunda na batida e volta.
- `FOVData`: keyframes em quadros com easing por trecho (Style/Dir, padrão Linear; Constant segura); interpolação por busca binária. `FOV` fixo da cena (padrão 70) quando não há curva.
- Ordem do frame: `CFrame = EclipseFX.CameraCFrame ou CamPart.CFrame`, multiplica `ShakeCFrame`, soma `CameraShakes`; `FieldOfView = EclipseFX.FOV ou fovAt(q) ou cena.FOV ou 70 + pump`.

**Filtros (`MoonFX`, keyframes `MoonAnimator`)**
- Faixa `From..To` com `Transparency` (intensidade = 1 − Transparency) e `Fade` (padrão 6 quadros) em cada ponta: `a = intensidade · min(clamp((f-From)/Fade), clamp((To-f)/Fade))`. Entre faixas sobrepostas vence a mais forte.
- Aplica em `ColorCorrectionEffect`: `TintColor = branco:Lerp(cor, a)`, `Saturation`, `Contrast`, `Brightness` vezes `a`; desliga quando `a = 0`.
- `reduceFlash`: Brightness ≤ 0,1, Contrast ≤ 0,2, tint puxado 50% para branco. Cenas `Flashing`: overlay cinza 20% com transparência 0,35 + ColorCorrection Saturation −0,4.
- `sampleTrack`: keyframes `{Frame, Value, Ease, EaseDir}` com `TweenService:GetValue` e lerp de número/Color3/CFrame/Vector3/Vector2/UDim2.
- `ImpactFrames`: `ImageLabel` de tela cheia durante `From..To` com imagem e transparência.
- `Drawings`: flipbook em `SurfaceGui` a 12 fps padrão; índice `floor((f-From)/60·fps)`, grade (`Grid`) ou lista de imagens, loop opcional.

**Palco e câmera**
- `ViewportEffect` clona o rig para um `ViewportFrame` e esconde o mundo; `MirrorFlip` alterna espelhamento em quadros marcados `Flip`; `EdgeScribbles` desenha traços animados nas bordas; `Props` aparecem/somem em `StartFrame`/`HideFrame`; `StageLight` acende um `SpotLight` em faixas de quadros.
- `Flicker` também pisca `CamPart.Flashlight`; `prepare` salva/restaura propriedades antes de mexer no personagem (heads R6/R15, acessórios, `Motor6D`).

## Trending Animations Hub

**Formato de clipe (`Shared/Clip/ClipFormat`, versão 1)**
- Cabeçalho: magic `0x434C4950` ("CLIP"), versão u16, `looped` u8, `fps` f64, `frames` u32; depois tabela de strings e blocos.
- `targets`: `{kind = Map(0) | Game(1) | Camera(2), path[], joint?, class?}`.
- `eases`: `{style, dir, p1, p2}` (p1/p2 = bézier cúbico).
- `channels`: `{target, prop, mode = Lerp(0) | Step(1) | Action(2), keys[{time u32, ease u16, value}]}`.
- `markers`: `{target, frame, width, name, data}`; `sounds`: `{id, at, from, to, volume, speed(1), fade(0), pitch(1)}`.
- Ações: Câmera `AttachToPart`, `LookAtPart`; Humanoid `PlayEmote`, `MoveTo`, `Move`, `EquipTool`, `ChangeState`, `AddAccessory`, `RemoveAccessories`, `TakeDamage`, `UnequipTools`; ParticleEmitter `Emit`, `Clear`; Sound `PlayOnce`, `SetTime`, `Play`, `Resume`, `Pause`, `Stop`.

**Easings (`Shared/Clip/Ease`)**
- Estilos: Linear, Constant, Sine, Quad, Cubic, Quart, Quint, Sextic, Expo, Circ, Back, Bounce, Elastic. Direções: In, Out, InOut, OutIn.
- Parâmetros: Elastic `Amplitude 1`, `Period 0,3`; Back `Overshoot 1,70158`. Bézier cúbico em `EclipseFX` e `SceneRenderController` usa `{0.42, 0, 0.58, 1}` como padrão (ease-in-out clássico).

**Catálogo (`Registry/Animations`)**
- 23 cutscenes; campos: `slots` (1–7 jogadores), `sounds` com `at` (quadro), `volume`, `pitch`, `speed`, `fade`, `from`; `refs` ligam ações a rigs de câmera (`WhatatoadsCamerarig/camera`); `flashing = true` em 3; `settings` (green-screen, hide-objects, freeze, select…); `copies` (clona o jogador para truques de cena).

**Motor de VFX**
- `Part_Icles` (~80 módulos): todo efeito é um "Graph" com keyframes; Emit, EmitAttachment, EmitAnimate, EmitModel, TrailEmitter, Lightning, Rocks, Rope, Distortion (Ripple/Wave/Noise/Bulge/Pinch), CameraShake, Highlight, PointLight, ScreenEmit/ImageEmit (flipbooks em tela), Reactor, Force, Turbulence, Timescale, Flipbook, Pool, PreSimulate, ZOffset, Matte. Teto `MAX_ACTIVE_PARTICLES = 1000`; pausa quando a janela perde foco.
- `ForgeVFX`: efeitos `bezier`, `lightning`, `camera_shake`, `shockwave_ring`, `shockwave_line`, `shockwave_debris`.
- `EclipseShake` (envelope): `Amplitude 1`, `Frequency 1`, `FadeInTime 1`, `FadeOutTime 1`, `SustainTime 0`, `PositionInfluence`/`RotationInfluence` vetoriais. `v = (tempo + offset)/Frequency`; ruído 3 eixos `(noise(v,0), noise(0,v), noise(v,v))/2 · Amplitude · envelope`; envelope sobe linear em FadeIn, segura, cai linear em FadeOut. `InverseSquare(distância)` = `A/max(d,1)²`. Bind em `RenderStepped`/`BindToRenderStep` com nome único e limpeza no Stop.
- `EclipseVFXLegacy` (403 KB): runtime de efeitos por atributos — `TimeScale_Start/End`, `Scale_Start/End`, `SpinRotation`, Beam `EffectDuration`, `StartWidth0`, `EndTransparencyScale`, tag `Shockwave`, `BezierParticle`.
- Tweens medidos no arquivo: só 2 fora de libs (0,5 s e 1 s, Quad Out e Sine InOut) — a animação real vem dos clipes.

## LEGACY UMA — Unknown Meme Animation

- 880 objetos `Animation` (404 IDs distintos), 384 `Motor6D`, 146 `Sound`, 32 `Humanoid`/30 `Animator`, 85 `SpotLight` + 33 `SurfaceLight` + 32 `PointLight`, 20 `Sky`, 10 `Beam`, 81 `ImageLabel`, 11 `SurfaceGui`.
- Tweens (fora de libs): 17; mín 0,1 · p25 0,25 · **mediana 0,5** · p75 2 · máx 4 s. Curvas: Quad Out 12, Sine Out 3, Linear InOut 2.
- **Show por marcadores**: `Animator:GetMarkerReachedSignal("Nome")` dispara UI, flash, explosão, fogo, troca de objetos e sons no quadro exato — ex.: `TweenWhiteScreen` chama `ScreenFade(WhiteScreen, 0.15)`, `KorekTrue/False` liga/desliga explosão e fogo, `BlackSkyLightingEffect`, `DynamiteTrue/False`, `Tahu1Ada/Hilang`, `Rock1True/False`, `ChairTrue/False`, `TrueAllUI`, `TrueDebit/FalseDebit`.
- Truques de palco: várias cópias do personagem (normal + transparente) para crossfade/posição; `AdjustSpeed(0)` congela tracks para posar, `AdjustSpeed(1)` solta; `Camera.FieldOfView` alterna 70 ↔ 60 com tweens (`FOV60`, `FOV65`); teste de roll por `RenderStepped` multiplicando `CFrame.new(0,0,0, 1,0,0, 0,r,0, 0,0,1)`; luz/atmosfera individual (`AtmosphereLighting`); corredor de `Sky` (20) para trocar céu; pacotes de rosto trocam `Decal` "face".

## RoubaOBrainrot (projeto local)

- 3 scripts (44 KB), 9 tweens (0,08–0,35 s; mediana 0,15; Quad Out 8, Quad InOut 1), 9 `BillboardGui`, `BloomEffect`, `ColorCorrectionEffect`, `SunRaysEffect`, `Atmosphere`.
- Golpe do chinelo (`ClientMain`): windup 0,08 s (sobe +0,5 e gira +55°) → slash 0,10 s (−0,5 / −0,6, −110°) → volta 0,18 s (Quad InOut), editando `RightGrip.C0` (ou `Tool.Grip` sem grip). Total ≈0,36 s.
- Texto flutuante: sobe 3,6 studs em 0,55–0,9 s (Quad Out), texto some em Quad In; `"PAF!"` 0,55 s; depósito `+$N/s` 0,9 s.
- Toast: escala 0,88→1 em 0,15 s; segura 3,6 s; fade 0,35 s; cor por tipo (sucesso/erro/aviso/info).
- Esteira: `RunService.RenderStepped` move marcas em X e reembrulha no fim (loop por módulo), sem tween.

## Ascensão Estelar (referência própria, 9,8 s)

- **Curvas**: spline cúbica monótona (Hermite com tangente limitada por `min` das inclinações vizinhas; `prepare` + `evalCurve` em `engine.luau`). Poses em graus; `rootUp` em studs; camada de vida = senos de 3,6/3,8/4,1/4,3/5,1 s com fases diferentes, amplitude `lifeAmp`.
- **Trava de chão**: `legsMinY` mede os 8 cantos das duas pernas R6 e sobe o root por `low · groundEnv` (1 no chão, 0 no ar). `groundEnv` cai a 0 em 0,1 s no salto e volta em 0,1 s na aterrissagem.
- **Rig**: R6 por CFrames diretos (`root → torso → cabeça/braços/pernas` com pivôs ±1, ±0,5); R15 captura CFrames relativos, acha pivôs (cintura, pescoço, ombros, cotovelos, quadris, joelhos) e aplica rotações "about pivot". Desliga `Motor6D`, tracks, `AutoRotate`, `WalkSpeed`; tudo restaurado no fim.
- **Planos** (câmera orbital: azimute, elevação, distância, alvo x/y/z, FOV, roll — todos spline):
  0–1,2 O Despertar · 1,2–2,45 Concentração · 2,45–3,55 Salto Estelar · 3,55–4,85 Dança das Estrelas · 4,85–5,8 Meteoro (corte: az −36→−34, el −10→−14, dist 9,4→15,5, alvo y 8,1→4,2) · 5,8–6,45 Impacto · 6,45–7,55 Herói · 7,55–9,8 Ascensão. FOV de 40 a 70.
- **Eventos**: círculo 1,05 (cheio 2,25), lançamento 2,45, ápice 3,95, mergulho 4,85, impacto 5,8, herói 7,15, título entra 7,4 e sai 9,1, letterbox entra 0,15 e sai 9,4, fim 9,8.
- **Tremores** (amp em studs, decaimento `(1-u)²`, ruído senoidal 97/113/127 Hz + 61/151/173 Hz; roll 1,15×; sway de respiração 0,018 studs e 0,12°):
  lançamento 0,14/0,55 s · ápice 0,06/0,45 · mergulho 0,16/0,50 · **impacto 0,60/1,05** · herói 0,11/0,50.
- **Flash** (`(1 - idade/dur)² · pico`): impacto 0,34 s pico 0,85 · lançamento 0,22/0,45 · herói 0,30/0,28 · mergulho 0,18/0,22.
- **UI**: letterbox 10% de altura (0,5 s entrada easeOutCubic, 0,45 s saída); título entra em 0,45 s subindo 26 px e sai em 0,4 s subindo 14 px, com sombra e gradiente; véu de flash em `Frame` ZIndex 6.
- **VFX**: anel no chão (0,95 s, raio 0,5→7,4 com easeOutBack, 8 barras + 12 runas girando), 2 cilindros de onda de choque (0,85 s, +12,5/+17 raio, alfa `(1-k)^1,6`; no ápice +8,5 violeta; no herói +6,4 dourado), pilar de luz 16 studs (carga 2,9→1,0 e pulsos), aura no tronco (violeta→dourada no herói), sigilo de 8 pontas voltado para a câmera (easeOutBack, 1,15 s), núcleo com `PointLight` (brilho até ~4) + rastro + `Highlight` (preenchimento até 0,38, contorno até 0,82), 6 coletores em anel sugando energia, brasas ambientes, fumaça, explosões com `Acceleration` (chão −22, núcleo −5, fumaça +1,4). Paleta: ciano (88,226,255), ciano fundo (46,140,255), violeta (150,92,255), dourado (255,212,110), branco (255,252,240), noite (18,16,48).
- **Rajadas** (`Emit(n)`): lançamento chão 40 + núcleo 20 · ápice núcleo 60 · mergulho núcleo 18 · impacto chão 72 + núcleo 40 + fumaça 16 · herói núcleo 30 + chão 26. Partículas de contínuo: rastro chega a 85/s no ar; brasas 16/s; coletores 13/s cada.
- **Pós**: Bloom 1,05 / tamanho 26 / threshold 0,92; ColorCorrection saturação 0,16, contraste 0,07, brilho 0,02, tint (232,238,255) — ambos temporários.
- **Som** (original): moeda 0,22 vol pitch 0,7 em 1,15 s; whoosh no lançamento (0,65 / 1,15); no ápice moedas em cascata (1,0 → 1,19 → 1,5, +0,11 s e +0,22 s) + fanfarra 0,38/1,2; mergulho whoosh grave (0,58/0,72); impacto pop 0,85/0,55 + whoosh 0,8/0,5; herói fanfarra 0,55/1,02 + moedas 1,26 e 1,6.
- **Robustez**: `BindToRenderStep` no `Camera.Value + 5`; cada frame em `pcall`; `xpcall` externo; encerra se personagem sumir; `cleanup` idempotente; gatilho por `SendingMessage`, `MessageReceived` e `Chatted` com texto normalizado (`test`, `test1`, `/test`, `/test1`); dica visual que some sozinha.

## Padrões que se repetem
1. Quase tudo é **Out** (Quad/Quint/Back); In aparece só em saída/queda.
2. Impacto = pulso curto e forte, decaimento quadrático; flash mais rápido que o tremor.
3. Câmera nunca é só FOV: distância, alvo, ângulo e roll contam mais.
4. Efeitos de tela em camadas: flash + letterbox + filtro + UI; mundo com ondas/partículas/pós-processamento; tudo desligado ao final.
5. Sincronia vem de dados (eventos em quadros, marcadores ou keyframes), não de `task.wait` soltos.
6. Acessibilidade: redução de flash por multiplicador (30%) ou tonalização; pausa fora de foco no motor grande.
