# GUI de Tower Defense no Roblox — padroes que funcionam

Regra de ouro: **HUD limpo em volta, acao no centro**. O jogador precisa ver moedas/vidas/onda, o botao de chamar onda, os cartoes de torre e o cenario — sem menus cobrindo o mapa.

## 1. Layout padrao de HUD (testado no nosso TD)

```
+----------------------------------------------------------------------+
| [R$ 500] [V 20] [O 2/20]                          [ Proxima onda ]  |  topo
|  MOEDAS   VIDAS   ONDA                          [ 1x ] [CHAMAR]     |
|                                                                      |
|                         ( mapa / camera fixa )                       |
|                                                    +--------------+  |
|                                                    | Torre selec. |  |
|                                                    | Nivel 1/4    |  |
|                                                    | Dano/Alcance |  |
|                                                    | [MELHORAR]   |  |
|                                                    | [ALVO: ...]  |  |
|                                                    | [VENDER]     |  |
|                                                    +--------------+  |
|               dica contextual (1 linha, discreta)                    |
|            [ Blaster ][ Cannon ][ Frost ][ Sniper ]                  |  base
+----------------------------------------------------------------------+
```

Elementos e responsabilidades:
1. **Stat cards (topo esquerdo)**: 3 cartoes `176x64`, icone circular colorido + valor grande (GothamBold 22) + legenda pequena em caps (10). Cores: moedas dourado `(250,204,21)`, vidas vermelho `(239,68,68)`, onda azul `(56,189,248)`.
2. **Wave panel (topo direito, `372x158`)**: status (`Proxima onda em 12s`), botao `1x`/`2x` no canto, previa (`6x Goblin, 5x Corredor`) em texto muted com `TextWrapped`, botao grande `CHAMAR ONDA (+R$ 8)` que mostra o bonus de early call. Durante a onda vira `ONDA EM ANDAMENTO` desabilitado visualmente.
3. **Build bar (base central)**: cartoes `168x96` com nome, papel (`Dano unico`), custo em dourado e badge de hotkey `1-4`. Estado:
   - selecionado: fundo azul escuro `(25,58,86)` + stroke accent `(56,189,248)` grosso;
   - acessivel: `panel2 (30,41,59)`;
   - sem dinheiro: escurecido `(22,28,40)` + texto com transparencia.
4. **Tower panel (direita, `306x288`)**: titulo, `Nivel n/4`, stats em uma linha, extra/descricao, botao MELHORAR com custo (ou `NIVEL MAXIMO`), botao ALVO ciclando os 5 modos, botao VENDER com reembolso. Visivel so com torre selecionada.
5. **End overlay (fullscreen)**: fundo `(2,6,23)` transparencia 0.45 + painel central `480x290` com titulo grande (42) VITORIA!/DERROTA, subtitulo, info de moedas/vidas e botao `JOGAR NOVAMENTE`.
6. **Hint label**: 1 linha acima da build bar explicando o modo atual (selecao de torre -> "clique em um terreno vazio"; senao -> atalhos).

## 2. Helpers de construcao em codigo (copie do `assets/roblox-td-essential/TD_Client.lua`)

```lua
addCorner(parent, radius)        -- UICorner
addStroke(parent, color, thick, transparency) -- UIStroke
makePanel(parent, size, position, anchor, zIndex)
makeLabel(parent, text, size, position, color, font, textSize, alignment)
makeButton(parent, text, size, position, bg, textColor, fontSize)
```

