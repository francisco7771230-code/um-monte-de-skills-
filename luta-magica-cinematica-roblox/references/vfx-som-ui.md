# VFX, som e UI — receitas da luta mágica

## 1. Paleta e contraste
| Uso | Cor (RGB) | Hex aprox. |
|---|---|---|
| Rubra carmesim | 255, 70, 96 | `#FF4660` |
| Rubra rosa claro | 255, 176, 196 | `#FFB0C4` |
| Rubra vinho escuro | 96, 12, 40 | `#600C28` |
| Carmesim escuro (sombra) | 170, 20, 56 | — |
| Branco quente (núcleos/flash) | 255, 246, 240 | `#FFF6F0` |
| Roxo (julgamento/torre/cristais) | 160, 90, 255 | `#A05AFF` |
| Verde-lima (Colosso) | 160, 255, 100 | `#A0FF64` |
| Verde-água (2º tom) | 80, 220, 190 | `#50DCBE` |
| Pedra escura / clara | 62,54,90 / 86,76,116 | — |
| Tinta (UI) | 12, 8, 22 | `#0C0816` |

Fundo escuro (eclipse + noite) faz o carmesim saltar. Magia da feiticeira = carmesim + rosa + branco quente; magia do titã = verde-lima; clímax = carmesim + branco + pitadas de roxo.

## 2. Receitas de VFX (implementadas em `s_fx.luau`)
### Orbe (`criarOrbe/moverOrbe/destruirOrbe`)
Ball neon externo (r 0,55–0,9) + esfera branca ½ + PointLight + partículas de rastro (Rate 40) + faíscas. Em `m_main`, o orbe viaja por `ini:Lerp(alvo, u)` com arco `sin(uπ)*1,15`; ao chegar, `estalo` + poeira + `magiaImpacto`.

### Feixe (`FX.feixe(a,b,cor,largura,dur,corCentro)`)
3 cilindros concêntricos (halo translúcido, corpo colorido, núcleo branco), luz no ponto médio, partículas cilíndricas, anel/estalo no bocal e no impacto. Recrie a cada 0,05 s (largura 1,65 + pulso 0,55·sen(tReal·34)); feixes extras das mãos individuais a cada 2º ciclo. Termine SEMPRE com explosão + estilhaços (nunca "some seco").

### Escudo (`FX.escudo(pos, raio, cor, dur)`)
Domo translúcido + esfera ForceField + luz; pop de escala; pulso; fade em ~0,3 s. **Raio recomendado 3,2–3,8** (raio 6,4 originalmente previsto cobria a câmera e deixava a tela rosa).

### Relâmpago (`FX.relampago(pos, cor, alt)`)
5–7 blocos em ziguezague (0,34 de espessura, cor + núcleo branco), flicker em 3 tempos (branco → cor → fade), estalo, anel de choque, luz curta.

### Explosão (`FX.explosao(pos, raio, cor, forca, opcoes)`) — ~12 camadas
1. PointLight forte (14·força) → 0 em ~0,6 s.
2. Bola de fogo branca (0,2 s) + bola colorida maior/mais lenta.
3. Duas ondas de choque no chão (anel colorido + anel branco).
4. Anel vertical expandindo.
5. Coluna de luz vertical (pilar).
6. Faíscas (50–90).
7. Pedras voando (4–16) com gravidade/quique (`adicionarCorpo`).
8. Fumaça (expande depois).
9. Poeira.
10. Rachaduras no chão (persistem até `limpar`).
11. Som em 2–3 camadas.
Opções: `{ fundo = cor, semRachadura = true, semFumaca = true, yaw = rad }`. Para raios grandes (nova/julgamento), chame 2–3 vezes com raios menores e offsets para "encher" a tela sem sobrecarregar um único efeito.

### Estilhaçar cenário
- `FX.estilhacar(centro, raio, forca)` — quebra lajotas/partes dentro do raio em corpos com velocidade radial + para cima, spin e quique (viram escombros fixos no chão).
- `FX.destruirPilares(centro, raio, forca, dirPreferida)` — desmonta os pilares dentro do raio; cada tambor vira corpo empurrado na direção preferida.
- `FX.destruirExtras(centro, raio, forca)` — cristais/braseiros/ruínas leves.
- `FX.desabarTorre(dir, forca)` — todas as peças da torre viram corpos; velocidade proporcional à altura × direção do tombo + spin em torno de `up × dir`; poeira acompanha em pontos escalonados (`poeiraTorre` 0..3) com alturas {2,6; 3,6; 2,8; 1,8}.
- `FX.restaurarCenario()` devolve CFrame/transparência originais (chamar no reset).

