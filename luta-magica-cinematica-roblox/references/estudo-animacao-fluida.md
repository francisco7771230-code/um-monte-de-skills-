# ESTUDO — Como fazer uma luta mágica fluida e impactante
### Rubra (feiticeira) vs Colosso (titã) — Roblox / Luau
> "Treinamento": vídeos e artigos assistidos/lidos, o que cada um ensinou e como isso será aplicado na prática.

---

## 1. Fontes estudadas (vídeos, falas e artigos)

| # | Fonte | Tipo | O que ensinou (resumo) |
|---|-------|------|--------------------------|
| 1 | **WIRED — How Animators Created the Spider-Verse** (YouTube `l-wUKu_V2Lk`) | vídeo (cap. 7:09 "On Twos", 11:26 "The final battle") | Animar personagens "on twos" (12 desenhos/s) com câmera "on ones" dá nitidez e "pop"; sem motion blur; alternar 1s/2s/3s; quebrar a física em favor da clareza. |
| 2 | **No The Robot — How Spider-Verse Broke The Rules of 3D Animation** (`9jH0wDp5GnQ`) | vídeo (cap. 1:17 inbetweens, 1:50 smear frames) | Smear frames vendem velocidade; inbetweens existem para servir às poses-chave, não o contrário. |
| 3 | **Every Frame a Painting — Jackie Chan: How to Do Action Comedy** (`Z1PCtIaM_GQ`) | vídeo-ensaio | 9 princípios: desvantagem, usar o cenário, clareza, **ação e reação no mesmo quadro**, ritmo com pausas, "duas boas batidas = uma ótima", dor humaniza. Câmera parada e wide; coreografia usa o ambiente. |
| 4 | **Skullgirls — Making Fluid and Powerful Animations** (GDC 2016, `Mw0h9WmBlsw`) + GDC 2014 (Cartwright) | palestra | Com poucos quadros: priorizar poses-chave, silhueta, smears, follow-through; **hit stop**; ataque em 4 partes (antecipação → smear → ataque → volta). |
| 5 | **Sakurai on Creating Games** — ep. 036, 047, 077, 142, 150, 251 | vídeos + notas | 4 partes do ataque; **8 técnicas de hit stop**; follow-through grande e segurado; pose de dano extrema e assimétrica; chegada rápida às poses-chave; rotação em 2 eixos. |
| 6 | **Diamond Animator — How to Animate a Stick Figure Fight** | artigo com exemplos animados | Tabela de quadros por golpe (24 fps); contraste de timing; reação no quadro seguinte; queda em partes; plantar o pé antes de bater; regra dos 180°; corte no meio da ação; shake curto só nos maiores. |
| 7 | **Art of the VFX — Doctor Strange in the Multiverse of Madness (ILM)** e **VFX Wire** | entrevista | Magia do caos: a cor muda ao longo do embate (começa quente, termina vermelho saturado); energia é concentrada numa **singularidade** e explode; "squint test" para ver o fluxo. |
| 8 | **Digital Domain — WandaVision** / **Sydney Marie Smith** (recriação do VFX da Feiticeira) / **ActionVFX** | artigos/tutoriais | Magia da Wanda = emaranhado vermelho que gira (tendrils), orbe com núcleo energizado + fumaça + luz que ilumina o corpo; orbes com raios, glow e rastro. |
| 9 | **Looper / Trixter** (GI de VFX) | artigo | Emissão de luz "radiante" e não "esfumaçada"; fundo escuro para o vermelho saltar. |
| 10 | **RoClicks / The Endos Vault / Excor** (VFX de jogos) | artigos técnicos | Anatomia de projétil (cabeça + rastro + partículas + luz), de feixe (corpo + preenchimento + bocal + anel), de impacto (flash → estrelas → faíscas → anel → fumaça → brasas → luz) e de explosão em 8–12 camadas. "Intensidade só cai; massa continua crescendo." |
| 11 | **Sakuga Blog / Demon Slayer breakdown (jb siraudin)** | artigo | **Impact frames** (1–2 quadros de alto contraste); camera shake na direção do golpe funciona como motion blur artificial; "Hisashi punch" (soco em slow motion com quadros segurados). |
| 12 | **Source Gaming (Sakurai, Famitsu)** / **Capcom (SFV)** / **Shane Sicienski** | artigos | Hit stop: 8F/12F/16F para leve/médio/pesado (60 fps); vítima treme mais que atacante; atacante "rasteja" devagar durante o congelamento; no chão o tremor é horizontal. |
| 13 | **LihFolk Vault — Keyframes, Easing and Interpolation** + **jcgt "Kinematic Timing Curves"** + **Mercemay (Hermite)** | texto técnico | Antecipação = ease-in; golpe = ease-out denso; recuperação = ease-in-out; overshoot autoral em vez de elastic; Hermite/Catmull-Rom para continuidade de velocidade. |
| 14 | **David Bordwell — Bond vs. Chan** | artigo | Ritmo = pulsação com **pequenas pausas**; não cortar antes de o golpe completar o arco; planos distantes segurados mais tempo. |
| 15 | **gamedeveloper.com — The 12 principles of animation in video games** | artigo | Aplicação dos 12 princípios no jogo (antecipação maior para inimigos, etc.). |