Detalhes que fazem parecer profissional:
- `BackgroundColor3 = (15,23,42)` com `BackgroundTransparency = 0.06` + `UIStroke (71,85,105)` 1.5 tr 0.35 + `UICorner 12`.
- Botoes com `AutoButtonColor = true`, `UICorner 10`, `UIStroke (255,255,255)` tr 0.82.
- `ScreenGui`: `IgnoreGuiInset = true`, `ResetOnSpawn = false`, `ZIndexBehavior = Sibling`, `DisplayOrder = 5`.
- **`Frame.Active = true`** em paineis para o clique nao atravessar pro cenario; `ClickCatcher` (TextButton transparente fullscreen, ZIndex 1) atras de tudo para o raycast de pads.
- Textos em ASCII (sem acentos) quando gerados via MCP/scripts para evitar mojibake.
- Cores de estado: sucesso `(34,197,94)`, sucesso escuro `(22,101,52)`, perigo `(239,68,68)`, perigo escuro `(127,29,29)`, destaque `(37,99,235)`, muted `(148,163,184)`.

## 3. Padroes dos jogos de referencia estudados

### Dragon Tower Defense (`103076556916764`) — UI 100% por codigo, escala para dezenas de telas
- Nao existe nada em `StarterGui`: tudo e criado por `UIKit` (ModuleScript em `ReplicatedStorage.Shared`) e cada menu e um ModuleScript em `StarterPlayerScripts.Client` (`ShopMenu`, `UnitsMenu`, `RaidMenu`, `DifficultyMenu`, `IndexMenu`, `TalentsMenu`, `BattlepassMenu`...).
- **`UIKit`** (90 KB) e um design system proprio: paleta (`BLUE (0,172,255)`, `GREEN (46,204,46)`, `RED (240,36,44)`, `GOLD (255,205,50)`, `MONEY (110,255,80)`, `INK (2,30,56)`), fonte `Font.fromEnum(Enum.Font.FredokaOne)`, `KIT` de imagens (`rbxassetid://...` slash/checkers/sunray/close/plus/search), `DIFFICULTY_COLORS`, helpers `corner`, `stroke`, `paint`, `text`, `button`, `checkers`, `screen`, `window`, `pop`, `press`, `countTo` (contador animado), `flyReward` (moeda voando pro HUD), `toastIn`, `currency`, `coinIcon`, `commas`.
- **HUD (`Client.Hud`)**: botoes laterais em grade (`UIGridLayout` 3 colunas, celulas 100x100, padding 24x26) com icone + nome; barra inferior de moedas/gemas (`UIListLayout` horizontal, 220x58 cada, padding 24) que usa `countTo` + `pop` e `flyReward` quando o atributo muda (`LocalPlayer:GetAttributeChangedSignal("Coins")`); toast no centro inferior que aparece com tween e some em 2.3s; `Notify` remote dispara toast.
- **`DifficultyMenu`**: janela `UIKit.window(parent, "Pick Difficulty", {Size=UDim2.fromOffset(700,560)})`; lista com `UIListLayout` padding 12; cada linha e um `TextButton` 700x76 com `UIKit.corner(12)`, `stroke(3.5)`, titulo colorido por dificuldade, subtitulo `"%d waves · Recommended: ..."`, icone de moeda + recompensa, botao `Play` 130x52 a direita com `AnchorPoint (1,0.5)`; clique pulsa (`UIKit.pop`) ou dispara `Remote:FireServer(id)` e fecha; `onClose` faz limpeza (`LeavePad:FireServer`).
- **Popup de janela**: `UIKit.window` retorna objeto com `.Body`, `:open()`, `:close()`, `onClose`, e redimensiona `u30.Frame.Size` conforme numero de linhas (700 x linhas*88+66+8).
- **Listas e atributos**: UI le dados de `PlayerGui.MyData` via `MyData.get/changed` (atributos + BindableEvent), nao por RemoteEvent a cada mudanca.

