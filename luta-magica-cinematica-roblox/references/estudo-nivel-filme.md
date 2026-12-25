# ESTUDO NÍVEL FILME — Rubra vs Colosso (Roblox 2026)
### Iluminação, céu, pós-processamento, modelagem sem Blender, assets grátis, UI e performance
> Segunda etapa do treinamento. A primeira (`ESTUDO_ANIMACAO_FLUIDA.md`) ensinou **movimento**; esta ensina **imagem, luz, arte, conteúdo grátis e desempenho**. Nada aqui depende de Blender.

---

## 0. O que separa "cara de Roblox" de "pique filme"
1. **Luz motivada**: cada foco de luz tem uma fonte visível no cenário (eclipse, braseiros, runas, cristais, magia dos personagens). Nada de "clarear tudo" com `Ambient` alto.
2. **Contraste controlado**: sombras profundas + altas luzes contidas. O preto não é cinza; o branco não estoura. `ExposureCompensation` e `ColorCorrection.Contrast` fazem o trabalho, não `Brightness` no máximo.
3. **Atmosfera = profundidade**: `Atmosphere` (haze/glare/decay) separa planos (frente nítida, fundo lavado), dá escala e esconde a borda do mapa. Sem atmosfera, tudo parece de brinquedo.
4. **Paleta com roteiro de cor**: cada ato tem uma temperatura dominante e uma cor de acento (ver §5). O espectador "sente" a virada antes de entender.
5. **Materiais coerentes**: pedra = Slate/Basalt com relevo; metal = Metal/CorrodedMetal com reflexo de ambiente; magia = Neon + luz + partículas; nunca tudo `SmoothPlastic` no mesmo brilho.
6. **Lente e composição**: FOV 35–55 para "lente de cinema" (não 70–90 de celular); regra dos terços; silhuetas legíveis; câmera baixa para impor, alta para oprimir; corte no movimento; pausas.
7. **Pós-processamento discreto**: Bloom com threshold alto (só o que é realmente brilhante floresce), ColorCorrection com contraste +0,10–0,18, Saturação +0,05–0,15, DOF só em cutscene/close, SunRays quase invisível.
8. **Grão de realidade**: micro-detalhes (parallax dust, faíscas ambientes, nuvens dinâmicas, nuvens de poeira que ficam depois do flash, runas piscando levemente), mas **orçados** (§9).
9. **UI de cinema**: HUD mínima, tipografia com hierarquia, letterbox, cards com entrada/saída, números que "respiram"; nunca texto com gradiente que o fundo come.
10. **Som e silêncio**: impacto forte = 0,3 s de quase silêncio antes; camadas (transiente + corpo + cauda); pitch variado.

**Regra do "não parece IA"**: nada de excesso simétrico, neon em tudo, bloom lavando a tela, partículas em excesso e UI colorida demais. O visual "amador/IA" vem de: saturação alta + bloom baixo + tudo neon + câmera tremendo o tempo todo + HUD poluída + movimento uniforme. O visual "estúdio" vem de: contraste, contenção de cor, profundidade, luz motivada e ritmo.

---

## 1. Stack de iluminação Roblox 2026 (Unified Lighting)
Desde jul/2025 o antigo `Lighting.Technology` foi substituído por **dois** propriedades **não scriptáveis** (definir no painel Properties, no Edit):
- `LightingStyle = Realistic` → iluminação/sombras de alta fidelidade (antigo Future). `Soft` = visual retrô.
- `PrioritizeLightingQuality = Enabled` → mantém qualidade de luz/sombra; reduz primeiro distância de visão. Se o jogo for grande e luz não for o foco, `Disabled`.
- Mapeamento automático: Future → Realistic+Enabled; ShadowMap → Soft+Enabled; Voxel → Soft+Disabled.

### Propriedades globais (scriptáveis) e preset "Eclipse Carmesim" (noite + lua/eclipse)
| Propriedade | Valor | Por quê |
|---|---|---|
| `ClockTime` | 0.15–0.6 | noite alta; lua/eclipse como fonte principal |
| `GeographicLatitude` | 10–20 | inclina a trajetória lunar |
| `Brightness` | 1.6–2.0 | luar suficiente para ler pedra e silhuetas; não estoura neon |
| `Ambient` | (22,18,38) | sombra nunca é preto puro; puxa para violeta frio |
| `OutdoorAmbient` | (58,52,92) | luz de céu noturno frio nas áreas abertas |
| `ExposureCompensation` | +0.2 a +0.35 | compensa a noite sem subir Brightness |
| `EnvironmentDiffuseScale` | 0.55 | difusa do céu controlada |
| `EnvironmentSpecularScale` | 0.85 | reflexos especulares (pedra polida, metal, ForceField) |
| `GlobalShadows` | true | sombras globais do luar/eclipse; desligadas em qualidade < 4 pelo engine |
| `ShadowSoftness` | 0.35 | sombra um pouco suave (noite) |
| `FogEnd`/`FogStart`/`FogColor` | ignorados quando há `Atmosphere` | use `Atmosphere` |

