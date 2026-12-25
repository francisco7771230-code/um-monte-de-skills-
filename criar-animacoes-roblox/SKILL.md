---
name: criar-animacoes-roblox
description: Estuda arquivos .rbxl do Roblox (animações, câmera, flash, tremor, UI e VFX), mede ritmo, curvas e envelopes, e cria animações originais R6/R15 com câmera cinematográfica, efeitos e comando de chat. Use quando pedirem para analisar animações ou VFX de jogos do Roblox, criar dança, emote, cutscene, efeito de câmera, flash, tremor ou partículas.
---

# Animações e VFX no Roblox

Responda em português. Leia `references/estudos.md` (números medidos nos jogos do workspace) e `references/vfx.md` (receitas prontas) antes de criar ou opinar.

## Analisar um jogo (.rbxl)
```
node scripts/analisar.mjs jogo.rbxl [outro.rbxl ...] [--extract pasta] [--list N]
```
- `scripts/analisar.mjs` é autossuficiente (Node 22.15+; sem `pip`). Lê zstd e LZ4, conta classes, keyframes salvos, IDs de animação, tweens (duração e curva), uso de câmera/noise/emit e inventário de VFX.
- `--extract pasta` grava todos os scripts (inclusive aninhados) para leitura; `--list N` mostra os maiores. Alternativa com Python: `pip install lz4 zstandard numpy` e `python scripts/analisar.py jogo.rbxl`.
- Só o que estiver medido entra em `references/estudos.md`. Diga sempre o que é número medido e o que é leitura de código.
- Se houver só IDs de animação (sem `KeyframeSequence`/`CurveAnimation`), diga que as poses do corpo não estão no arquivo e peça um vídeo ou o `KeyframeSequence`/export do MoonAnimator. Com vídeo: `ffmpeg -i video.mp4 -vf fps=30 q_%04d.png`.
- Para caçar VFX: extraia, procure módulos com nomes como `FX`, `VFX`, `Shake`, `Flash`, `Trail`, `Beam`, `Particles`, `Emit`, `Lightning`, `Shockwave`, `Cutscene`, `Director`; leia o orquestrador primeiro e depois os efeitos folha. Anote constantes (tempos, amplitudes, cores, taxas).

## O que os jogos do workspace mostram
- **GRIZZLY BEAR** (hub de 61 cenas): flash branco de 0,13–0,17 s (sobe em 2 quadros, cai em 6–8); tremor por `math.noise`; bomba de FOV no ritmo (126 BPM, −3° por batida); filtros de cor com fade simétrico; modo "reduce flash".
- **Trending Animations Hub**: formato de clipe próprio (alvos Mapa/Jogo/Câmera, canais com keyframes, eases, marcadores, sons e ações); 13 estilos de easing + bézier; motor de partículas com pool, teto de ~1000 partículas e envelope de tremor linear.
- **LEGACY UMA** (880 animações, 404 IDs): marcadores do `Animator` (`GetMarkerReachedSignal`) disparam flash, explosão, som e troca de objetos no compasso exato da animação.
- **RoubaOBrainrot** (projeto local): golpe em 3 tempos 0,08 → 0,10 → 0,18 s; texto flutuante e toasts com números exatos.
- **Ascensão Estelar** (`Animacoes/Estelar`, projeto local): spline cúbica monótona, 8 planos de câmera, 5 tremores, 4 flashes, 9 rajadas de partículas, letterbox e título — é a referência de engine completa.

## Criar
Ritmo: antecipação → ação rápida → passar do ponto (Back Out) → assentar → segurar. Impacto de 0,12–0,2 s; transições de 0,4–1 s; pausas e batidas do som mandam no tempo.