---

## 2. Os 12 princípios aplicados a uma luta de magia

| Princípio | Tradução prática na nossa luta |
|-----------|-------------------------------|
| **1. Antecipação** | Todo feitiço tem wind-up: Rubra puxa o braço e o tronco para trás (ease `in`, 0,2–0,4 s) antes de lançar; Colosso agacha e puxa os braços para trás antes do salto. Golpe mais forte = wind-up mais longo. |
| **2. Staging (enquadramento)** | Cada feitiço é lido à primeira vista: Rubra em silhueta contra o eclipse, Colosso em contraluz baixa; câmera muda para o lado certo da linha dos 180°. |
| **3. Timing** | Contraste duro: pausa longa (standoff de ~1,9 s) → rajada de golpes rápidos (1–3 chaves por golpe, 0,05–0,1 s) → pausa de novo. Nada dura o mesmo tempo. |
| **4. Follow-through** | Depois de cada gesto o corpo continua o movimento (braço passa do alvo, tronco gira além, cabelo/capa/saia chegam depois) e a recuperação é longa e em **outro caminho**, nunca um replay reverso. |
| **5. Overlapping action** | Cabeça → tronco → braços → pernas reagem em tempos ligeiramente diferentes (0,02–0,05 s de defasagem). Capa, cabelo, saia, aura e faíscas continuam se movendo depois do corpo parar. |
| **6. Slow in & slow out** | Curvas de easing por segmento: `in` (acelera) no wind-up, `out`/`outQuint` (explosivo e freia) no golpe, `io` (suave) nas transições e recuperação; `hold` para segurar pose. |
| **7. Arcs** | Movimentos de braço/braço levantando, Colosso saltando em parábola (rootUp com aceleração), boulder em arco, quedas em curva — nada de linha reta. |
| **8. Secondary action** | Aura da Rubra pulsa com `magia`; orbes deixam rastro; cabelo/capa respondem à velocidade do corpo; sujeira e poeira sobem depois do impacto. |
| **9. Appeal** | Silhuetas distintas: Rubra flutua, pernas dobradas, mãos brilhando; Colosso é massa, ombros enormes, chifres e espinhos ósseos. Paletas complementares (carmesim × verde-lima). |
| **10. Exaggeration** | "Too much is just right": poses de dano e ataque exageradas, braço esticando até o limite, Colosso se curvando 60° para o soco, Rubra girando o tronco 30–40° para o feixe. |
| **11. Squash & stretch** | Colosso agacha "esmagando" (rootUp baixo + joelhos 90°+) e estica no salto (pernas estendidas, corpo alongado); Rubra comprime antes de teleportar e "estica" ao disparar. |
| **12. Solid drawing (volume/3D)** | Toda pose tem torção de tronco + inclinação de cabeça + quadril deslocado; nunca pose de frente simétrica e "de pé reto". |

---

## 3. Anatomia de um golpe — as 4 partes

```
ANTECIPAÇÃO  →  GOLPE (smear/impact frame)  →  HOLD DO IMPACTO  →  RECUPERAÇÃO / FOLLOW-THROUGH
(lento,      (1–3 quadros, muito rápido,      (congela 3–4 quadros,  (6–12 quadros, pose diferente
 ease-in)      fácil de ler a trajetória)       flash + shake)          do idle, em outro caminho)
```

### Tabela de quadros (24 fps) → segundos (Diamond Animator adaptado)