> Alternativa "dia nublado realista": ClockTime 15–16.5, Brightness 2.2–3, OutdoorAmbient (110,115,130), Ambient (60,60,70), Exposure 0. Atmosfera azul-clara. Para **esta** luta, noite+eclipse é o look.

### Fontes de luz locais (PointLight/SpotLight/SurfaceLight)
- Range agora vai até **120** (set/2025); custo cresce exponencialmente com o range → **uma luz de range grande é melhor que 4 pequenas**.
- `Shadows = true` só em 2–4 luzes-herói (ex.: eclipse, tocha principal). Todas as decorativas com `Shadows = false`.
- `CastShadow = false` em partes pequenas, distantes, transparentes e em **todo VFX/partícula** (já fazemos em `FX.peca`).
- Luz de magia: prefira `PointLight` curto (range 10–20) acompanhando orbe/feixe por ~0,1–0,3 s; nunca deixe 30 PointLights acesas ao mesmo tempo.
- Noite pede luz local: braseiros (laranja 255,120,50), cristais (rosa/roxo), runas dos pilares (carmesim/roxo), olhos do Colosso (lima). Mantenha ~12–20 luzes visíveis, ranges 14–26, sem sombra.

---

## 2. Céu e atmosfera
### Atmosphere (filho de Lighting)
| Propriedade | Faixa útil | Eclipse Carmesim | Efeito |
|---|---|---|---|
| `Density` | 0–0.45 | 0.28 | partículas no ar; >0.4 esconde tudo |
| `Offset` | −0.5–1 | 0.15 | >0 cria silhueta no horizonte; <0 funde o longe no céu |
| `Glare` | 0–1 | 0.25 | brilho ao redor do sol/lua |
| `Haze` | 0–4 | 1.5 | névoa visível acima do horizonte e ao longe |
| `Color` | RGB | (120, 130, 205) | cor da atmosfera longe do sol |
| `Decay` | RGB | (96, 36, 72) | cor no horizonte oposto (puxa para vinho/carmesim) |

### Sky (filho de Lighting)
- Texturas padrão embutidas (sem upload): `rbxasset://textures/sky/sky512_bk.tex` (e `_dn`, `_ft`, `_lf`, `_rt`, `_up`), `sun.png`, `moon.png`.
- `StarCount` 3000–6000 (só aparece à noite), `MoonAngularSize` 8–12 (se usar a lua do céu), `SunAngularSize` 0–4, `CelestialBodiesShown` true/false.
- O eclipse do projeto é uma **Part esférica gigante** (`ArenaMagia.Ceu.Lua`) — mantenha; o Sky só dá estrelas e gradiente de fundo. Para um "eclipse cinematográfico": Lua vermelha (Neon, ~Color3 255,60,90), coroa = anel/Churchill fino mais claro, halo externo translúcido, `PointLight`/`SurfaceLight` suave; raios de luz (`SunRaysEffect`) apontando na direção da câmera.
- Céu noturno com Atmosphere: a atmosfera tinge o skybox; ajuste `Density`/`Color` junto com o Sky, não isolado.

### Clouds (filho de `Workspace.Terrain`, não de Lighting!)
- `Clouds.Enabled = true`, `Cover` 0.4–0.7 (0 = limpo, 1 = fechado), `Density` 0.3–0.6 (mais alto = mais escuro/definido), `Color` (118,104,168) para nuvens violeta noturnas.
- Animar devagar com `math.noise` em `Cover`/`Density` (ex.: `et += dt*0.025`, mudança ±0.05) — barato e dá vida ao céu. Evite mudar a cada quadro com valores grandes.
- Nuvens + Atmosphere = profundidade de filme; sem nuvens o céu noturno fica "liso".

### Lua de sangue procedural (upgrade)
- `Lua` (Ball r≈30–45) em (0,165,−265), Neon carmesim com UIGradient? Não — em 3D use esfera + anel (Torus? não existe primitivo; use cilindro fino achatado ou vários blocos em círculo) + 2 esferas translúcidas concêntricas (coroa) + PointLight distante sem sombra.
- Poeira estelar: `ParticleEmitter` preso a uma parte no céu, `Rate` baixo (~2/s), `Lifetime` 8–12 s, `Size` < 0.15, `LightInfluence = 0` — parallax de estrelas cadentes ocasional (`Emit(1)` a cada 4–9 s).

---

## 3. Pós-processamento (filhos de Lighting)
Ordem de ajuste: **base (Lighting+Atmosphere+Sky) → ColorCorrection → Bloom → SunRays → DOF/Blur (só cutscene)**. Nunca use pós para "consertar" luz base errada.

