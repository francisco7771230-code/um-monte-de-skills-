# Modelos, rigs, mapas e mundo — Tower Defense no Roblox

Como representar torres, inimigos, o caminho, os pads, o lobby e os indicadores no mundo.
O nosso mapa pronto (18 pads, 8 waypoints, portal de entrada/base, decoracao) e gerado por
`assets/roblox-td-essential/BuildGame.template.lua`; os dados de torre/inimigo ficam em
`TD_Config.lua`.

---

## 1. Estrutura do mapa do nosso TD (`Workspace.TD_Map`)

```
Workspace
  TD_Map (Folder)
    Ground             Part 160x2x108, Grass, CanCollide=true, CanQuery=false
    Decor (Folder)     GrassPatch*, PortalPillar/PortalGlow/PortalBeam/PortalSign (+ BillboardGui + PointLight), Trunk/Leaves, Rock
    PathPoints (Folder)  "1".."8"  parts 1x1x1 transparentes com Attribute Index = i   (waypoints)
    Path (Folder)      Path1..7 (faixas Slate CanCollide=true), Edge*, Dash* (Neon), Corner1..8 (cilindros)
    TowerPads (Folder) Pad1..18 (part cilindro 5.7) com attrs PadId, Occupied, TowerId; PadRing_n (Neon)
  SpawnLocation        spawn do jogador no lobby do mapa; paredes invisiveis ao redor
```

- **Waypoints**: 8 pontos em `PathPoints/<i>`; o servidor le em ordem de `Index` e calcula segmentos
  e comprimentos cumulativos (`TD_Server.lua`). Para criar outro mapa, basta outro conjunto de
  waypoints + pads (o caminho visual e opcional).
- **Pads**: cada pad tem `PadId`, `Occupied` (bool) e `TowerId` (string, `""` vazio). O servidor
  consulta o pad por `PadId`, valida distancia do jogador e ocupacao; o cliente muda a cor/anel do
  pad pelo estado (`Occupied`/`TowerId`) lendo esses atributos.
- **Sem raycast de terreno para colocar**: o pad e a area de colocacao (mais simples e robusto que
  raycast livre). Para **colocacao livre** (estilo Dragon/Retro) use as regras da §4.
- `CanQuery = false` em todo decor e no chao; `CanCollide = false` no que e so visual (rails, dashes,
  aneis) para nao prender inimigos/servidor.

---

## 2. Modelos de torre (escolha por esforco)

### A. Nosso padrao: primitivas coloridas (zero assets)
`TD_Server.lua` monta a torre a partir de `color` da config: base (cilindro), corpo, cano/cabeca
apontando para o alvo, e um `BillboardGui` opcional de nivel. Funciona em qualquer lugar, sem
upload e sem Blender. Para "upar de verdade", troque a quantidade de pecas/particulas por nivel
(ex.: nivel 2 ganha um anel Neon; nivel 3 ganha segunda peca).

### B. Rig procedural "stud"/voxel (Dragon TD — `StudBuilder` + `DragonRig`)
- `StudBuilder.new(name, U)` cria um `Model` LEGO/stud por codigo (`.segment(...)`, `.box`, `.stud`,
  faces `Top/Bottom/Front/Back/Left/Right`, cores `Color3` ou `BrickColor`), sem Blender.
- `DragonRig` mede o bounding box, cria `RootPart` invisivel (`Transparency=1`, `CanCollide=false`,
  `CanTouch=false`, `CanQuery=false`, `CastShadow=false`) e solda as pecas com `Motor6D`.
- Ideal para criaturas/bosses grandes feitos 100% em codigo, animaveis por Motor6D.

### C. Rig R6-like com `Humanoid` (Retro TD / SpongeBob)
- Modelos: `Humanoid`, `HumanoidRootPart` transparente, `Torso`, `Head`, `Left/RightArm/Leg`,
  `BodyColors`, pasta `Animations` (`ObjectValue` -> `Animation`), `Model Weapon` e sub-modelos.