| Golpe | Wind-up | Golpe | Hold | Recuperação | Total |
|---|---|---|---|---|---|
| Jab / magia rápida | 2–3 q (0,08–0,12 s) | 1 q (0,04 s) | 2–3 q (0,08–0,12 s) | 4 q (0,17 s) | 9–10 q (~0,40 s) |
| Golpe pesado (Colosso) | 6–8 q (0,25–0,33 s) | 2 q (0,08 s) | 4 q (0,17 s) | 8 q (0,33 s) | 20–22 q (~0,90 s) |
| Chute / investida | 4–6 q | 2 q | 3 q | 8 q | 17–19 q |
| Bloqueio / escudo | 1–2 q | 1 q | 3 q | 4 q | 9–10 q |
| Queda | — | 4 q (queda) | 6 q (no chão) | 12 q (levantar) | ~22 q (~0,95 s) |
| Feitiço grande (feixe, nova) | 0,4–0,8 s | 0,10–0,25 s | 0,2–0,6 s | 0,5–1,0 s | ~2–3 s |

### Regras de ouro do golpe
1. **Pose de contato é a mais forte e mais clara** — se o jogo congelar ali (hit stop), ela tem que ser "a foto".
2. **Chegar rápido à pose-chave**; o tempo gasto está na antecipação e no follow-through, não no meio.
3. **Overshoot**: 1 chave passando do alvo e voltando (ex.: braço vai a 118° e assenta em 105°) dá "chicote".
4. **Smear**: em movimento muito rápido, um rastro/alongamento (partículas, trail, brilho) no lugar de um "salto" seco.
5. **Recuperação em outro caminho**: depois do feixe, Rubra não "desfaz" o gesto — ela abaixa os braços, olha para o Colosso e paira.

---

## 4. Reação, dano e queda (a metade que quase todo mundo esquece)

- **A reação começa no quadro seguinte ao contato.** Se a vítima demora, o golpe parece não ter conectado.
- **Ordem: cabeça → tronco → membros → pés.** Na prática, chaves de `headPitch/headYaw` 0,02–0,04 s antes de `torso*`, e braços/pernas 0,03–0,05 s depois do tronco.
- **Pose de dano extrema e assimétrica**: nada de "voltar para o idle". Ex.: Colosso atingido pela nova fica com tronco torcido 26°, cabeça jogada 24°, um braço em 84° de abertura e o outro dobrado.
- **Escala da reação** = escala do golpe: orbe pequeno (um tremor de 0,06 s), feixe (desliza para trás 8–10 studs), nova/julgamento (voa, gira e cai de costas).
- **Queda em partes**: joelhos cedem → quadril → costas → cabeça (com um "quique" pequeno: rootUp sobe 0,2–0,3 studs e volta).
- **Sair do chão**: no impacto da queda, abaixar a root 1 frame antes, "enterrar" a pose no chão (agachamento profundo), levantar poeira e só depois subir (follow-through do peso).

---

## 5. Hit stop, slow motion e impact frames

### Hit stop (congelar a animação por alguns frames)
- Usar em **todos** os contatos reais, com duração proporcional à força:

| Evento | Duração do congelamento | Extra |
|---|---|---|
| Orbe pequeno acerta | 2–3 q (0,035–0,05 s) | tremor leve na vítima |
| Impacto médio (rebater boulder, queda de pilar) | 4–5 q (0,07–0,08 s) | shake de câmera curto |
| Golpe pesado (esmagamento no chão) | 6–8 q (0,10–0,13 s) | shake forte + faíscas |
| Clímax (nova, julgamento, torre) | 9–12 q (0,15–0,2 s) + slow-mo 0,3× por 0,4–0,5 s | flash, FOV punch, silêncio antes |

### Técnicas de hit stop que vamos usar (das 8 do Sakurai)
1. **Congelar os dois personagens** (pose de contato da Rubra + pose de dano do Colosso) enquanto o VFX continua (flash/partículas crescem).
2. **Tremor no corpo**, não no "hitbox": vítima treme mais (2–3×), atacante quase nada; só horizontal.
3. **Amplitude decai** até zero ao longo do congelamento.
4. **Multiplicador por golpe**: os três orbes têm congelamentos crescentes (0,035 → 0,035 → 0,09 s).
5. **Atacante "rasteja"**: após o impacto, a pose do atacante continua avançando ~5–10% da velocidade (sensação de corte/empurrão).
6. **Leve atraso na reação** da vítima? Não — reação imediata, mas com blend curto (≈4 quadros) para a pose de dano extrema.
7. **Slow motion** só nos clímaxes (nova / julgamento): `tAnim` anda a 0,28–0,30× do tempo real; ótimos para "ler" a explosão e o voo do Colosso.
8. **Impact frame**: 1 quadro de flash branco/estourado no contato (nossa "bola de luz" do FX) — alto contraste, curto.

### Shake de câmera
- Só nos maiores impactos; **2–4 quadros** (0,1–0,2 s), direção do golpe (empurrão no eixo do ataque) + roll pequeno; amplitude cai exponencialmente.
- A cada impacto: 1 impulso de shake + 1 "punch-in" de FOV (ex.: −4° por 0,1 s e volta).