| Efeito | Propriedades | Preset Eclipse | Observações |
|---|---|---|---|
| `ColorGradingEffect` | `TonemapperPreset` | `Default` | Default = vívido/alto contraste (pós-2019); Retro = pré-2019 sem saturação. Só um por vez; o último parenteado vale. |
| `ColorCorrectionEffect` | `Brightness`, `Contrast`, `Saturation`, `TintColor` | 0.02 / 0.14 / 0.08 / (255,240,236) | Tint é multiplicativo; mantenha perto do branco puro. Saturação > 0.4 fica "cheap". |
| `BloomEffect` | `Intensity`, `Size`, `Threshold` | 0.5–0.65 / 24–28 / 1.0–1.15 | Threshold baixo (<0.8) faz tudo brilhar. Neon já é >1; o resto não deve florescer. |
| `SunRaysEffect` | `Intensity`, `Spread` | 0.03–0.06 / 0.35–0.5 | Só aparece com sol/lua na tela; spread 0–1. |
| `DepthOfFieldEffect` | `FarIntensity`, `FocusDistance`, `InFocusRadius`, `NearIntensity` | 0.25–0.4 / 40–60 / 70–100 / 0 | **Nunca** deixe os defaults (0.75/0.05/10/0.75) — borram tudo. Em gameplay, modere; em close de vitória, aproxime o foco. |
| `BlurEffect` | `Size` | desligado (0) | Só em menu/pausa/troca de capítulo; caro. |

**Dicas de "cinema":**
- Impacto grande: além do flash do VFX, dê um pulso **temporário** de pós: `Bloom.Intensity` +0.25, `ExposureCompensation` +0.15–0.3, `Contrast` +0.04, `Saturation` +0.05, decaindo em 0,4–1,2 s. É o "grade punch" que faz o olho sentir o golpe.
- Slow-mo (nova/julgamento): aumente levemente `DepthOfField.FarIntensity` e `Bloom.Intensity` durante o warp, volte ao normal em 0,6 s.
- Card final: `ColorCorrection.Saturation` +0.1, `TintColor` quente (255,235,225), `Bloom` 0.7 — sensação de "amanhecer depois da tempestade".
- Evite mais de um Bloom/ColorCorrection ativo: desative duplicados antigos.

---

## 4. Céu/iluminação do projeto: o que aplicar (Fase 1)
1. No Edit: `LightingStyle = Realistic`, `PrioritizeLightingQuality = Enabled` (painel Properties; não scriptável).
2. Rodar `visual_filme.luau` (idempotente): ajusta Lighting, cria/atualiza Atmosphere, Sky, Clouds, ColorGrading, Bloom, ColorCorrection, SunRays, DOF, e otimiza luzes da arena (Shadows=false, ranges).
3. Playtest e comparar screenshots (antes/depois): card inicial, standoff, orbe, escondido/rugido, feixe, nova, julgamento, vitória.
4. Ajuste fino **um parâmetro por vez**: primeiro exposição/contraste, depois haze, depois bloom. Anote valores no doc.
5. Fase 2: grade dinâmico por ato no `m_main` (pulsos nos eventos) — usar `ColorCorrectionEffect`/`BloomEffect` referenciados por nome.

---

## 5. Color script da luta (grade por ato)
| Ato | t (s) | Clima | Acento | Pós (alvo) |
|---|---|---|---|---|
| I — Standoff | 0–2.1 | luar frio azul-violeta | eclipse carmesim distante | Bloom 0.55 / CC sat 0.06 / Tint (246,242,255) / Exp +0.25 |
| II — Rajada de orbes | 2.1–3.1 | frio + flash rosa a cada acerto | rosa/carmesim | micro-pulso Bloom +0.12, Exp +0.05 (0,15 s) |
| III — Rugido & escudo | 3.1–4.1 | verde-lima invadindo a cena | verde ↔ carmesim | pulso verde: CC Tint (235,255,235), Sat +0.04; escudo puxa para quente |
| IV — Salto & esmagamento | 4.1–4.95 | poeira quente | verde-lima + laranja | impacto: Exp +0.25, Bloom +0.25, Sat +0.05, decai 0.6 s |
| V — Feixe | 4.95–6.1 | carmesim dominante, branco quente no núcleo | carmesim | Exp +0.15, Bloom +0.15 durante o feixe; estouro no fim (+0.3) |
| VI — Pedra & pilar | 6.1–7.6 | neutro frio com flash | verde + rosa | pulso no pilar (+0.25 Exp, +0.2 Bloom) |
| VII — Nova | 7.6–9.1 | clímax carmesim | carmesim + roxo | antes: leve escurecida (-0.05 Exp, "respira"); impacto: Exp +0.35, Bloom +0.4, Sat +0.12, Contra +0.05, 1.2 s de volta |
| VIII — Queda & relâmpagos | 9.1–10.0 | azul-elétrico | roxo/branco | trovões: pulso rápido +0.1 Exp; DOF sutil |
| IX — Julgamento | 10.0–10.5 | branco total → carmesim | branco/carmesim/roxo | Exp +0.4, Bloom +0.45, Sat +0.1; volta em 1.5 s |
| X — Torre & vitória | 10.5–14.6 | poeira baixando, amanhecer rosado | rosa/ouro | Sat +0.1, Tint (255,236,228), Bloom 0.65; card final |

