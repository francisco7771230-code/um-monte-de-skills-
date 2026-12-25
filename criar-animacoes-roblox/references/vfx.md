# Receitas de VFX e câmera (originais)

Padrões derivados dos jogos estudados (`estudos.md`). Trechos em Luau, para colar em LocalScript. Tudo pensado para ser temporário e restaurável.

## 1. Envelopes e curvas
```lua
local function sat(x) return x < 0 and 0 or (x > 1 and 1 or x) end
local function easeOutCubic(x) x = sat(x); local u = 1 - x; return 1 - u*u*u end
local function easeOutBack(x) x = sat(x); local c = 1.70158; local u = x - 1; return 1 + (c + 1)*u*u*u + c*u*u end
-- pulso: sobe em `rise` antes de t0, decai quadratico em `fall` depois
local function pulse(t, t0, rise, fall)
	if t <= t0 - rise then return 0 end
	if t <= t0 then return rise <= 1e-6 and 1 or (t - (t0 - rise)) / rise end
	local u = (t - t0) / fall
	if u >= 1 then return 0 end
	return (1 - u) * (1 - u)
end
```
Poses: spline cúbica monótona (Hermite com tangente `m` limitada pelos vizinhos, como em `Estelar/engine.luau`). Ela passa por todos os keyframes e não cria overshoot onde não foi pedido; para "passar do ponto" ponha um keyframe além do alvo.

## 2. Flash de tela
```lua
-- clarão: subida curta, queda 2-3x maior; pico 0.3-0.9
local function flashAlpha(age, dur, peak) if age < 0 or age > dur then return 0 end return (1 - age / dur)^2 * peak end
```
- Duas opções medidas: (a) rampa 1→0→1 com pico em 2 quadros e queda em 6–8 (GRIZZLY); (b) decaimento quadrático a partir do evento (Estelar).
- Acessibilidade: se `reduceFlash`, multiplique a intensidade por 0,3 ou troque por `ColorCorrectionEffect` curto (brilho ≤ 0,1). Para cenas longas com strobo, acrescente overlay cinza 20% e saturação −0,4.
- `Fade` e `FadeOut` são rampas lineares de preto; use para trocar de plano.

## 3. Câmera
```lua
-- tremor: ruído em 3 eixos, decaimento quadratico, intensidade em studs e graus
local SHAKES = { {t=2.45, amp=0.14, dur=0.55}, {t=5.80, amp=0.60, dur=1.05} }
local function shakeAt(t)
	local amp = 0
	for _, s in ipairs(SHAKES) do
		if t >= s.t then local u = (t - s.t) / s.dur; if u < 1 then amp += s.amp * (1 - u)^2 end end
	end
	local nx = math.sin(t*97.0 + 1.3)*0.6 + math.sin(t*151.0 + 0.7)*0.4
	local ny = math.sin(t*113.0 + 2.1)*0.6 + math.sin(t*173.0 + 0.3)*0.4
	local nr = math.sin(t*127.0 + 0.5)*0.7 + math.sin(t*61.0 + 2.2)*0.3
	return amp * nx, amp * ny, amp * 1.15 * nr -- studs, studs, graus (roll)
end
```
- Estilos: senoides somadas (previsível, bom para keyframe) ou `math.noise(v, seed)` com `v = t * Speed` (mais orgânico). Em graus, use 1–2° × intensidade; em studs, 0,1–0,6.
- Envelope de tremor com entrada/segura/saída lineares (estilo `EclipseShake`): `min(clamp(t/FadeIn), clamp(1-(t-FadeIn-Sustain)/FadeOut))`; amplitude cai com o quadrado da distância (`A / max(d,1)^2`).
- Bomba de FOV na batida: `fovOffset = -((1 - (t * BPM/60 % 1))^3 * Intensity)` (126 BPM, 2–4°). Some ao FOV da curva.
- Planos: `az, el, dist, tx, ty, tz, fov, roll` em splines; aplique roll por `CFrame.Angles(0, 0, rad(roll + rollShake))`; corte seco = saltar o valor da curva para o próximo plano (fov cai antes, sobe no impacto).
- Aplique em `BindToRenderStep(nome, Enum.RenderPriority.Camera.Value + 5, ...)` e salve `CameraType`/`FieldOfView` para restaurar.

## 4. Letterbox, título e HUD
- Letterbox: duas `Frame` pretas, altura `0,1` em 0,45–0,5 s (easeOutCubic na entrada e na saída).
- Título: `TextLabel` com sombra deslocada 4 px e `UIGradient`; entra em 0,45 s subindo 26 px, sai em 0,4 s subindo 14 px; `TextTransparency = 1 - ta`.
- Toast (RoubaOBrainrot): `UIScale` 0,88→1 em 0,15 s, segura 3,6 s, fade 0,35 s. Botão: escala 0,92 no press com Back Out na volta; brilho deslizante de 0,5 s; cascata com 0,03–0,06 s entre itens.
- Texto flutuante no mundo: `BillboardGui` num `Part` invisível, sobe 3–4 studs com Quad Out em 0,55–0,9 s e some com Quad In.

