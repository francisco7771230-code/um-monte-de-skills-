# Convenções, curvas e armadilhas (Magia)

## 1. Easing por segmento — convenção de CHEGADA
Cada chave é `[t, valor, ease]`, onde `ease` descreve **como o valor chega nesta chave** (do key anterior até este). Default `io`.

| código | fórmula (u ∈ [0,1]) | uso típico |
|---|---|---|
| `lin` | u | voo balístico, pan linear de câmera, quedas |
| `io` | u<0,5 ? 4u³ : 1−(−2u+2)³/2 | padrão: transições, recuperação, órbitas |
| `in` | u³ | wind-up/antecipação (acelera para o golpe) |
| `out` | 1−(1−u)³ | golpe, impacto, chegada rápida |
| `outq` | 1−(1−u)⁵ | snap de impacto (explosivo e freia) |
| `out4` | 1−(1−u)⁴ | impacto forte intermediário |
| `inq` | u² | entradas suaves |
| `outb` | 1 + 2,70158(u−1)³ + 1,70158(u−1)² | pop/overshoot autoral (escudo, assentamento) |
| `sm` | u²(3−2u) | suave simétrico |
| `hold` | 0 | segura o valor anterior até ESTE key e salta nele (teleporte, `groundEnv`, trocas de base) |

Exemplo de frame:
```js
[4.30, { rootFwd: 5.4, rootUp: 4.8, torsoPitch: 4, armRSwing: 40, armLSwing: 20, groundEnv: 0 }, 'hold'],
[4.36, { torsoPitch: 0, armRSwing: 25, armLSwing: 25 }, 'out'],
```
- Para **overshoot autoral**, adicione uma chave passando do alvo e outra voltando (ex.: `112°` → `106°`) em vez de usar elástico.
- Para tirar o "manteiga": alterne `in` → `outq` → `hold` → `io`; não deixe todos os canais chegando juntos.
- SILÊNCIO de câmera e corpo depois de impacto grande = `io` lento com poucas chaves.

## 2. Estrutura de um arquivo de coreografia (`cor_*.mjs`)
```js
export const RUBRA_BASE = [-1.8, 0, 3.6];
export const RUBRA_DEF = { rootFwd: 0, rootSide: 0, rootUp: 3.1, groundEnv: 0, rootPitch: 0, rootYaw: 0, rootRoll: 0,
  torsoPitch: 0, torsoYaw: 0, torsoRoll: 0, headPitch: 0, headYaw: 0, headRoll: 0,
  armRSwing: 0, armRRaise: 0, armRYaw: 0, elbowR: 0, armLSwing: 0, armLRaise: 0, armLYaw: 0, elbowL: 0,
  legRSwing: 0, legRRaise: 0, kneeR: 0, legLSwing: 0, legLRaise: 0, kneeL: 0 };
export const RUBRA_FRAMES = [
  [0.0, { rootUp: 3.1 }, 'io'],
  // ...
];
```
- Todo canal em `DEF` precisa existir em `derivar`; canal desconhecido lança erro (bom: pega typo).
- Cada frame lista **só os canais que mudam**; os demais seguem a última chave deles.
- **Poses estáticas longas** (deitado, pose de vitória): repita os canais principais nos dois extremos do trecho para não criar rampas enormes quando outro frame mexer em um canal.
- Chaves de "respiro" (idle) podem ser geradas por senos em `m_main`? Não — aqui tudo é determinístico por chaves; a vida vem do `tReal` apenas em efeitos secundários (capa/aura).

## 3. Convenções do rig (importante!)
- Frente = −Z local na base yaw 0. Rubra yaw 0 (frente −Z, para o Colosso em z=−4.6). Colosso yaw 180 (frente +Z, para a Rubra em z=3.6).
- `rootFwd +` avança para a frente; `rootSide +` desloca para a direita local; `rootUp` é absoluto quando `groundEnv=0`.
- `torsoPitch/headPitch +` = inclinar/olhar para TRÁS/CIMA; `−` = para FRENTE/BAIXO. (No Colosso o default é `torsoPitch: -6`.)
- `armSwing +` = braço para frente; `armRaise +` = abrir para o lado; `armYaw +` = para dentro; `elbow +` dobra para frente/cima.
- `legSwing +` = perna para frente; deitado (`rootPitch ≈ +86`), `legSwing +` levanta a perna e `legSwing −` afunda no chão; `knee +` dobra o joelho para trás.
- `rootPitch +` = cair/deitar de costas para ambos os personagens; `rootPitch −` = para frente.
- `torsoYaw +` = ombro direito à frente; `torsoRoll +` = inclina o tronco para o lado esquerdo? (ver `probe.mjs` antes de usar; no Colosso deitado use `torsoRoll ±7..9` para convulsões).
- `groundEnv`: 1 = auto-chão (pés no chão; agachar dobra joelhos e abaixa o corpo sozinho), 0 = `rootUp` absoluto. Regra: em pé/andando use 1; em salto/voo/deitado use 0; no contato com o chão use rampa curta 0,02–0,04 s de 0→1.
- Salto: `groundEnv=0`, `rootUp` segue parábola (subir com `out`, cair com `in`/`lin`), `rootFwd` avança; no impacto trave `rootFwd`, zere inclinações e reative `groundEnv`.
- Deitado (Colosso): `rootPitch ≈ 86`, `rootUp ≈ −3.86` (F.y≈1,54), todos os canais laterais zerados (`torsoYaw/roll`, `armYaw`, `rootSide`...), mãos com `armRaise`/`Swing` para ficarem em y≈1,8–2,8 e não atravessarem o chão.