Implementação: tabela `CLIMA = { {t, {exp=..., bloom=..., sat=..., contra=..., tint={r,g,b}}}, ... }` interpolada em `m_main` por `tAnim` (easing `io`), somada aos pulsos dos eventos (decay exponencial em `tReal`). Sons e VFX seguem em tempo real.

---

## 6. Modelagem SEM Blender (tudo dentro do Roblox Studio)
### 6.1 Comparativo das rotas
| Rota | O que é | Melhor para | Onde |
|---|---|---|---|
| **Parts + CSG** | Union/Intersect/Negate (Shift+Ctrl+G/I/N) ou `BasePart:UnionAsync/SubtractAsync/IntersectAsync` / `GeometryService` (API nova, nov/2025, também in-game) | blocos, ruínas, arcos, colunas, esculturas angulosas, furos e encaixes | Studio (Model tab) e scripts |
| **EditableMesh** | malha programável: `AssetService:CreateEditableMesh()`, `AddVertex`, `AddTriangle`, `SetPosition`, `CreateMeshPartAsync(Content.fromObject(mesh))`; também edita MeshPart existente com `CreateEditableMeshAsync` | terreno, formas orgânicas paramétricas, cristais, estátuas estilizadas, variações por ruído | Luau (Edit/Client/Server) |
| **`generate_mesh`** (MCP/Assistant) | gera MeshPart texturizado a partir de texto/imagem (até ~10k tris padrão, segmentação até 8 partes) | props orgânicos/detalhados: estátua quebrada, fonte, baú, criatura décor | MCP `generate_mesh` ou `/generate_mesh` no Assistant |
| **`generate_procedural_model`** | ProceduralModel: container com atributos + generator Luau; regenera ao mudar atributos; limite ~50/24 h | estruturas/elementos repetíveis e ajustáveis (arcos, tochas, pilares, bancos, ruínas) | MCP `generate_procedural_model` |
| **`generate_texture`** | retexturiza MeshPart/Model com PBR 4K (modo Quality) ou cor (Fast) | envelhecer/dar estilo a um modelo gerado; unificar paleta | MCP `generate_texture` |
| **`generate_scene`** | gera cena/layout por prompt/imagem numa bounding box | preencher cenário de fundo rapidamente | MCP `generate_scene` |
| **`generate_avatar`** | avatar R15 rigado e animável (pipeline npc/platform/modesty); gera e insere no Workspace | NPCs/vestidos completos; **demora minutos** | MCP `generate_avatar` (async) |
| **Avatar Auto-Setup + Accessory Fitting** | riga/segmenta um modelo existente em avatar R15; acessórios com Edit Tools | adaptar um modelo gerado/importado para R15 | Assistant / Avatar tab |
| **`generate_material`** | gera MaterialVariant (texturas PBR) para Parts/Terrain | pedra, metal, terra, madeira com variação sem upload manual | MCP `generate_material` |

**Escolha prática:** arquitetura e cenário = CSG/parts (rápido, colisão simples, casas de 100–600 partes) → props orgânicos = `generate_mesh` → conjuntos repetitivos = ProceduralModel → acabamento = `generate_texture`/`generate_material` → personagens = nossos rigs R6 estilizados (mantêm controle total de FK/poses) ou `generate_avatar` para NPCs extras.

### 6.2 Receitas de modelagem por código (sem upload)
- **Pilar/capitel** (já usado): cilindros empilhados + base + capitel + runa neon; variações por escala/rotação.
- **Arco de ruína**: 2 colunas + viga + cunha (parts giradas) ou CSG: `bloco:SubtractAsync(cilindro)` para abrir o vão.
- **Estátua quebrada / gárgula**: `generate_mesh` ("weathered stone statue of a horned guardian, cracked, stylized") → posicionar com `PivotTo`, aplicar `generate_texture` ("dark purple slate with moss and crimson runes") → `CastShadow=false` nas partes pequenas.
- **Terreno de arena**: `EditableMesh` em grade (ex.: 40×40) com `math.noise` para elevar bordas; `CreateMeshPartAsync` + `Anchored=true`; use só nas bordas (custo de triângulos).
- **Cristais**: prismas = Part com `SpecialMesh`? Prefira blocos girados e afinados (ou EditableMesh de bipirâmide) + Neon + PointLight.
- **MaterialVariant**: `MaterialService` + `MaterialVariant` (BaseMaterial Slate/Basalt/Granite + texturas geradas por `generate_material`); aplicar via `part.Material = Enum.Material.Slate`? Para MaterialVariant use `part.MaterialVariant = "Nome"`.
- **Organização**: sempre em `Model`/`Folder` nomeados, `Anchored=true`, `CanCollide=false` para decoração, `CanTouch/CanQuery=false`; anote coordenadas e raios (câmera).