## 5. Filtros e pós-processamento
```lua
-- faixa From..To em quadros, intensidade com fade simetrico; vence a mais forte
local a = intensidade * math.min(sat((f - from) / fade), sat((to - f) / fade))
cc.TintColor = Color3.new(1,1,1):Lerp(tint, a)
cc.Saturation, cc.Contrast, cc.Brightness = sat * a, con * a, bri * a
```
- Crie `ColorCorrectionEffect`, `BloomEffect` (Intensity 1,0–1,2; Size 24–26; Threshold 0,92) e `DepthOfFieldEffect` com nomes próprios e destrua no `cleanup`.
- Intensidades de partida: tint suave (232,238,255), saturação +0,15, contraste +0,05, brilho +0,02.

## 6. VFX em camadas (ordem de montagem)
1. **Chão**: círculo/sigilo com `PartType.Cylinder` deitado (`CFrame.Angles(0,0,math.pi/2)`), barras e runas `Neon` girando; raio com easeOutBack; `Transparency = 1 - alpha`.
2. **Ondas de choque**: 2 cilindros finos que crescem 8–17 studs em 0,75–0,85 s (easeOutCubic) e somem com `(1-k)^1,6`.
3. **Pilar de luz**: cilindro alto; durante a carga encolhe de diâmetro, no disparo/impacto abre em pulso (use `pulse` e pegue o máximo de vários pulsos).
4. **Aura**: disco neon no tronco, raio oscilando com seno, troca de cor na fase "herói".
5. **Núcleo**: partícula invisível que segue o tronco, com `PointLight` (brilho 0,5–4), `ParticleEmitter` de rastro (`Rate` 0 → 85/s no ar, Lifetime 0,3–0,55, Drag 1,5) e outro de explosão (`Rate 0`, `Emit(n)` por evento).
6. **Emissores no chão**: brasas ambientes (Rate 16/s, Lifetime 1,6–3,2, aceleração +2,4), fumaça (`LightEmission 0,15`, aceleração +1,4), coletores em anel que sugam para o centro (6 hosts, `CFrame.lookAt` no alvo).
7. **Realce**: `Highlight` no personagem (Fill 0–0,38, contorno 0–0,82) ou contorno neon; desligue quando o alfa < 0,02.
8. **Rajadas por evento**: guarde `{t, alvo, n}` e dispare quando `prevT < e.t and t >= e.t` (nunca por `task.wait`). Ex.: chão 72 + núcleo 40 + fumaça 16 no impacto.
- Texturas embutidas: `rbxasset://textures/particles/explosion01_implosion_main.dds` (brilho), `sparkles_main.dds` (estrela), `explosion01_shockwave_main.dds` (onda), `smoke_main.dds`, `fire_main.dds`.
- Partículas de energia: `LightEmission = 1`, `LightInfluence = 0`, `ZOffset = 1`, `ColorSequence` branco → dourado → ciano → violeta, `Size` e `Transparency` por `NumberSequence`.

## 7. Sincronia com animação publicada (marcadores)
```lua
track:GetMarkerReachedSignal("Impacto"):Connect(function() flash(0.34, 0.85); tremor(0.6, 1.05); emitir("chao", 72) end)
```
- Nomes de marcador viram a "partitura" do show (`TweenWhiteScreen`, `KorekTrue/False`, `Rock1True/False`).
- No engine próprio, a partitura é a tabela de eventos em segundos.

## 8. Som
- `pcall` sempre; crie `Sound` em `Workspace`/`SoundService`, guarde para destruir. Whoosh no impulso, pop grave no impacto, moedas/fanfarra em cascata nas vitórias (pitch subindo 1,0 → 1,19 → 1,5; atrasos 0,11–0,22 s; volumes 0,2–0,85).
- Abafe a música de fundo se houver (baixe Volume em 0,15 s e restaure no fim).

## 9. Desempenho e limpeza
- Reutilize parts/emissores (pool) e limite partículas ativas (~1000 é o teto observado no Part_Icles); pausar quando a janela perde foco em shows longos.
- `MakePart` de FX: `Anchored`, `CanCollide=false`, `CanQuery=false`, `CanTouch=false`, `CastShadow=false`.
- Checklist do `cleanup` (idempotente, chamado em `xpcall` e no fim):
  1. `UnbindFromRenderStep`; desconectar conexões.
  2. Destruir GUI, pasta de FX, sons, luzes/pós-processamento criados.
  3. Restaurar câmera (tipo e FOV), `Humanoid` (AutoRotate, WalkSpeed, JumpPower/Height, UseJumpPower, PlatformStand), âncoras, `CanCollide`, `Motor6D.Enabled`.
  4. Restaurar `Lighting` (TimeOfDay, Ambient, Bloom etc.) se alterados.
  5. Zerar flag `playing`; tolerar personagem destruído no meio.