---

## 6. Câmera, edição e ritmo

- **Regra dos 180°**: os dois lutadores ficam sempre do mesmo lado da linha imaginária (Rubra à esquerda, Colosso à direita). O espectador nunca se perde.
- **Corte no meio da ação**: cortar no disparo/impacto, não antes ("cut on action"). Nossos cortes acontecem exatamente no início de um feitiço ou no impacto.
- **Escala de plano = função do momento**:
  - **Wide** para deslocamento, salto, feixe e explosões (o espectador vê o corpo inteiro e o cenário destruindo).
  - **Over-the-shoulder / médio** para conjuração e leitura de intenção.
  - **Low angle** para impor o Colosso (rugido) e para engrandecer a Rubra contra o eclipse.
  - **Close/teleobjetiva** só para o clímax.
- **Planos mais distantes ficam mais tempo na tela; close pode ser mais curto.**
- **Pausas**: o ritmo precisa de silêncio — depois de uma explosão grande, 0,5–0,8 s só de poeira baixando e câmera orbitando devagar.
- **Ação e reação no mesmo quadro**: o esmagamento e a fuga da Rubra aparecem juntos; o arremesso e o rebote aparecem juntos no mesmo plano.
- **Câmera "orbital"**: interpolar alvo/distância/azimute/elevação/FOV com easing; a câmera nunca fica parada mais de ~1,5 s (respiração lenta) e nunca "pula" sem corte declarado.
- **Movimento de câmera acompanha o movimento do corpo**: no soco/esmagamento ela "mergulha" junto (target desce junto com o Colosso).

---

## 7. Curvas de animação (como deixar "fluido" de verdade)

| Curva | Fórmula (u = 0..1) | Onde usar |
|---|---|---|
| `lin` | u | quedas longas, voo balístico, pouca coisa |
| `io` (in-out cúbico) | u<0,5 ? 4u³ : 1−(−2u+2)³/2 | padrão: transições, respiração, órbitas, poses paradas |
| `in` (cúbico) | u³ | wind-up / antecipação (acelera para o golpe) |
| `out` (cúbico) | 1−(1−u)³ | golpe, impacto, chegada rápida a uma pose |
| `outq` (quintic out) | 1−(1−u)⁵ | explosões, snap de impacto (começa violentíssimo e para) |
| `inq` | u² | entrada suave (fade de câmera) |
| `outb` (out-back) | 1 + 2,70158·(u−1)³ + 1,70158·(u−1)² | "pop" de escudo, overshoot de assentamento |
| `hold` | 0 | segurar pose (impact hold) |

- **Padrão do gerador**: cada chave carrega o easing do segmento que ela inicia (`[t, valor, código]`), interpolado por partes — nada de interpolação linear global.
- Herói age com **mais facilidade** (snap, `out`); o titã é pesado (wind-ups longos, `in`, holds mais longos).
- **Overshoot autoral** em vez de `Elastic`/`Bounce`: chaves explícitas passando do alvo e voltando.
- **Evitar** "manteiga": todos os canais chegando juntos e suavizados demais mata o impacto. Ritmo = contraste entre curvas.
- Em 3D de verdade, o ideal é Hermite/Catmull-Rom (tangentes contínuas); como controlamos poses artesanais, o easing por segmento já elimina os "cantos" de velocidade.

---

## 8. VFX de magia (receitas)

### 8.1 A magia da feiticeira (referência: Wanda / ILM / Digital Domain)
- **Linguagem visual**: vermelho carmesim saturado + tendrils/redemoinhos girando + orbe com núcleo branco-quente + fumaça densa + luz que ilumina o corpo e o cenário.
- **Evolução de cor como narrativa**: começa em rosa-avermelhado pequeno e evolui para carmesim quase branco no centro no clímax.
- **Contraste**: fundo escuro (nossa arena é noite + eclipse) faz o vermelho saltar.
- **Nada de "esfumaçado demais"**: a emissão é radiante; a fumaça entra como camada de volume, não como textura principal.

### 8.2 Projétil (orbe)
| Camada | Como |
|---|---|
| Cabeça | Part neon `Ball` (0,8–1 stud de raio) + núcleo branco ½ + PointLight |
| Rastro | Partículas contínuas (Rate ~40) e/ou Trail com Lifetime 0,2–0,35 s |
| Faíscas largadas | emissor de baixa taxa com Drag e Gravity |
| Impacto | ver 8.4 |