- A propria **torre e um personagem parado** com `Animator` + animacoes `Idle/Walk/Attack/Summon/
  Super1/Super2` por `Channel` (`LocomotionChannel`, `ActionChannel`) e `Priority`.
- `BulkSanatizeEntries` (Retro) padroniza qualquer modelo vindo de DB: encontra `HumanoidRootPart`,
  `Humanoid.EvaluateStateMachine = false`, `DisplayDistanceType = None`, `Anchored = (part ==
  PrimaryPart)`, collision group `Enemies`/`Units`, clona anims e garante `Animator`.
- Em torres/aliados parados: `Anchored = true` no `PrimaryPart`, `Humanoid.PlatformStand` ou
  `WalkSpeed = 0`; inimigos: `Anchored = false` + `Humanoid:MoveTo` ou replica manual pelo caminho
  (`HumanoidRootPart.CFrame = pathCFrame`, `Anchored = true` tambem funciona e e mais barato).
- **Melhor opcao para a nossa arquitetura** quando houver modelos prontos (R15/R6 do usuario):
  `Anchored = true` + `CFrame` controlado pelo servidor; `Humanoid` so para `Animator`/anims.

### D. Skins por `ModelName` (SpongeBob)
`TowerData/<Torre>.Skins[skin] = {ModelName, HotbarFraming, HeadshotFraming, PortraitReach,
Animations}`; `ModelStreamToolkit:MakeKey(torre, ModelName)` busca o modelo numa pasta de assets e
cai num `DEFAULT_TOWER` se faltar. `prepareDisplayModel(model)` clona para o ViewportFrame:
`CanCollide/CanQuery/CanTouch = false`, `Massless = true`, destroi `BaseScript`, desliga
`Humanoid` (sem state machine, sem health display) e **reconstroi as juntas** como
`WeldConstraint` da `PrimaryPart` para todas as pecas alcancadas por `JointInstance`/
`WeldConstraint`/`Constraint` (medido pelo grafo). Use isso para miniatura/retrato de torre.

### Regras de ouro para modelos de torre
1. `PrimaryPart`/`HumanoidRootPart` sempre definido; tudo `Anchored = true` se a torre nao anda.
2. `CanCollide = false` em tudo que nao e o chao; inimigos nao devem trombar em torre.
3. Collision groups: `Towers` (nao colide com `Enemies`), `Enemies` (nao colide com `Enemies`).
4. Peca de "muzzle": uma `Attachment`/Part `Muzzle` no modelo para o projetil sair do lugar certo.
5. Nao use `Script`/`LocalScript` dentro de modelo clonado: o servidor cria o comportamento.
6. `Transparency`/tween de dano por Attribute (`Tower:SetAttribute("Flash", n)`) e o cliente le.

---

## 3. Modelos de inimigo

- Nosso TD: primitivas por inimigo (`color`, `bodyColor`, `size`) com `Humanoid` opcional, mais
  `BillboardGui` de vida. `flying` pode flutuar (`Y` acima do caminho) e `armor` so muda a cor/badge.
- Inimigos de referencia:
  - Retro: `Humanoid` + `HumanoidRootPart`, `Health`/`UID` em Attributes; `Reanimated_<id>` clona
    o modelo e ajusta HP; `DamageHighlight` via Attribute; `EnemyDestroying` signal limpa UI.
  - Fish: `{Type="base", Health, WalkSpeed, LeakDamage, Name, Scale, Model}`; `IsFinalBoss = true`
    ganha barra no topo; modelos animados por clip (`Walk`, `Death`, `Spawn` com marcador `Land`).
  - SpongeBob `EnemyData`: `BaseDamage` (dano vazado), `MaxHealth`, `MovementSpeed`,
    `SpawnShields = {Bubble = 50}`, `StatusEffects` e `OtherEffects` declarativos.
  - Reverse: `UnitStats` com `Health`, `Movespeed`, `EnergyCost`, `Shield`, `Rarity`, `Origin`,
    `SpecialEffects/OnDeathEffects` e tempos de animacao exatos por marker keyframes.