### 6.3 Limites e cuidados dos geradores
- `generate_mesh`: até ~8 partes segmentadas; ~10k triângulos por padrão (pode pedir `maxTriangles` até 20k). Coisas grandes e detalhadas = várias chamadas ou peças separadas.
- `generate_procedural_model`: ~50 por 24 h; peça atributos úteis (altura, largura, rachaduras, cor, número de blocos). É um Model com generator Luau — não edite à mão; mude atributos.
- `generate_avatar`: demora minutos; use `async: true` e `wait_job_finished`; escolha `pipelineName: "npc"` para personagem fechado, "platform" para roupas separadas.
- Modelos gerados são assets novos da sua conta/place — **revise** escala, orientação (frente −Z), pivô e custo de triângulos antes de usar em cena; `CastShadow=false` em detalhes.

---

## 7. Coisas grátis / "skins" com segurança (o que pode e o que não pode)
### 7.1 Grátis de verdade
- **Marketplace (Avatar Shop)** → filtros → **Preço: 0 / Grátis**; itens de 0 Robux de criadores verificados/Roblox; categorias: Acessórios, Roupas, Cabeças, Pacotes, Animações/Emotes. Itens "Free Limited UGC" têm estoque — pegue cedo; botão precisa dizer **Get** e confirmar **0 Robux**. Nunca pague para "desbloquear item grátis".
- **Creator Store (Toolbox)** → filtro **Free** em Models, Meshes, Images, Audio, Plugins; para usar no place, prefira modelos com licença livre para uso em experiências; evite reupload de conteúdo de terceiros.
- **Roblox oficiais**: pacotes/avatares básicos, roupas clássicas, emotes e acessórios gratuitos da Roblox são seguros e permanentes.
- **MCP `search_asset`**: `scope: "creator_store"`, `maxPriceCents: 0` (grátis) e `assetType` (Model/Mesh/Image/Audio/Package); `insert_asset` insere pelo ID no lugar com `parentPath`.
- **Seu próprio acervo**: itens que você já reivindicou (Get) ficam na sua conta → `Players:GetHumanoidDescriptionFromUserId(userId)` ou `GetHumanoidDescriptionFromOutfitId(outfitId)` para ver/equipar em NPCs e no seu avatar (via Avatar Editor).
- **Outfits (conjuntos)**: crie um look grátis no Avatar Editor, salve como Outfit; jogos podem ler o Outfit ID via `GetHumanoidDescriptionFromOutfitId`.

### 7.2 Usar acessórios/skins em NPCs ou no Rig
- Com Humanoid: `Humanoid:ApplyDescription(desc)` com `HumanoidDescription` (campos `HatAccessory`, `HairAccessory`, `FaceAccessory`, `NeckAccessory`, `ShouldersAccessory`, `FrontAccessory`, `BackAccessory`, `WaistAccessory` = asset IDs separados por vírgula) ou `desc:SetAccessories({ {Order=1, AssetId=ID, AccessoryType=Enum.AccessoryType.Hat} }, true)`.
- `AccessoryDescription` com `Instance` permite usar um acessório que só existe no place (sem asset ID público) — novidade da API atualizada, ótimo para acessórios próprios.
- Sem Humanoid (nosso caso, Rig R6 por CFrame): **não dá** para usar `ApplyDescription`; mas dá para clonar um `Accessory`/`Model` de acessório e soldar (`WeldConstraint`) na cabeça/torso seguindo o CFrame do rig — funciona para chapéus, ombreiras, capas. Para maior controle, modele o adereço em Parts/EditableMesh e prenda no CFrame do osso (como capa/cabelo/chifres da Rubra e placas do Colosso).
- `InsertService:LoadAsset(id)` só carrega asset acessível ao criador do lugar (próprio/inventário/grupo); em geral **não** serve para carregar UGC de terceiros em runtime — use IDs via HumanoidDescription ou clones postos no place pelo Studio.
- `search_asset` escopo `user/group/universe` acha o que já é seu/grupo; inserir item de outro dono (`creatorId` diferente) exige consciência/consentimento — evite.

### 7.3 Segurança e ética (não negociável)
- **Nunca** use geradores de "Robux grátis", scripts de "free skins", sites pedindo login, cookies ou downloads — são golpes/phishing.
- Não copie modelos, scripts, sons ou IDs de animação de jogos de terceiros. Estudar técnica ≠ republicar asset.
- "Free" no Creator Store/Marketplace não significa domínio público: respeite os termos; não faça reupload de asset alheio.
- IDs de áudio só funcionam se públicos/autorizados; valide com `SoundService:PreloadAsync` e `IsLoaded`.
- Menores de idade: cuidado com dados pessoais e compras; nada de pedir senha.