### SpongeBob Defenders — tema fechado, escala Px e componentes auto-ajustaveis
- **`SBDTheme`** (Systems/UI/Util): um unico modulo com paleta (`Ink #0b0e30`, `Navy #000540`, `Rim #9caaf6`, `Selected #00e1f5`, `Accent #ebff00`, `Bad #ff4a4a`), transparencias por tipo (`Glass 0.38`, `Scrim 0.35`), cantos (`Panel 24 / Tile 26 / Button 18 / Row 14`), strokes (`Panel 5 / Selected 6`), **gradientes de texto** (`sheen(a, b)`: cor cheia ate 0.5, escurece ate 1.0) e botoes nomeados (`Green`, `Cyan`, `Gold`, `Red`, `Purple`, `Magenta`, `Pearl`, `Grey`, `Slate`, `Steel`, `Dim`, `Navy`) cada um `{ Fill = ColorSequence, Stroke }`. Painel: `Corner 37`, `Fill #000540 → #0048b4`, `Rim #7c99ee`. Estados de upgrade: `Ready` (botao Green, bandeja verde escura), `Short` (Dim, cinza), `Max` (Purple), `Locked` (Grey). Copie a ideia: **estado semantico -> par de cores**, nunca cor solta no codigo.
- **`Px` (escala responsiva)**: `px(n)` converte px de design para a tela (visual `CanvasSize = 2036x1146` / `Compact 1697x955`); a raiz e `viewportY^0.5` arredondada para `{0.5, 0.6, 1, 1.25, 1.5, 1.75, 2, 3}` e reativa via Vide; `fit(w, h, pad, "Safe")` devolve a escala que cabe a resolucao de design na tela. Mede a safe area de verdade com dois `ScreenGui` de probe (`ScreenInsets.None` e `CoreUISafeInsets`) e `GuiService.TopbarInset`. No nosso TD, o equivalente barato e `scale = clamp(viewport.Y / 1080, 0.75, 1.6)` aplicado no `UIScale` da HUD.
- **`HudBottomRow` / lane awareness**: a HUD inferior recalcula a posicao das faixas conforme `TouchScale`, altura da hotbar e paineis abertos (`setLaneTop("HudBottomRow", y)`), para nada encostar.
- **`StatChip` (texto que sempre cabe)**: mede a largura real do texto (`UseTextWidth`/`TextService:GetTextSize`) e reduz o `TextSize` ate caber (remove tags RichText antes de medir; `TextGroup` sincroniza varias copias do mesmo valor). **`TowerStatRow`**: layout em tabela congelada por metrica (`Large 278x86` com Tile 99 + Glyph 76 + Label 48 + Value 68; `Compact 152x42`), variante "rising" com valor subindo, gradiente giratorio (`spinnable`).
- **Currencies**: `HudCurrencyRow` gera pills com `Rim`/`Sheen` por moeda (PowerPearls roxo, Doubloons dourado, Imagination branco, Gems verde) e tooltip de recompensa.
- **View manager**: `GuiViewManager:RegisterView(container, {Name, Visible = atom, VisiblePredicate, Group, Data})`, `SetView(name)`, `ObserveView` — telas acendem/apagam por estado reativo; `MenuZone_ClientComponent` faz zonas do lobby chamarem `SetView(View)` ao entrar. `GenericProgressBar`, `BaseMenu`, `HudSlantButton`, `RarityElements`, `TowerTraitCircles` sao os blocos reutilizaveis.