- **Sugestao para bosses**: `Model.Scale` maior, cor mais escura, `BillboardGui` de nome,
  `Highlight` (FillTransparency 0.7, OutlineColor vermelho) e barra dedicada no HUD.

---

## 4. Posicionamento de torres

### Pads (nosso TD)
1. Cliente seleciona torre na build bar -> hover nos pads.
2. Cliente manda `PlaceTower(padId, towerId)`; servidor valida: pad existe, nao ocupado, torre
   desbloqueada, dinheiro >= custo, jogador perto do pad (`(hrp.Position - pad.Position).Magnitude
   <= MAX_PLACE_DIST`), limite de torres.
3. Servidor marca `pad.Occupied = true`, `pad.TowerId = towerId`, cobra, cria a torre e responde
   `Result` (`Success` / `NotEnoughGold` / `Occupied` / `TooFar` / `LimitReached`...).

### Colocacao livre (Dragon / Retro / Fish)
- **Dragon `PlacementRules`**: raycast do mouse para achar o chao/superficie; footprint da torre
  (cubo/raio); checa overlap contra `Scenery` (parts do mapa), inclinacao maxima, altura, distancia
  minima entre torres, regras especiais (`onRoad`, `WALL_ROAD_END`).
- **Retro**: `Workspace.Map.PlacementAreas` (Models por altura) + `TowerBarriers` (paredes
  invisiveis `CanCollide`/`CanQuery`) + `NoPlacementArea (OutOfBounds)`; a torre so cabe dentro da
  area permitida e fora das barreiras.
- **Fish**: `Path` + `Placement` com regras nos pads/zonas; `PlacementAreas` como partes coloridas
  no chao (verde/vermelho no hover).
- **SpongeBob**: `PlacementResults` e um enum de resultado — o servidor devolve exatamente o motivo
  (`Success`, `InvalidPosition`, `InvalidSurface`, `TooSteep`, `TooHigh`, `OnPath`, `Blocked`,
  `Uneven`, `Obstructed`, `LimitReached`, `NotOwned`, `NotEnoughGold`, `MatchOver`, `WrongSpot`,
  `NotNow`, `RateLimited`).
- **Servidor sempre revalida** o CFrame/posicao recebido do cliente (nunca confie no ponto do
  cliente): raycast no servidor + distancia maxima do jogador + dentro do mapa.

### Indicadores no mundo (baratos e legiveis)
- **Anel de alcance**: `Part` cilindro fino (`Size = (0.2, 2*range, 2*range)` girado, `Shape =
  Cylinder`) ou `SurfaceGui` circular (ver `gui-patterns.md`); `Neon`, `Transparency = 0.6`,
  `CanCollide/CanQuery = false`. Aparece quando a torre esta selecionada ou no hover de colocacao.
- **Pad**: anel Neon azul quando vazio, verde quando selecionado, vermelho/dourado se ocupado ou sem
  dinheiro. Use `Highlight` (Adornee = modelo da torre) para o contorno de selecao.
- **Range circle em GUI** (Retro `TowerStatDisplayFormat.ShowRadiusCircle` / Fish `Radius`): um
  `Part` com `SurfaceGui`/`Decal` em forma de anel e `Size`/`Transparency` controlados pelo cliente.

---

## 5. Caminhos e setas no chao

- Nosso TD: waypoints (`PathPoints`) + segmentos retos; o servidor calcula `cum` (comprimento
  acumulado) e move inimigos por distancia (`dist / total`).