### 7.4 "Skins" para a luta (recomendação)
- Manter Rubra/Colosso **100% próprios** (rigs já ricos) e usar itens grátis como **detalhes**: p.ex. um acessório de coroa/auréola grátis na vitória, ou props de cenário free do Creator Store (estátuas, tochas) como complemento — sempre checando encaixe, escala e custo.
- Se quiser um NPC extra (ex.: "espectro da plateia"), `generate_avatar` (pipeline npc) ou rig R6 próprio com peças; melhor que caçar skin alheia.

---

## 8. UI/UX de cinema (Roblox 2026)
### 8.1 Base técnica
- `ScreenGui.ScreenInsets`: `CoreUISafeInsets` (padrão; HUD interativa longe da top bar/notch), `DeviceSafeInsets` (só notch; ocupa mais a tela), `None` (tela toda; overlays, letterbox, vinheta, flash). `IgnoreGuiInset` é legado — prefira `ScreenInsets=None` para overlays e `CoreUISafeInsets` para HUD/botão.
- Escala: desenhe em `Scale` para containers e `UIScale` (calculado pelo viewport: `min(w/1920, h/1080)` limitado) para tipografia/ strokes; `UIAspectRatioConstraint` para cards; nunca posicione por offset puro em telas diferentes.
- `CanvasGroup` agrupa transparência/roupa de um card inteiro sem tocar filho por filho (custo de memória; use em cards, não em cada label).
- `UIStroke` (2025): `StrokeSizingMode = ScaledSize` (espessura proporcional), `BorderStrokePosition` (Inner/Center/Outer), `BorderOffset`, múltiplos strokes; **~300 strokes no total** como teto de segurança; não tweene `Thickness` de stroke de texto (recria glifos).
- `UIGradient`: use em fundos e títulos (texto com fundo transparente); **nunca no próprio TextButton** (tinge o texto). Em texto, deixe uma cópia de sombra/`UIStroke` para contraste.
- `UIShadow` (novo, 2026): sombra suave em painéis/textos; cheque disponibilidade e caia para UIStroke/Frame se faltar.
- Fontes: `Bangers` (títulos de impacto), `GothamBlack`/`Montserrat` (HUD), `Garamond`/`Georgia` (citações). Use `Font.new("rbxasset://fonts/families/...json", Enum.FontWeight.Bold)` ou `Enum.Font` + fallback via `pcall`.
- Animações de UI: 0,12–0,35 s, `Quint/Quart Out` para entradas, `Back Out` para pop, `Sine InOut` para respiração. Nunca animar layout todo quadro; tween em propriedades e `UIScale`.

### 8.2 HUD cinematográfica (proposta Rubra vs Colosso v2)
- **Letterbox**: 7–9% pretos em cima/baixo (2.39:1), tween 0,4 s; barras de vida **dentro** da faixa superior, discretas, 28% de largura, altura 0,022, sem fundo chamativo: nome pequeno em caixa alta (letter spacing via espaços finos), barra fina com gradiente e **"ghost bar"**: uma barra branca/rosada que segura o dano por 0,25 s e depois desce devagar até o valor real (dá sensação de impacto).
- **Micro-feedback**: quando a vida cai, a barra inimiga pisca e uma linha fina vertical brilha junto ao nome; a barra da Rubra nunca cai (escudo), mas pulsa quando o escudo absorve.
- **Cards**:
  - Inicial: fundo escuro com gradiente vertical (transparente → tinta 92% → transparente) em vez de faixa sólida; kicker "UMA LUTA MÁGICA" com linhas finas dos lados; "RUBRA" / "VERSUS" / "COLOSSO" com entrada escalonada (0,15 s entre linhas, começa de baixo, `Quint Out`); subtítulo inferior com dica de chat; botão MAGIA! com brilho deslizante.
  - Capítulos (opcional, curto, 1,2 s no canto inferior esquerdo): "I — O DESPERTAR", "II — FÚRIA DE PEDRA", "III — JULGAMENTO" (t entre 0,6 / 4,2 / 9,2) reforçam o "pique filme".
  - Final: card "RUBRA VENCEU!" com linha fina acima/abaixo, subtítulo, e um pequeno "clique em MAGIA! para rever" (loop).
- **Overlays de câmera** (`ScreenInsets=None`, `ZIndex` baixo, não bloqueiam clique): vinheta = 4 gradientes nas bordas (ou 1 ImageLabel pública 512×512 com gradiente radial se houver asset livre), grão de filme = imagem tile 128–256 px pública com transparência 0,06–0,1 (opcional; buscar asset gratuito no Creator Store), flash branco em impactos (`Frame` branco com transparência animada 0,6→1 em 0,25 s; cuidado com fotossensibilidade: máx. 2–3 flashes grandes e respeite configurações de acessibilidade).
- **Botão MAGIA!**: pílula pequena (13–16% largura), fundo em Frame interno com gradiente carmesim→roxo e brilho interno, texto branco com stroke tinta, `UIScale` 1→1,05 no hover e 0,96 no press; `Activated` dispara.
- **Responsividade**: em telas < 900 px, `UIScale` 0,8; dica de chat acima do botão; nunca sobrepor botão a card final.
- **Custo**: HUD com < 80 objetos e < 25 strokes; overlays decorativos sem `UIGradient` animado por quadro; `CanvasGroup` só em cards.