### Reverse TD — StarterGui pronta + clone de templates
- **Templates no ReplicatedStorage**: `Gui/UnitProfiles/<Unidade>` (Frame) e `CloneUnitProfile(name)` clona, aplica icone de raridade (`ApplyStarRarity`: `Gui/StarRarities[Rarity]`) e o script posiciona com Attributes do template `Gui/UnitProfileParts/Inventory` (`CardSize`, `MainFramePosition`, `MainFrameAnchor`) — evita hardcodar layout no codigo.
- **Cartao de loadout**: `MainFrame` (0.84x0.80 + `UIAspectRatioConstraint`), `UIScale` com `ActiveScale`, `UIGradient`, 3 `UIStroke`, `UIShadow ActiveGlow`; slots `Unit1..4`/`Rune3` com `EmptySlot/NameText/LvlText/LockImg` e `ClickArea` transparente cobrindo o cartao (ZIndex 20). Estado vazio = `EmptySlot` visivel; ocupado = icone + nivel.
- **`LvlBarColors` por estado**: `Upgradeable` (verde), `NotUpgradeable` (azul), `Max` (laranja/amarelo), `Evo` (roxo) — cada um `{UIStroke = ColorSequence, Bar = ColorSequence}`; aplique no `UIStroke`/`UIGradient` da barra de nivel.
- **`EquipGlow` em camadas**: 3 `UIStroke` (Extra 0/4/6, Thickness 2/1/1) em `Frame`s ao redor do cartao com transparencia pulsando entre `Min`/`Max` (tween alternado) e texto/gradiente trocando `"Equip"` ↔ `"Unequip"`; `ToSlotSpace` converte posicoes.
- **Retry de RemoteFunction**: `repeat ok, res = pcall(InvokeServer) ... task.wait(0.5) until ok`; para dinheiro, contador de corrida + atributo `OwnCratesOpening` descarta respostas velhas. `ExpBar.Size = UDim2.new(exp / 250, 0, 1, 0)`.
- **Painel de descricao**: `Window` com `HiddenY = -0.6 -> 0`, `OpenTime 0.4`, `CloseTime 0.25`, `CloseKeys = {ButtonB}`, esconde botoes contextuais no modo principal (`HideInMain`), sons `Hover/Open/Close`.

## 4. Regras de UX para TD no Roblox

- **Preco sempre visivel** no cartao e no botao de upgrade; cor muda quando nao da pra pagar.
- **Previa da proxima onda** sempre presente: o jogador precisa planejar contra blindado/boss.
- **Feedback imediato no hover**: terreno vazio + torre selecionada = verde; ocupado = dourado; vazio sem selecao = cinza; anel de alcance da torre selecionada.
- **Hotkeys**: `1-4` torres, `Espaco` chamar onda, `F` velocidade, `Esc` cancelar. Mostre a tecla nos cartoes.
- **Acessibilidade**: `TextScaled` em textos que podem crescer; `TextWrapped` em descricoes; `UIAspectRatioConstraint` em icones.
- **Mobile/gamepad**: botoes grandes (>= 44px), nada depender so de hover; `Activated` funciona para toque/mouse. (A tecla e o hover sao bonus para PC.)
- **Animacoes leves**: `TweenService` para pop de botao, contador de moedas, toast; nunca tween em loop por frame em muitos elementos.
- **Overlay de fim** com botao grande `JOGAR NOVAMENTE` e resumo da run.

### Padroes "world-space" (retro_td_1 / retro_td_2, codebase Teawork)
- **BillboardGui de inimigo (EnemyOverhead)**: `Frame Healthbar` (AnchorPoint 0.5,1 na base) com `Frame Fill` scale X = Health/MaxHealth e `TextLabel EnemyName` acima (TextScaled). Para bosses, barra separada no topo da tela (ver abaixo).
- **Indicadores no chao**: `SurfaceGui` em part fina (TowerIndicatorRound com `UICorner`, TowerIndicatorSquare) com 2 frames: `OuterStroke` (bg 0.8 + UIStroke) e `InnerStroke` (bg 1.0, levemente menor via `Size = 1,-14`). Trocar a cor/visibilidade para hover/valido/invalido e para o anel de alcance.
- **Drop part**: `BillboardGui` (AlwaysOnTop) com `ImageLabel Icon` 80% + `UIAspectRatioConstraint`, `TextLabel Amount` ("x1", AnchorPoint 1,1) com `UIStroke` grosso para ler sobre qualquer fundo.
- **BillboardGui de display/loja**: `TextLabel` com `UIGradient` + `UIStroke` e texto `"Noli IV | Heroic"` (TextScaled).