### Números de referência da luta
| Evento | Chamadas principais |
|---|---|
| Orbes | `criarOrbe(ini, car, 0.74+id*0.08)`, arco 0,5; hits: `estalo` 1,0–1,6, `poeira` 0,8 |
| Esmagar (4,92) | `explosao(p, 8.2, verde, 1.05, {semRachadura=true})` + ondas 24/14 + estalo 2,2 + poeira 3,4 + fumaça 24 + `estilhacar(p, 10.5, 1.15)` + popup "ESMAGOU!" |
| Feixe fim (6,04) | `explosao(peito, 7.4, car, 1.25)` + estalo 2,4 + onda 20 + `estilhacar((1.4,0,-6.4), 8.5, 0.95)` + poeira |
| Pilar (7,15) | `explosao((15,8.6,8), 7.2, car, 1.3)` + `estilhacar((14.6,0,7.6), 7.0, 1.1)` + `destruirPilares((16,0,8), 4.5, 1.15, (-0.8,0,0.5))` + poeira/fumaça + popup "PILAR!" |
| Nova (8,42) | `explosao(c, 11.5, car, 1.6, {fundo=branco})` + 2 explosões satélites (6.5 rosa, 5.5 roxo) + `pilar(c, rosa, 50, 3.0)` + `estilhacar((0.5,0,5.2), 11.5, 1.3)` + ondas 38/22 + poeira 4,8 + fumaça 32 + `brilhos` 100 + popup "NOVA!" |
| Queda (9,06) | poeira 3,8 + fumaça 26 + ondas 24/14 + estalo 1,7 + `estilhacar((1.4,0,-2.7), 9.0, 1.0)` |
| Relâmpagos | `relampago(pos, roxo, 48)` + `estilhacar(pos, 2.8, 0.65)` + trovão + estilhaçar |
| Julgamento (10,02) | 3 `pilar` (130 alto, raios 3), `explosao(ch+(0,1.2,0), 16.5, car, 2.0, {fundo=branco})` + 2 satélites (9.5 rosa, 8.5 roxo) + estalo 3,6 + `estilhacar(ch, 17, 1.7)` + `destruirPilares((-6,0,-4.5), 9.0, 1.05, (-0.9,0,-0.4))` + `destruirExtras((0,0,-3), 24, 1.15)` + poeira 6 + fumaça 38 + 3 ondas (46/30/38) + brilhos 120/60 + popup "JULGAMENTO!" |
| Torre (10,45) | `desabarTorre((-0.72,0,0.62), 0.95)` + poeira/fumaça + `estilhacar((-2,0,-14), 9.0, 0.8)` |

## 3. Partículas — armadilhas
- `ParticleEmitter` **não tem `ShapeRadius` nem `ShapeLength`** nesta versão. Use `Shape = Sphere/Cylinder`, `ShapeStyle`, `ShapeInOut`, `SpreadAngle`, `Speed`, `Size`, `Drag`, `Acceleration`, `Rotation`, `RotSpeed`.
- `Rate = 0` + `em:Emit(n)`; host pequeno, `Anchored=true`, `CanCollide=false`, `CanQuery=false`, `Transparency=1`; destruir host com `task.delay`.
- `LightEmission=1`, `LightInfluence=0` para brilho neon; `Size` e `Transparency` por `NumberSequence` com keypoints.
- Explosões grandes: prefira 2–3 explosões médias a uma gigante; mantenha pico ~170 partes em `MagiaVFX`.

## 4. Sons — tabela validada (`FX.SFX`)
Validados por `PreloadAsync` (`IsLoaded=true`) e usados no playtest; todos são IDs públicos da Creator Store (biblioteca do Roblox). Revalide antes de reutilizar em outro lugar.