### 8.3 Anti-padrões
Gradiente em TextButton; texto neon sobre fundo claro; 5 fontes diferentes; sombras pesadas; botões gigantes; HUD com 20 números; cards que ficam na frente da luta; piscar em excesso; qualquer UI com `Active=true` invisível bloqueando toque.

---

## 9. Performance "sem lag" (orçamento e checklist)
### 9.1 Metas
| Métrica | Alvo confortável | Limite de alerta |
|---|---|---|
| Draw calls (Draw scene) | < 600 | 1.000 (baixo custo mobile) |
| Triângulos visíveis | < 500k | 1M |
| Luzes locais visíveis | ≤ 12–16 (poucas com sombra) | 24+ |
| Partes em MagiaVFX (pico) | ≤ 180 | 300 |
| Emissores de partículas ativos | ≤ 24 | 48 |
| Objetos totais na UI | ≤ 90 | 150 |
| Tempo de script/frame | ≤ 2 ms | 4 ms |
| Memória (cliente) | < 1,5 GB | 2 GB |

### 9.2 Regras
1. **Iluminação**: Realistic/Future é caro em mobile; `Shadows=false` em luzes decorativas; `CastShadow=false` em partes pequenas/distantes/transparentes/VFX; reduza ranges; nunca mais de 2–4 luzes com sombra. Use `PrioritizeLightingQuality` com critério.
2. **Transparência**: o pior custo de fill-rate. Evite empilhar camadas translúcidas (halo+corpo+núcleo+ondas+dobradiças); neon opaco é barato, translúcido grande é caro. Escudo: raio 3,4 e 1–2 camadas.
3. **Partículas**: `Rate=0` + `Emit(n)`; `Lifetime` curto; nunca mude propriedades de ParticleEmitter a cada quadro; cuidado com emissores presos a partes que se movem.
4. **Scripts**: nada de `Instance.new` por quadro; pré-aloque pools (partículas de aura, orbes, estalos) ou `task.delay` curto; `FX.tick` em passada única; operações pesadas (estilhaçar centenas de partes) quebradas em `task.wait()`/frames ou feitas 1× no evento; `BulkMoveTo`/`PivotTo` quando mover muitos objetos; `table.clear` em vez de recriar tabelas.
5. **Física**: partes destrutíveis viram corpos só durante ~2–4 s e depois `Anchored=true` (escombros fixos); `CanCollide=false`, `CanTouch=false`, `CanQuery=false` em tudo que é VFX; limite de corpos simultâneos (~120); gravidade 46 e quique.
6. **Streaming**: para arena pequena, `StreamingEnabled=false` é ok; em mapas grandes, ative e teste o rig (nosso rig é runtime, não replicado, então não é afetado).
7. **Qualidade adaptativa do jogador**: leia `UserSettings():GetService("UserGameSettings").SavedQualityLevel` (1–10) e, se ≤ 4: desligue DOF/Blur/SunRays, reduza `Bloom.Size`, `Atmosphere.Density` levemente, limites de partículas (50% emit), sombras de luzes locais; se ≤ 2: desligue `GlobalShadows`? (é do usuário) e corte poeira/fumaça para 60%. Aplique no início do playtest e ao mudar.
8. **Medir**: Shift+F2 (Summary/Render stats), F9 console, MicroProfiler (`Ctrl+Alt+F6`) com escopos `ShadowMapSystem`, `LightGridCPU`, `Perform/Scene/Glow`, `updateParticles`, `Perform/Scene/UI`. Compare pico da luta (nova/julgamento) com o standoff.
9. **VFX orçado**: explosão padrão ~10–20 Parts; nova/julgamento 2–3 explosões médias em vez de uma gigante; poeira/fumaça com `Emit()` limitado; luzes de flash com fade ≤ 0,6 s.
10. **UI**: reduza gradientes/cantos em textos; `UIShadow`/`CanvasGroup` com moderação; menos labels; não use `AbsoluteSize` em loop.

---

## 10. Plano de aplicação no projeto (ordem)
**Fase 1 — Luz & céu (Edit):** `visual_filme.luau` + `LightingStyle=Realistic` / `PrioritizeLightingQuality=Enabled`; comparar screenshots; otimizar luzes.
**Fase 2 — Câmera & enquadramento:** corrigir S2 (over-shoulder → 3/4 lateral az≈+46, el 9, dist 13,5), S5 (câmera fora do pilar/…), demais planos verificados por script; escudo raio 3,4.
**Fase 3 — UI v2:** HUD fina com ghost bar, cards refinados com entrada escalonada e linha decorativa, botão com fundo separado, vinheta/overlays (`ScreenInsets=None`), capítulos; testar em 16:9 e 4:3.
**Fase 4 — Modelagem & cenário:** estátuas/arcos com `generate_mesh` + `generate_texture` (ou CSG/EditableMesh), nuvens dinâmicas, poeira estelar, raios do eclipse; manter orçamento de draw calls.
**Fase 5 — Grade dinâmico & performance:** `CLIMA` no `m_main`, qualidade adaptativa, MicroProfiler, validação de 2 ciclos, `save_place`.