### 8.3 Feixe
- 3 blocos concêntricos (halo translúcido, corpo colorido, núcleo branco) entre mão e alvo, regenerados a cada ~0,05 s (ou um feixe contínuo com tremor).
- Luz no ponto médio; faíscas ao longo do cilindro; **anel de choque no bocal** e no ponto de impacto.
- **Término**: colapsar a largura para 0 em vez de só sumir (aqui: estouro final + explosão).
- Duração típica 0,5–0,7 s (curto o bastante para ser lido; longo o bastante para empurrar).

### 8.4 Impacto (timeline em relação ao contato)
| Tempo | Camada |
|---|---|
| −0,15 s | brilho de carga que encolhe (antecipação) |
| 0 | flash (esfera 1 quadro, luz 7–16 de brilho, 0,5 s de fade) |
| +0,03 s | estrelas/faíscas rápidas, "black backing" (fumaça escura atrás) |
| +0,05 s | streaks (faíscas com Squash), **anel** no chão (0,2–0,5 s), anel vertical |
| +0,05–0,3 s | fumaça e poeira (crescem), brasas |
| ≥ 0,3 s | **massa continua crescendo**: fumaça/fogo expandem mesmo com o brilho já caindo |
| resíduo | rachaduras no chão, escombros, poeira baixando |

### 8.5 Explosão (8–12 camadas — adaptado para nosso orçamento de Parts)
1. Luz pontual forte (14×força) → 0 em 0,6 s.
2. Bola de fogo: esfera branca (0,2 s) + esfera colorida maior e mais lenta.
3. Duas ondas de choque no chão (anel colorido + anel branco).
4. Anel vertical expandindo.
5. Coluna de luz vertical.
6. Faíscas (50–90 partículas).
7. Pedras voando (4–16 pedaços com gravidade e quique).
8. Fumaça (expande depois).
9. Poeira.
10. Rachaduras (7+).
11. Som em 2–3 camadas (estouro + sub + escombros).

### 8.6 Escudo
Domo neon translúcido + esfera ForceField + luz; "pop" de escala com `outBack`; pulso ao segurar; fade em 0,3 s.

### 8.7 Relâmpago
5–7 blocos em ziguezague (0,34 de espessura, cor + núcleo branco), com **flicker em 3 tempos** (0,1 s branco / 0,2 s cor / fade), estalo e anel de choque.

### 8.8 Destruição do cenário
- Lajotas, pilares, torre e cristais são **corpos** com gravidade, spin, quique e atrito; viram escombros fixos no chão até o reset.
- Torre desaba inteira: cada peça recebe velocidade proporcional à altura × direção do tombo + spin em torno do eixo (up × dir).
- Poeira e fumaça em pontos de queda escalonados (a poeira "persegue" o desabamento).
- **Regra do ambiente como parceiro (Jackie Chan)**: o cenário participa da coreografia — o Colosso arranca uma pedra do chão, a Rubra rebate no pilar, o julgamento derruba a torre.

### 8.9 Som (3 camadas por evento)
- **Conjuração**: som de carga subindo (pitch/volume) + silêncio antes do disparo.
- **Impacto**: transiente (estouro) + corpo (whoosh/impacto) + cauda (escombros/eco).
- **Variação**: pitch aleatório ±6% para não repetir igual; atraso de 0–30 ms.
- Sons validados por `PreloadAsync` (Creator Store) antes de tocar.

### 8.10 Performance
- Orçamento: ~10–20 Parts por explosão; limpar tudo em < 2 s; partículas via `:Emit()` (não loops longos); PointLights com Range controlado; FX.tick O(n) numa única passada; 1 RenderStep para animação + câmera.

---

## 9. Aplicação no projeto: Rubra vs Colosso

### 9.1 Elenco e paleta
| | Rubra (feiticeira do caos) | Colosso (titã de pedra) |
|---|---|---|
| Escala | S = 0,95 — flutua (~3 studs do chão) | S = 1,8 — ~11 studs de altura |
| Cor | carmesim `#FF4660`, vinho, rosa, branco quente | pedra cinza-arroxeada, osso, runa verde-lima `#96FF60` |
| Silhueta | capa, saia em 4 partes, cabelo longo + mechas, tiara/chifres | ombros gigantes, placas ósseas, chifres, crista, punhos enormes |
| Ritmo | leve, rápido, gestos precisos | pesado: wind-ups longos, holds, impacto no chão |
| Magia | orbes, feixe, escudo, teleporte, nova, relâmpagos, julgamento | rugido/aura verde, força bruta, arremesso de pedra |

### 9.2 Beat sheet (14,8 s)