- **Bezier (Retro)**: `BezierPath:CalculateUniformCFrame(progresso)` com `PathLength`; setas
  animadas projetadas no chao correm o caminho a ~15 studs/s durante a preparacao da onda
  (`Observers.WaveActive` cria clones a cada 0.5s em `Workspace.PathArrows` e destroi no fim).
  Para variar cor por path, some +60° de HSV por indice.
- **Mostrar o caminho sempre**: dashes finos (`Neon`, `Transparency 0.15`) e setas direcionais a
  cada ~7 studs (nosso `Dash` no `BuildGame.template.lua`).
- **Portais**: entrada vermelha e base verde com `BillboardGui` de texto (`ENTRADA`, `BASE`) e
  `PointLight` — o jogador sabe de onde vem e para onde vai.

---

## 6. Lobby, fila, zonas de menu e bases (quando o jogo cresce)

- **Dragon**: `Workspace` com `Dragons`, `Mines`, `Allies`, `SkyHall` e `PlayPadSky1..3` com
  atributos `Map`, `FixedDifficulty`, `Group`, `Event` — clicar no pad manda `JoinMap` com esses
  dados; `PadLine` desenha a linha do pad ate o portal.
- **Retro**: bases `Model` com tag `BaseModel` (`CommanderBase`, `TrolleyBase`) e `DisplayName`.
- **Fish**: `PlayArea/{ClassicMode, EndlessMode, ComingSoon}` com `Gamepads` (`Model` tag
  `Gamepad`, attrs `Capacity`, `Mode`, `State` JSON `{occupants, mapIds}`), `TowerPreviews`,
  `MenuTrigger` com `attr menu = "..."` abrindo menu por `ZonePlus`.
- **SpongeBob**: partes com tag `MenuZone` e attrs `View/Title/Description/Ring` viram anel no
  chao (escalado ao OBB da zona) e chamam `GuiViewManager:SetView(View)`; `QueuePads` (`QueuePad`,
  `QueueId`) + `ActiveRift` (`RiftMap`, `RiftClosesAt`, `OpenRift`) para filas de partida.
- **Reverse**: `Lobby/MainIsland` (`RockWall`, `Spawns`, `FloatingRocks`, `Bridges`, `Trees`,
  `Bushes`, `Grass`, `Flowers`, `SmallRocks`) e `CatchPlayersParts` (`CatchPlayersPart`
  transparente com `CatchBound = true` em caixa ao redor do mapa para pegar quem cai).
- **Regra geral**: tudo interativo no lobby e marcado por **CollectionService tag + Attributes**;
  o cliente le os attrs e monta a UI/acao (o servidor le os mesmos attrs para validar).

---

## 7. Organizacao recomendada do Workspace para um TD novo

```
Workspace
  Map (Folder)            -- ou 1 Model com Base/Path/Placement
    Ground, Decor
    PathPoints/1..N (attrs Index)
    Path (visual)
    TowerPads/Pad1..N (attrs PadId, Occupied, TowerId)
  Lobby (Folder)          -- opcional: PlayPads, MenuZones, QueuePads
  Players                 -- (auto) personagens
ReplicatedStorage
  TD_Config (ModuleScript)  TD_Remotes (Folder com RemoteEvents/Functions)
ServerScriptService
  TD_Server (Script)
StarterPlayer.StarterPlayerScripts
  TD_Client (LocalScript)
```

- Nao use `StreamingEnabled` em TD pequeno (o nosso `BuildGame.template.lua` forca `false`); em
  mapas grandes, cuidado para nao sumir caminho/pads do cliente — marque `ModelStreamingMode`.
- `StarterGui` vazio e valido (UI 100% em codigo no `TD_Client.lua`); se o usuario tiver GUI pronta
  em `StarterGui`, clone templates de `ReplicatedStorage.Gui.*` (estilo Reverse) em vez de criar
  tudo do zero.
- Pastas/atributos em ingles e ASCII (evita problemas de encoding e facilita `GetFullName`).