**Checklist de screenshot (antes/depois):** card inicial · standoff wide · orbes · low angle Colosso · esmagamento · carga do feixe · feixe · ajoelhado/pedra · pilar · nova (slow-mo) · queda · relâmpagos · julgamento · torre caindo · vitória sem card · card final.
**Checklist de performance:** nº luzes totais/visíveis, luzes com sombra, pico de partes VFX, draw calls/triângulos no pico, FPS em qualidade 10 e 5, tempo de script.

---

## 11. Fontes estudadas nesta etapa
- Roblox Creator Docs — Lighting (Unified Lighting, LightingStyle, PrioritizeLightingQuality, Brightness, ExposureCompensation, Environment scales, ShadowSoftness): https://create.roblox.com/docs/environment/lighting
- Roblox Creator Docs — Atmospheric effects (Density, Offset, Haze, Glare, Color, Decay): https://create.roblox.com/docs/environment/atmosphere
- Roblox Creator Docs — Post-processing effects (Bloom, ColorCorrection, SunRays, DOF, Blur, ColorGradingEffect): https://create.roblox.com/docs/environment/post-processing-effects
- Roblox Creator Docs — ColorGradingEffect / TonemapperPreset (Default × Retro): https://create.roblox.com/docs/reference/engine/classes/ColorGradingEffect
- DevForum — "Let There Be (Unified) Light! Unified Lighting is Fully Live" (jan–jul/2025): https://devforum.roblox.com/t/let-there-be-unified-light-unified-lighting-is-fully-live/3401512
- DevForum — "Extended Light Ranges: Doubling the Limit to 120" (set/2025): https://devforum.roblox.com/t/extended-light-ranges-doubling-the-limit-to-120/3954367
- Roblox Creator Docs — Dynamic clouds (Clouds em Terrain: Cover, Density, Color, Enabled): https://create.roblox.com/docs/environment/clouds
- Roblox Creator Docs — Sky (StarCount, MoonAngularSize, CelestialBodiesShown, texturas padrão): https://create.roblox.com/docs/environment/skybox
- Roblox Creator Docs — Improve performance / MicroProfiler / Scene Analysis / Design for performance: https://create.roblox.com/docs/performance-optimization/improve
- DevForum — "Real world building and scripting optimization for Roblox" (Staff, 2024): https://devforum.roblox.com/t/real-world-building-and-scripting-optimization-for-roblox/3127146
- Roblox Creator Docs — Meshes / EditableMesh / Solid modeling (CSG) / GeometryService (nov/2025): https://create.roblox.com/docs/parts/meshes · https://create.roblox.com/docs/parts/solid-modeling
- Roblox Creator Docs — Assistant / generate_mesh / generate_procedural_model / generate_texture / generate_avatar / Procedural models: https://create.roblox.com/docs/assistant/guide · https://create.roblox.com/docs/parts/procedural-models
- DevForum — "Procedural Models: Build Parametrized 3D Models with Code or AI" (mai/2026): https://devforum.roblox.com/t/full-release-procedural-models-build-parametrized-3d-models-with-code-or-ai/4642542
- Roblox Creator Docs — Character appearance / HumanoidDescription / SetAccessories / AccessoryDescription: https://create.roblox.com/docs/characters/appearance
- DevForum — "Upgraded HumanoidDescription API" (Instance support, ago/2024): https://devforum.roblox.com/t/upgraded-humanoiddescription-api/3105706
- Roblox Support — The Marketplace e guias de itens grátis (filtro Preço 0 / Get / 0 Robux; alerta contra golpes): https://en.help.roblox.com/hc/en-us/articles/203313300-The-Marketplace
- Roblox Creator Docs — UI: on-screen containers/ScreenInsets, UIStroke 2025 (ScaledSize, BorderStrokePosition, múltiplos), UI appearance modifiers, Adaptive design: https://create.roblox.com/docs/ui/on-screen-containers · https://devforum.roblox.com/t/full-release-uistroke-improvements-scaling-offsets-and-more/3958036
- DevForum — "Designing UI – Tips and Best Practices" (2024): https://devforum.roblox.com/t/designing-ui-tips-and-best-practices/3074034
- Guias independentes de iluminação (presets noturno/realista, erros comuns, orçamento de pós-processamento): robloxshaders.org, robloxbay.com, vi3w.in, kelvarionworks.com, simplified.media, AntB08/Roblox knowledge base.