| chave | ID | Som | Duração aprox. |
|---|---|---|---|
| conjurar | 93989620006639 | conjuração curta | 1,46 s |
| conjurarLongo | 74295042381271 | conjuração longa/carga | 5,02 s |
| magiaImpacto | 118074575456339 | impacto mágico | 3,19 s |
| impacto | 107001835875685 | impacto seco | 1,44 s |
| explosao | 138533090376585 | explosão | 3,06 s |
| explosaoGrande | 122258480286280 | explosão mágica grande | 2,14 s |
| explosaoEnorme | 139810215781954 | explosão enorme | 2,78 s |
| feixe | 92324035688974 | raio de energia | 5,09 s |
| feixeCurto | 113363294416214 | disparo de energia | 3,02 s |
| rugido | 133651202885353 | rugido de monstro | 4,27 s |
| rugidoLonge | 110716346002611 | rugido distante | 3,32 s |
| tremor | 9112775181 | tremor longo | 48,9 s |
| desabamento | 102757491685632 | desabamento/entulho | 2,82 s |
| creak | 9120823488 | rangido de estrutura | 25,98 s |
| pedra | 8275560362 | pedra quebrando | 1,03 s |
| pedras | 9125869797 | pedras | 1,08 s |
| whooshMagia | 126941244422484 | varredura mágica | 4,54 s |
| trovao | 108914009221156 | trovão | 5,57 s |
| estilhacar | 80067573243829 | estilhaçar | 2,31 s |
| sinoMagia | 9116395089 | sino cintilante | 2,46 s |
| clique | 6042053626 | clique | — |
| hover | 6895079853 | hover | — |

### Mixagem usada
- **Conjuração**: `conjurar` (0,45–0,55, vel 1,1–1,5) ou `conjurarLongo` para cargas; `whooshMagia` no teleporte/arremesso (0,5–0,55, vel 1,7–2,0).
- **Impacto**: transiente (`explosaoGrande`/`impacto`/`magiaImpacto`) + corpo (`rugido`, `feixe`) + cauda (`pedras`/`estilhacar`/`desabamento` com atraso 0,04–0,3 s).
- **Variação**: pitch ±6% (ex.: `1.0 + RND()*0.12`), atrasos de 0–0,3 s em camadas.
- **Vitória**: `sinoMagia` (0,9–1,25, vel crescente) + `conjurar`.
- `FX.som(id, volume, vel, atraso)` cria `Sound` em `SoundService`, toca e destrói após 7 s. Para músicas longas, cuidado com o corte de 7 s (este projeto só usa efeitos).

## 5. UI — especificação (`MagiaUI`)
- `ScreenGui` `MagiaUI`: `IgnoreGuiInset=true`, `ResetOnSpawn=false`, `DisplayOrder=30`, `ZIndexBehavior=Sibling`.
- **Letterbox**: `BarraTopo` e `BarraBaixo` pretas (`tinta`), 7,5% da altura quando visível (tween 0,35 s); escondidas no estado `parado`, visíveis na luta e no fim.
- **Barras de vida**: `BarraRubra` (topo esquerdo) e `BarraColosso` (topo direito), 33% de largura, 6% de altura, y=10%; nome em fonte de título (Bangers, fallback GothamBlack), preenchimento com UIGradient (Rubra: carmesim→rosa; Colosso: verde→verde-água), atributo `Valor` no contêiner, flash do fundo ao levar dano. `UI.vida` anima 0,28 s. Roteiro: Colosso 100 → 93/86/78 (orbes) → 78 (esmagar) → 70/62/53/46 (feixe) → 30 (nova) → 24 (queda) → 21/16/12 (relâmpagos) → 0 (julgamento). Rubra permanece 100 (o escudo segura tudo).
- **Card inicial** (`CardInicial`): faixa escura translúcida no centro (40% altura), subtítulo "UMA LUTA MÁGICA" (ouro), "RUBRA" (gradiente rosa→carmesim, Bangers), "VERSUS" (roxo), "COLOSSO" (gradiente verde→verde-água), dica: `Diga "magia" no chat ou toque em MAGIA!`. Visível no estado `parado`.
- **Card final** (`CardFinal`): faixa escura, título "RUBRA VENCEU!" (gradiente, entrada com Back), subtítulo "O Colosso de pedra virou pó sob o eclipse" (rosa). Aparece no evento `card` (11,45 s).
- **Botão** `MAGIA!`: pílula central inferior (17% × 7% da tela, y=93,5%), fundo com gradiente carmesim→roxo num **Frame interno** (não no TextButton!), texto branco com UIStroke vinho, hover aumenta 10%, `Activated` → `UI.aoClicar()`. **Não** aplique UIGradient direto no TextButton (tinge o texto).
- **API**: `UI.criar()`, `UI.vida(lado, pct)`, `UI.letterbox(vis)`, `UI.cardInicialVis(vis)`, `UI.cardFinalVis(vis)`, `UI.reset(mostrarInicial)`, `UI.aoClicar`.

## 6. Popups de texto (BillboardGui)
`FX.popup(pos, texto, cor, tamanho)` para "ESMAGOU!", "REBATEU!", "PILAR!", "NOVA!", "JULGAMENTO!" — tamanho 200–360, contorno escuro, duração ~0,9 s. Servem de "impact frame" legível e ajudam a contar a história à câmera lenta.