| t (s) | Beat | Quem age / reage | Câmera | VFX / Destruição | Hitstop / slow |
|---|---|---|---|---|---|
| 0,0–1,9 | **Standoff**: Rubra paira, Colosso respira; eclipse ao fundo | ambos (idle) | wide push-in lento | aura leve | — |
| 1,9–2,6 | **Rajada de 3 orbes**: wind-up do braço direito (puxa tronco −22°, cotovelo 104°) → 3 disparos (2,30 / 2,45 / 2,60) | Rubra | over-shoulder atrás da Rubra → Colosso ao fundo | orbe = bola neon + núcleo + luz + faíscas; faísca no bocal | 0,035 / 0,035 / 0,09 s nos 3 acertos |
| 2,6–3,0 | **Colosso reage**: 3 flinches crescentes (torso −2° → −12° → −22°, root para trás) | Colosso | idem (câmera no mesmo eixo) | estalos vermelhos no peito/cabeça | idem |
| 3,1–3,7 | **Rugido**: Colosso abre os braços, arqueia (torso +14°), aura verde; Rubra conjura **escudo** | ambos | corte: low angle no Colosso | escudo domo carmesim na Rubra; onda de choque verde; poeira | — |
| 3,8–4,5 | **Salto e esmagamento**: Colosso agacha (joelhos 76–78°), salta (rootFwd 0→9,1; rootUp até +4,6) com os dois punhos acima; Rubra **teleporta** (4,32) 5,4 studs para trás e 4,6 para cima | Colosso ataca / Rubra foge | corte: wide lateral esquerdo; push-in no impacto | fumaça do teleporte (explosão pequena sem rachadura); **esmagamento 4,58**: explosão 9 studs, 15+ lajotas estilhaçadas, rachaduras, poeira, fumaça | **0,10 s** + shake forte |
| 4,7–5,4 | **Carga do feixe**: Rubra puxa os dois braços atrás (torsoYaw +34°, cotovelos 116°) → 5,44 empurra as duas palmas | Rubra | corte: 3/4 frontal da Rubra (contra-luz) | orbe crescendo entre as mãos; faíscas sugadas | — |
| 5,44–6,0 | **Feixe escarlate**: Colosso cruza os braços e desliza 11 studs para trás (rootFwd 9,1→−2,0) | Rubra ataca / Colosso resiste | corte: wide lateral oposto, pan seguindo o Colosso | feixe contínuo (3 camadas) + bocal + faíscas no impacto + rastros no chão | — |
| 6,0–6,3 | **Fim do feixe**: explosão no Colosso; ele cai de um joelho, cabeça baixa | Colosso | corte: médio do Colosso ajoelhado (foreground) com Rubra ao fundo | explosão 8 studs, fumaça | **0,06 s** |
| 6,4–7,0 | **Arremesso**: Colosso arranca uma pedra (6,40), levanta e arremessa (6,68); Rubra percebe e rebate com um golpe de braço (6,98) | ambos | corte: câmera segue a pedra do Colosso até a Rubra | pedra gigante com veios verdes; estalo vermelho no rebote | **0,04 s** |
| 7,0–7,6 | **Pilar destruído**: pedra rebatida acerta o pilar direito (16, 0, 8) em 7,30 | ambiente | pan para o pilar, FOV mais aberto | explosão 9 studs + pilar inteiro desmontado em escombros + poeira/fumaça | **0,08 s** |
| 7,6–8,56 | **Fúria e salto 2**: Colosso ruge (7,70), agacha (7,84) e pula com os punhos para cima (7,96 → 8,56); Rubra sobe (rootUp 3,1→7,0), junta os braços e dispara a **nova** | ambos | corte: wide baixo frontal-esquerdo, câmera sobe com eles | rastro/poeira no salto; flash de carga da Rubra | — |
| 8,56 | **NOVA**: explosão carmesim de 12 studs entre os dois | Rubra vence o embate | shot contínuo, FOV punch | flash + bola dupla + 2 anéis + pilar de luz + pedras + **lajotas raio 12** | **0,16 s** + slow-mo 0,40 s @ 0,30× |
| 8,6–9,2 | **Colosso voa e cai de costas** (9,22) a 11 studs; quica e fica | Colosso | idem (pan seguindo o corpo) | poeira do voo; **queda 9,22**: explosão de poeira, lajotas raio 8, rachaduras | **0,10 s** |
| 9,3–9,9 | **Rubra sobe e carrega o julgamento**: braço direito para cima, esquerdo apontando; 3 relâmpagos caem ao redor do Colosso (9,50 / 9,68 / 9,86) | Rubra / Colosso treme a cada raio | corte: low angle na Rubra contra o eclipse; pan desce para o Colosso | relâmpagos em ziguezague + estalos + ondas; aura da Rubra no máximo | — |
| 10,1 | **JULGAMENTO**: feixe vertical do céu + explosão colossal (15 studs) no Colosso; destrói o pilar esquerdo e lajotas raio 14 | Rubra | corte: wide frontal | flash total, 2 bolas, 2 anéis, pilar de luz gigante, pedras, fumaça, rachaduras | **0,18 s** + slow-mo 0,55 s @ 0,28× |
| 10,52–11,4 | **Torre desaba** para a frente-esquerda; atinge o pilar esquerdo (11,15) | ambiente | corte: wide da torre caindo; pan para os escombros | 100% das peças da torre viram corpos; nuvens de poeira em 3 pontos; pilar 2 desmontado | **0,05 s** |
| 11,4–14,8 | **Outro**: poeira baixa; Rubra desce (rootUp 7,9→2,4) girando para a câmera e faz pose de vitória com um orbe na mão; card "RUBRA VENCEU!" | Rubra | órbita wide → push-in para a Rubra | brilhos carmesim 11,75 / 12,25 / 12,85; orbe pequeno na mão | — |