### Barra de vida do boss / base (HealthBar com "ghost damage")
- `Frame Healthbar` com dois fills sobrepostos: `Fill` (atual, tween 0.25s a cada mudanca de atributo `Model:GetAttribute("Health")`) e `HealthEffect` (o "fantasma" branco que persegue o dano depois de um delay/segunda tween 0.5s — copia do RoundInfo.UpdateBar).
- Cor do fill por gradiente de vida: `ColorSequence` vermelho(0) -> laranja(0.3) -> amarelo(0.7) -> verde(1) aplicada com `MathPlus.GetColorAtTime(seq, fracao)`. Tambem pode ser `UIGradient` fixo (0.5, 0.5) com `Fill.Size` mudando.
- **TopbarInset**: sempre posicionar HUD topo-centro com `Position = UDim2.new(0.5, 0, 0, GuiService.TopbarInset.Height + offset)` e ouvir `GuiService:GetPropertyChangedSignal("TopbarInset")`.
- Em telas pequenas (`GuiService.ViewportDisplaySize == Small`), esconder boss bar quando o painel de selecao de torre (`ViewTower.UI.Visible`) esta aberto.
- Boss bar por boss: clone de um `Template`, `Name = enemy.UID`, `EnemyIcon.Image = EnemyEntry.Icon`, `EnemyName.Text = EnemyEntry.Name`; `EnemyController.EnemyDestroying` remove a barra.

### Botoes com estados por Attribute ("State")
Padrao Rust/Teawork-like: o botao e um `TextButton`/`ImageButton` com atributos visuais definidos por **UIStyle/UIStyleRule** ou por um listener `GetAttributeChangedSignal("State")`. Estados usados: `ActiveGreen`, `ActiveRed`, `ActiveBlue`, `ActiveOrange`, `Inactive`. Vantagens:
- a logica so chama `button:SetAttribute("State", "Inactive")` quando nao ha dinheiro / cooldown / maximo;
- `TowerButton` de torre usa `UIGradient.Color = Rarity.Gradient` + `UIStroke.Color = Rarity.StrokeColor` (raridade vira cor da arvore de UI);
- `TowerButton` tambem mostra `Trait` frame (StyleTraitFrame: nome, icone, gradiente da qualidade, `Glow` com `GlowColor`, tooltip `InfoHover` via `SetAttribute("InfoString", desc)`).
- `TowerAction` (habilidade ativa) so fica visivel se `GetTowerControlVisibility(tower)` retornar true; muda `State` para ActiveOrange quando cooldown acabou.

### Estrutura de GUI modular por servico (retro_td_1/2, Teawork)
- Nao existe nada em `StarterGui`. `GuiService` cria/gerencia cada tela (modulos com contrato: `Start(ui)`, `OnShow`, `OnHide`, `VisibleGroup`). `BaseGui:Show()` esconde as outras UIs do mesmo `VisibleGroup` antes de mostrar (grupo `"BigFrames"`, etc.) e dispara `OnShownSignal/OnHiddenSignal`.
- Cada elemento e acessado por caminho (`ui.UI.YesButton`, `ui.UI.TowerButton.Price`), e o layout fica em ScreenGuis templates clonados para `PlayerGui` (ex.: `PlayerGui.UnitManager.UnitManager.Holder.Towers`).
- Padrao de votacao (SkipWave): painel lateral desliza de `UDim2.fromScale(-0.21, 0.5)` para `(0.005, 0.5)` com `TweenInfo.new(0.5)`, mostra `Yes: N / No: M` atualizado por evento; botoes desabilitam apos voto. Reutilize para votar pular onda em co-op.
- Texto com RichText: `Info.Text` contendo `<b>`, `<stroke color="#1b1b1b" transparency="0.1"><font color="#08ff1d">$400</font></stroke>` para destacar valores em mensagens (nao esqueca `RichText = true`).
- `TimescaleVipAdPrompt`, `ToggleUISmallScreen`, `HideCoreGui`: sempre ter um modulo para telas pequenas e para esconder CoreGui se necessario.
- Numeros grandes: `Suffix.Comma(v)`, `Suffix.FixDisplayFloat(v, 2)`, formatos por tipo (`$1,234`, `12.5s`, `12.5m`, `x1.5`, `+25%`, `-10%`); icones sempre com `UIAspectRatioConstraint`.