## 4. Âncoras FK do projeto (use como referência de escala)
- **Rubra** (S=0,95): base (−1,8,0,3,6); `rootUp 3.1` → F.y≈6,0, peito≈6,4. Orbes em 2,30: mão direita ≈ (−1,4; 6,1; 0,7). Escudo 3,58: peito ≈ (−2,8; 6,7; 2,0). Teleporte 4,30: F=(−1,9; 7,6; 9,0). Feixe 5,46–6,04: mão D ≈ (−0,4; 8,0; 6,8), mão E ≈ (−3,6; 7,9; 6,8). Nova 8,18–8,36: mãos ≈ (−0,4..−3,8; 11,8–12,3; 6,8–7,3), em 8,42 ≈ (−0,3..−3,8; 10,0; 3,7). Relâmpagos 9,34–9,78: mão D erguida ≈ (−0,8; 13,0–13,6; 6,5). Julgamento 9,965: mãos ≈ (−0,5; 13,6; 6,9)/(−3,3; 13,6; 7,4) → em 10,02 descem a y≈9,8. Vitória 11,78+: mão D ≈ (−3,0; 7,7; 4,4), F ≈ (−1,8; 5,3; 5,6).
- **Colosso** (S=1,8): base (1,4,0,−4,6); em pé F.y=5,4+autoUp(≈0,3)≈5,7. Ajoelhado 6,26: F=(1,4; 3,9; −6,9), mãos ≈ (−1,3; 1,9; −4,5)/(5,2; 3,9; −5,0). Arremesso 6,52: mão D ≈ (1,0; 5,3; −1,4). Esmagamento 4,92: mãos ≈ (−1,5; 1,1; 7,0)/(4,3; 1,1; 7,0), centro do impacto ≈ (1,4; 0; 6,6). Queda 9,06: deitado de costas F=(1,4; 1,6; −2,6), cabeça z≈−6,0, mãos ≈ (−3,9; 2,3; −3,2)/(6,7; 2,3; −3,2), pés z≈2,8. Em 10,02: F=(1,4; 1,9; −2,7).

Esses números servem para escolher **posição de câmera e VFX**; em runtime prefira `lut.maoDir/maoEsq/peitoPos` em vez de constantes.

## 5. Armadilhas de implementação (todas já aconteceram)
1. **`multi_edit` com `old_string: ""` acrescenta**, não substitui. Antes de um envio "full", zere o `Source` via `execute_luau` (o `send.mjs full` já faz). Sintoma: `ocorrencias=2` no source, script duplicado.
2. **`UI.criar()` esquecido**: `UI.barras` nil → `attempt to index nil with 'rubra'`; chame `UI.criar()` na inicialização, antes de `UI.reset`.
3. **Eventos de 3 campos**: `disparar` faz `nome, a1, a2 = ev[2], ev[3], ev[4]`. Para `{6.52,"arremesso",6.82}`, `a2` é nil → use `a1` como tempo-alvo (ou normalize os eventos na origem).
4. **`ShapeRadius`/`ShapeLength` não existem** em `ParticleEmitter` nesta versão do Roblox: atribuir gera erro em runtime (`ShapeRadius is not a valid member`). Use `Shape`/`ShapeStyle`/`ShapeInOut`/`SpreadAngle`/`Speed`/`Size`/posição. `pcall` em atribuições duvidosas ou teste com `q_props.luau`.
5. **Câmera dentro de pilar/escudo**: valide numericamente antes do playtest (ver `validacao-studio.md`). Over-the-shoulder atrás da feiticeira com câmera ~7 studs atrás dela = corpo dela ocupa o quadro; use 3/4 lateral.
6. **UIGradient em TextButton** tinge o texto; texto some no fundo. Ponha o gradiente num `Frame` de fundo e o `TextLabel` branco por cima (com UIStroke).
7. **Fontes/Enum**: `Enum.Font.Bangers` existe; envolva em `pcall` com fallback (`GothamBlack`).
8. **Atributos numéricos** em `SetAttribute` devem ser number (não string); no diagnóstico, `tostring()` antes de `string.format("%s")` para booleans.
9. **Playtest cai sozinho / "Client datamodel is not available in Edit mode"**: o Studio pode sair do Play ou reiniciar o cliente; verifique `get_studio_state`, aguarde e reconsulte. Monitore por pelo menos 2 ciclos completos para confirmar reset/loop.
10. **Scripts no cliente**: `Players.CharacterAutoLoads=false`, `workspace.StreamingEnabled=false`; a câmera só é controlável com `CameraType = Scriptable` e `BindToRenderStep` prioridade `Camera+1`.
11. **`tAnim` e `dt`**: nunca use `tReal` para poses nem `tAnim` para tweens de VFX; o hitstop deve congelar corpos e câmera, não o brilho.
12. **`task.delay` + Destroy**: sempre verifique `if s then s:Destroy() end` em sons e hosts de partículas; no reset, `FX.limpar()` destrói `MagiaVFX` inteiro.
13. **`gerar.mjs`**: não edite `dados.luau` à mão; rode `node gerar.mjs` após qualquer mudança em `cor_*.mjs`.

## 6. Ferramentas de sondagem (criar conforme a necessidade)
- `dbg.mjs`: imprime FK do Colosso em tempos dados; `dbgr.mjs`: FK da Rubra; `probe.mjs`: pose com overrides (`C`/`R`); `chk.mjs`: checagens rápidas.
- Sempre que criar uma pose nova, imprima `F`, `maoD`, `maoE`, `peito`, `cabeca`, `joelhoD/E`, `solaD/E` no tempo dela e compare com as âncoras acima.
- Para conferir onde a câmera está: rode `poseCam(t)` em Node (replique a fórmula) ou leia `cam=X,Y,Z` no `q_magia.luau` durante o playtest.