### 9.3 Eventos (disparados pelo relógio da animação)
`orbe×3`, `rugido`, `escudo`, `salto1`, `fuga`, `esmagar`, `feixeIni`, `feixeFim`, `pedra`, `arremesso`, `rebater`, `pilar`, `rugido2`, `salto2`, `nova`, `queda`, `relampago×3`, `julgamento`, `torre`, `desabamento2`, `card`, `brilhos×3`, `fim`.

Cada evento pode carregar: **hitstop** (`wReal`, `wVel=0`) e **slow-mo** (`sReal`, `sVel=0,28–0,30`). O relógio da animação (`tAnim`) avança `dt × vel`; poses, câmera e eventos usam `tAnim`; os tweens de VFX seguem o tempo real — então o flash continua crescendo enquanto os corpos estão congelados.

### 9.4 Câmera — 14 planos
| Plano | t (s) | Enquadramento | Movimento |
|---|---|---|---|
| 1 | 0,00–2,10 | Wide frontal establishing (os dois + eclipse) | push-in lento |
| 2 | 2,10–3,06 | Over-shoulder atrás da Rubra olhando o Colosso | push-in suave |
| 3 | 3,06–4,04 | Low angle no Colosso rugindo | leve orbit + zoom |
| 4 | 4,04–4,74 | Wide lateral (salto + esmagamento) | pan seguindo o Colosso, mergulho no impacto |
| 5 | 4,74–5,46 | 3/4 frontal da Rubra carregando | orbit + push-in |
| 6 | 5,46–6,06 | Wide lateral oposto (feixe) | pan seguindo o Colosso empurrado |
| 7 | 6,06–6,62 | Médio do Colosso ajoelhado, Rubra ao fundo | push-in lento |
| 8 | 6,62–7,40 | Segue a pedra do arremesso até o pilar | pan rápido + FOV abre |
| 9 | 7,40–7,76 | Médio low angle no Colosso | push-in |
| 10 | 7,76–9,26 | Wide baixo do salto 2, nova e queda | câmera sobe e acompanha o corpo |
| 11 | 9,26–10,14 | Low angle na Rubra contra o eclipse | pan desce para o Colosso |
| 12 | 10,14–10,66 | Wide do julgamento | shake forte, leve pull-back |
| 13 | 10,66–11,50 | Wide da torre desabando | pan para os escombros |
| 14 | 11,50–14,80 | Wide → push-in orbital na pose de vitória | órbita lenta |

Regras: corte no primeiro quadro de cada plano (`corte=1`), FOV base 52–66°, roll só no shake, shake e FOV punch aplicados por cima (procedurais, decaindo).