1. **Fonte única**: defina pose, câmera, eventos, shakes e emissões num só arquivo (ex.: `gerar.mjs`) e gere a prévia HTML e o Luau. Não duplique números.
2. **Poses**: curvas em spline cúbica monótona (passa por todos os pontos, sem overshoot acidental; use `estudos.md`/`engine.luau` como modelo). Poses próprias; R6 não tem joelho — trave o chão medindo o ponto mais baixo das pernas.
3. **Vida**: some camada procedural (senos com fases e períodos diferentes) modulada por um envelope `lifeAmp`; dá respiração sem marcar keyframes.
4. **Câmera**: câmera `Scriptable`; planos com alvo, distância, FOV e roll em curvas; cortes secos onde remapear os canais. Tremor por ruído em 3 eixos com decaimento quadrático; prefira 3–5 tremores curtos e um forte no impacto.
5. **Flash e fade**: clarão rápido (subida 2–4 quadros, queda 2–3× maior) e opcionalmente `reduceFlash` (corte a intensidade para ~30% ou troque por tonalização). Letterbox de 10% em ~0,5 s; título com entrada/saída deslizando 14–26 px.
6. **VFX em camadas**: chão (sigilo/anel) → ondas de choque (cilindros que crescem e somem) → pilar → aura no tronco → núcleo com luz + rastro → rajadas por evento → partículas ambiente → `Highlight` → Bloom/ColorCorrection temporários. Detalhes em `references/vfx.md`.
7. **UI e som**: letterbox, título, flash em `ScreenGui` com `IgnoreGuiInset`; sons com `pcall`, volume/pitch variados e atrasos em cascata (quarto de segundo entre moedas).
8. **Sincronia**: no engine próprio, dispare por evento de tempo (`prevT < t`); com animação publicada, use marcadores (`GetMarkerReachedSignal`).
9. **Acessibilidade e limpeza**: respeite `reduceFlash`/`reduceMotion` quando houver; `pcall` em tudo; ao final restaure câmera (tipo e FOV), Humanoid, âncoras, `Motor6D`, luzes e pós-processamento, destrua GUI/VFX e desfaça `BindToRenderStep`. Guarde `playing` contra reentrada e trate a saída do personagem no meio.

## Instalar no Studio
- `scripts/Boneco.server.lua`: Script em ServerScriptService (cria o boneco R6).
- `scripts/DancaCamera.client.lua`: LocalScript em StarterPlayerScripts (digite `test` no chat).
- Referência completa com VFX: `Animacoes/Estelar/gerar.mjs` gera `anim_data.js` + engine; `build_place.luau` monta o `.rbxl`; `index.html` é a prévia.
- Com MCP do Roblox Studio disponível, crie os scripts direto, rode o Play e confira o Output.
- Animação e câmera ficam no cliente porque o ID temporário só é confiável onde foi registrado. Para publicar, publique o `KeyframeSequence` e troque pelo ID real.

## Prévia
`assets/danca-teste.html` mostra a dança quadro a quadro no navegador (sem câmera/VFX do Roblox). Para algo novo, gere uma prévia HTML a partir da mesma fonte de dados do engine.

## Próximos jogos de VFX
Quando chegarem mais jogos: rode `node scripts/analisar.mjs jogo.rbxl --extract <pasta>`, mapeie os módulos de efeito, meça os envelopes e acrescente (a) uma ficha em `references/estudos.md` com números e (b) receitas originais em `references/vfx.md`. Nunca copie código, IDs, sons ou modelos para os scripts da skill.

## Skills irmãs (carregar antes da tarefa)
- **Cutscene, luta, animação de personagem:** `roblox-cinematic-animation` (`references/tools.md` primeiro; `recipes/fight/README.md` para luta: reação no quadro de contato + hitstop + shake; `scripts/animpro.mjs`/`cineplan.mjs`; olhar as imagens geradas).
- **VFX e debug de partículas/trails/Highlight:** `roblox-vfx-animation` (fluxo desenhar → construir → capturar 4–6 quadros congelados) e `roblox-animation-vfx` (limites: `Rate` ≤ 400/s, 100/s mobile; `Lifetime` ≤ 20 s; `Highlight` ≤ 255/cliente; 64 tracks por `Animator`; NPC toca no servidor).
- **Câmera/oclusão/recoil:** `roblox-camera`. **Humanoid/Tools/animação publicada:** `roblox-characters-animation`.
- **Som:** `roblox-audio` (Audio API `Wire`) ou `gambiarra-audio` (SFX cartoon).
- **Lugar/arena:** `building-3d-objects`, `building-maps`, `roblox-world-building`.
- **Script/validação:** `roblox-luau`, `roblox-code-review`, `roblox-testing`, `roblox-studio-mcp`.
- Índice de todas as 56 skills (o que cada uma cobre, números e armadilhas): `C:\Users\Francisco\AppData\Local\Real\workspace\skills\ESTUDO_SKILLS_ROBLOX.md`.

## Limites
- Scripts da skill não foram testados no Studio; a engine de referência (`Estelar`) foi.
- Jogos copiados por ferramentas pertencem a outra pessoa: estude a técnica, não republique scripts, sons, modelos ou IDs. Use IDs da biblioteca do Roblox ou crie seus próprios assets.
- Números de duração/curva valem para o arquivo analisado; estilos e filtros podem ter sido alterados por scripts de carregamento.