### 9.5 Checklist de qualidade (para revisar o resultado)
- [ ] Todo golpe tem wind-up visível, contato rápido e hold?
- [ ] A vítima reage no quadro seguinte, cabeça primeiro?
- [ ] Nenhuma transição é "replay reverso" do golpe?
- [ ] Capa/cabelo/saia/aura continuam se mexendo depois do corpo parar?
- [ ] Os 3 orbes têm impactos com tamanhos crescentes (leve → médio → maior)?
- [ ] O feixe tem bocal, corpo, impacto e término (não some seco)?
- [ ] Cada explosão tem flash + bola + anel + faíscas + fumaça + destroços + luz?
- [ ] A fumaça/poeira continua crescendo depois que o flash apaga?
- [ ] Câmera: cortes só no início da ação, sem pulos sem `corte`; shake só nos grandes?
- [ ] Slow-mo/hitstop: 0,035 s (orbes) → 0,10 s (esmagamento) → 0,16–0,18 s (nova/julgamento)?
- [ ] O cenário participa: lajotas, pilar, torre, pedra arremessada?
- [ ] Silhuetas legíveis em cada pose-chave (dá para "tintar de preto" e entender a pose)?
- [ ] Ritmo: pausa antes do clímax, rajada rápida, pausa depois?
- [ ] Sons em camadas e sem repetição robótica?
- [ ] Termina limpo: escombros param, card aparece, loop/reset restaura a arena?

---

## 10. Links das fontes

- WIRED — How Animators Created the Spider-Verse: https://www.youtube.com/watch?v=l-wUKu_V2Lk
- No The Robot — How Spider-Verse Broke The Rules of 3D Animation: https://www.youtube.com/watch?v=9jH0wDp5GnQ
- Every Frame a Painting — Jackie Chan: How to Do Action Comedy: https://www.youtube.com/watch?v=Z1PCtIaM_GQ
- Skullgirls — Making Fluid and Powerful Animations (GDC 2016): https://www.youtube.com/watch?v=Mw0h9WmBlsw
- GDC 2014 — Fluid and Powerful Animation within Frame Restrictions (PDF): https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf
- Sakurai — Breaking Down Attack Animations: https://www.youtube.com/watch?v=LewXWM7HDd8 (notas: https://github.com/flossbud/sakurai-game-design)
- Sakurai — Eight Hit Stop Techniques: https://www.youtube.com/watch?v=tycbMSjDDLg
- Sakurai — Follow-Throughs Make the Impact: https://www.youtube.com/watch?v=cIB0BUe6Ihk
- Sakurai — Damage Animations: https://www.youtube.com/watch?v=0xHE3ypX96U
- Sakurai — The Perils of Interpolation: https://www.youtube.com/watch?v=oFwamE6Hy04
- Diamond Animator — How to Animate a Stick Figure Fight: https://diamondanimator.com/blog/how-to-animate-a-stick-figure-fight
- Art of the VFX — Doctor Strange in the Multiverse of Madness (ILM): https://www.artofvfx.com/doctor-strange-in-the-multiverse-of-madness-julian-foddy-vfx-supervisor-florian-witzel-associate-vfx-supervisor-ilm
- Digital Domain — WandaVision: https://digitaldomain.com/news/vfx-digital-domains-wandavision-work
- Sydney Marie Smith — Scarlet Witch VFX Recreation: https://www.sydneymariesmith.com/blog/scarlet-witch-vfx-recreation-final-wrap-up
- ActionVFX — Scarlet Witch's Magic Energy Effects: https://www.actionvfx.com/blog/after-effects-tutorial-how-to-create-scarlet-witch-s-magic-energy-effects
- RoClicks — Projectiles, beams, trails and sustained effects: http://roclicks.gg/resources/vfx/beams-trails-projectiles
- RoClicks — Particles, layering and colour: http://roclicks.gg/resources/vfx/vfx-particles
- The Endos Vault — Projectile VFX: Muzzle, Travel and Impact: https://www.excor.is/library/projectile-vfx-muzzle-travel-and-impact
- Sakuga Blog — Impact Frames: https://blog.sakugabooru.com/glossary/impact-frames
- jb siraudin — The visual design of Demon Slayer's combats: https://jbsiraudin.github.io/blog/demon-slayer-visual-grammar
- Source Gaming — Sakurai's Famitsu column on hitstop: https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1
- Capcom — The Basics of Attacking: Damage Part II: https://game.capcom.com/cfn/sfv/column/131545
- LihFolk Vault — Keyframes, Easing and Interpolation: https://github.com/lihfolk-cy/v2-vault/blob/main/LihFolk%20Vault%20V2/08%20Animation/01%20Fundamentals/Keyframes%2C%20Easing%20and%20Interpolation.md
- jcgt — Kinematic Timing Curves: Cartoon Physics with Ease: http://jcgt.org/published/0011/03/02/paper.pdf
- David Bordwell — Bond vs. Chan: http://www.davidbordwell.net/blog/2010/09/15/bond-vs-chan-jackie-shows-how-its-done
- gamedeveloper.com — The 12 principles of animation in video games: https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games
- Diamond Animator — 12 principles cheat sheet: https://diamondanimator.com/blog/12-principles-of-animation/
