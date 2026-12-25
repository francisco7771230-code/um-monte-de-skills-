# Os 7 jogos de Tower Defense estudados (codigo, GUI, modelos, sistemas)

Todos sao "client saves" feitos com UniversalSynSaveInstance: nao tem `ServerScriptService` nem
scripts de servidor. Valem como fonte de **UI, configs, dados, modelos, VFX e logica client/shared**;
a logica autoritativa de servidor fica no nosso `assets/roblox-td-essential/TD_Server.lua`.

Fonte local (copia ASCII): `C:\Users\Francisco\AppData\Local\Temp\opencode\refs\*.rbxl`
Analises extraidas: `C:\Users\Francisco\Documents\Projeto Padrão\TowerDefense\refs\<jogo>\`
(`inventory.txt`, `gui_tree.txt`, `ws_tree.txt`, `picked.txt`, `scripts/*.lua`).

---

## 1. Dragon Defense — `dragon_td.rbxl` (Universe 10769924774)

**Escala**: 363 scripts, 34 models no Workspace, 4032 parts. Zero pastas de servidor, zero
`StarterGui`. Tudo em `ReplicatedStorage.Shared` (modulos) + `StarterPlayerScripts.Client` (menus).

### Dados e economia (`Shared.GameConfig`, 356 KB)
- Constantes no topo: `START_CASH = 600`, `MAX_PLACED = 16`, `BASE_HP = 100`,
  `AUTO_START_SECONDS = 30`, `DATA_VERSION = "v1"`, `DATASTORE_NAME = "DragonDefense_" .. v`,
  `Runtime = {timeScale, baseScale, speed, paused}`, `FIRST_MATCH = {startSeconds=10, bonusWave=2,
  bonusDelay=2, bonusCoins=100, speedTipWave=3, ...}` (tutorial de primeira partida sem parecer tutorial).
- `TEST_GAME = {universe=..., Lobby=..., SunnyMeadow=..., raidDay=true}` -> `IS_TEST_GAME` detectado
  por `game.GameId`, usado para chaves/limites de teste.
- Tabelas gigantes: `DRAGONS` (por id), `ENEMIES` (por id, `boss = true`), `MAPS` (30+ arquivos/mapas),
  `SUMMON` (odds por raridade, `resetSeconds`, `SUMMON_FORCE` com janelas `from`/`to` que forcam
  um id em certo horario), `DIFFICULTIES`, `RAID_STAGES`.
- `Shared.Summon`: periodo deterministico `p, nextReset = floor(t / resetSeconds), (p+1)*resetSeconds`;
  tabela de odds expandida e forca por horario. Bom exemplo de gacha/summon com pity deterministico.
- `Shared.Prices`: cache de `MarketplaceService:GetProductInfoAsync(id, Enum.InfoType.Product)` com
  dedupe de chamadas concorrentes (guarda co-coroutines em fila por id).

### Modelagem procedural (sem Blender!)
- `Shared.StudBuilder`: construtor de modelos "stud" (voxel/LEGO) — `StudBuilder.new(name, U)` cria
  Model, `.segment(...)`, `.box/.stud` etc.; pivot `U`, frentes `{"Top","Bottom","Front","Back","Left","Right"}`,
  cores aceitam `Color3` ou `BrickColor`. Colecao com `CollectionService` tag `"StudAnimal"`.
- `Shared.Models`: `Models.dragon(id, rarity, level, skin, ...)` e builders por inimigo usam
  `StudBuilder` + `DragonRig` para montar o personagem inteiro em codigo.
- `Shared.DragonRig`: pega bounding box do model, cria `RootPart` invisivel (`Transparency=1`,
  `CanCollide=false`, `CanTouch=false`, `CanQuery=false`, `CastShadow=false`), solda com `Motor6D`.
- `Shared.Models` + `Enemies.*` (12 arquivos) + `Dragons.Common` + `Maps.SunnyMeadow` (mapa como
  codigo, nao .rbxm) + `RaidMapGen` (geracao procedural de raid).
- Workspace do jogo: `Dragons`, `Mines`, `Allies`, `RaidHallScenery`, `EndlessHallScenery`,
  `AutumnLeaves`, `RideMounts`, `VFX`, `BossFX`, `CrystalFX`, `AttackFX`, `OrbitMoons`, `SkyHall`
  (321 parts com `PadLine`, `PlayPadSky1..3` com attrs `Map`, `FixedDifficulty`, `Group`, `Event`).

### Navegacao / caminhos (`Shared.Path`)
- Caminhos com **comprimentos cumulativos** (`cum`), direcoes, `posAt(t)`, `closest`, `distanceTo`,
  suporte a `twin`/`merged`/`canon`, `laneStart`/`laneEnd`, `onRoad`.
- `PlacementRules`: raycast no chao/estrada, footprint da torre, distancia minima entre unidades,
  checagem de overlap de bounds contra `Scenery`, regras `onRoad`/`WALL_ROAD_END`.
- `Client.Hud`: le atributos do player (`Coins`, etc.); veja `references/gui-patterns.md`.

### UI (100% codigo)
- `Shared.UIKit` (90 KB): paleta, fonte `FredokaOne`, `KIT` de imagens, helpers `corner`, `stroke`,
  `paint`, `text`, `button`, `checkers`, `screen`, `window`, `pop`, `press`, `countTo`, `flyReward`,
  `toastIn`, `currency`, `coinIcon`, `commas`.
- `StarterPlayerScripts.Client.*`: `Hud`, `DifficultyMenu`, `ShopMenu`, `UnitsMenu`, `RaidMenu`,
  `IndexMenu`, `TalentsMenu`, `BattlepassMenu`, `SettingsMenu`...
- `MyData` (PlayerGui): wrapper de atributos + BindableEvent; UI le de `MyData.get/changed`, nao
  de RemoteEvent a cada mudanca.
- `RaidMatch` (shared): campanha de raid com estagios; `baseOf(i)` mapeia 10 ondas para
  Normal/Normal/Hard/Hard/Insane/Insane/Nightmare×4; `setup(...)` gera grupos e boss.
- VFX em massa: `MagicFX` 376 KB, `AttackFX` 180 KB, `BossFX` 153 KB; `Client.MatchFX.VFX`.

### O que roubar para o nosso TD
1. `UIKit` + UI por modulo de menu (ja temos helpers equivalentes no `TD_Client.lua`).
2. Path com comprimentos cumulativos e funcoes prontas (`posAt`, `closest`, `distanceTo`).
3. `PlacementRules` com raycast + bounds + regras especiais.
4. `AutoStart` + bonus por chamar onda cedo + `Runtime.timeScale` (pausa/velocidade) unificados.
5. Modelos procedurais e rigs por codigo (para nao depender de Blender/upload de assets).

---

## 2. Retro TD 1 e 2 — `retro_td_1.rbxl` e `retro_td_2.rbxl` (codebase "Teawork")

**Escala**: 593 scripts (snapshot 1) / 563 (snapshot 2). Mesmo jogo, dois lugares/snapshots:
`retro_td_1` tem `InGame` (Enemies/Towers/Units/Debris) e `Lobby`; `retro_td_2` tem `InGame`,
`Debris`, `Map`, `PlacementReview`, `PathArrows`, `BlackHole` e modelos rigados (enemy 64 parts,
tower 79 parts com `Weapon` + sub-modelo `Voidstar`). `StarterGui` vazio; UI e mundo sao
construidos por codigo/servicos.

### ItemDatabase + Services (arquitetura de dados)
- `Shared.Services.ItemDatabase`: auto-carrega ModuleScripts filhos; cada DB tem `Prefix`, `Items`,
  `GetItem(ItemID)`, `RegisterItem(item)`, `BulkSanatizeEntries(items)` chamado uma vez no Init.
  `GlobalID = Prefix .. ItemID` (ex.: `Tower:Voidstar`, `Enemy:...`).
- DBs: `Towers` (302 KB!), `Traits` (25 KB), `Enemies` (51 KB), `Units` (6 KB), `Maps` (17 KB),
  `Skins` (239 KB), `UnitSkins`, `Titles`, `SkinBundles`, `Missions`, `Campaigns`, `Achievements`,
  `PathTowers`, `TieredTowers`.
- `BulkSanatizeEntries` (server-only) padroniza modelos: encontra `HumanoidRootPart`, poe
  `Humanoid.EvaluateStateMachine=false`, `DisplayDistanceType=None`, `CollisionGroup="Enemies"` ou
  `"Units"`, `Anchored = (part == PrimaryPart)`, clona `ObjectValue` de `Animations` para `Animation[]`
  e cria `Animator` se faltar. (**Muito util**: somos nos que mandamos no modelo, entao garanta
  PrimaryPart/HumanoidRootPart e collision groups.)
- `Shared.Services.TowerSharedService`: `GetTowerStats(TowerID, Upgrade, Boosts, TraitID)` aplica:
  tabela de upgrade -> modificadores de `Trait` (`Modifiers = {[stat] = {Override | Multiply | Add | Round}}`,
  inclusive dentro de `Abilities`; `Price` arredonda) -> boosts (multiplicadores com regra "max"/"min"
  por stat, ex.: `CritChance`, `Damage`, `Cooldown`, `MaxRadius`); helpers `ResolveModifier`,
  `ApplyTrait`, `GetBoostMultipliers`.
- `Enemies`: `Health` pode ser por dificuldade (`Health = {Insane = 300}`), `KillReward`,
  `Speed`, `CanBeStunned`, `DamageDefenses = {AOE = 0.5}`, `DefaultMutations`, `BodyType`.
- `Units`: aliados que tambem lutam (Tormentado, Carro, Jeep, Limo, Tank), com `TargetTags`,
  `RangedTargetTags` e `Upgrades` (Health/Speed/Cooldown/Damage...); inimigos com
  `CanReanimate` geram variantes `Reanimated_<id>` automaticamente.

### Modelos e mapas (retro_td_2)
- Rig padrao R6-like: `Humanoid`, `HumanoidRootPart` (transparente), `Torso`, `Left/Right Arm/Leg`,
  `Head`, `BodyColors`, pasta `Animations`, `Model Weapon` (escondido/visivel por animacao) e
  sub-modelos especificos (ex.: `Voidstar`). `Humanoid` tambem e usado como "torre": torre e um
  personagem parado com `Weapon`.
- `Workspace` do jogo: `InGame/{Enemies,Towers,Units,Tutorial}`, `Debris/Billboards`, `Map/Map`
  (`TowerBarriers`, `PlacementAreas` como Models por altura, `NoPlacementArea (OutOfBounds)`),
  `ActiveEvents`, `PathArrows`. Bases como `CommanderBase` / `TrolleyBase` (Payload) com
  `DisplayName` e tag `BaseModel`.
- `Observers.WaveActive`: quando `ReplicatedStorage.RoundInfo` attr `WaveActive == false`, cria
  `PathArrows` no workspace: clona arrow a cada 0.5s nos paths (`PathService:GetPaths()`), move com
  `BezierPath:CalculateUniformCFrame(dist / PathLength)` a ~15 studs/s no `RunService.PreRender` e
  destroi ao chegar no fim. Paths tem `BezierPath.PathLength`; paths numerados ganham shift de cor
  HSV (+60° por numero).
- `EnemyController`: modelos de inimigo com Health/UID em Attributes; `InitEnemyStateMachine`,
  `InterpolateEnemy` (replica posicao por distancia no BezierPath), `DamageHighlight` (tween em
  attributes `DamageHighlight`), `EnemyStunEffects`, `EnemyDestroying` signal.
- `TowerModelPreview`: cada torre pode ter um ModuleScript `ModelPreview` dentro do model asset
  (ServerStorage.Assets.TowerModels[TowerID]) que recebe `(towerModel, instance, data)` e monta o
  preview/aparência (skins). Chamado com `pcall` e `warn` em falha.

### UI (ver tambem `references/gui-patterns.md`)
- `GuiService` gerencia telas como modulos com `Start(ui)`, `OnShow`, `OnHide`, `VisibleGroup`
  (`BaseGui`); `Show()` esconde as outras telas do mesmo grupo.
- `UnitManager`: painel de torres com `TowerButton` (icone, `UIGradient`/`UIStroke` pela raridade,
  `TowerLevel` "Lvl n/max", `Trait` via `TowerStacks.StyleTraitFrame`), `ButtonRow` com
  `Upgrade` (texto `$preço` ou "Max Level", `State` `ActiveBlue`/`Inactive`), `TowerAction`
  (habilidade ativa com cooldown e icone) e `Sell`.
- `TowerStacks`: agrupa torres por `TowerID + TraitID` (contagem e `GUIDs`), formata labels de
  trait com `UIGradient` (gradiente da trait), icone, `Glow` e tooltip `InfoHover`
  (`SetAttribute("InfoString", desc)`).
- `TowerStatDisplayFormat`: registro de TODAS as stats e habilidades para UI —
  `Display`, `LayoutOrder`, `BackgroundColor`, `Format` (`$%s`, `%sm`, `%ss`, `%s%%`, `x%s`);
  habilidades com `Icon`, `Color`, `ShowRadiusCircle`, `StatInfo`. Formatação de números via
  `Suffix.Comma` / `Suffix.FixDisplayFloat(v, 2)`.
- `RoundInfo` (HUD topo): barra de base com "ghost damage" (`HealthEffect` atras de `Health`,
  tween 0.25s, efeito delay 0.5s), posicionada em `GuiService.TopbarInset.Height`; `BossHealth`
  (por boss com `UID`, icone, gradiente de vida, remove em `EnemyDestroying`); `SkipWave` (votacao
  sim/nao com painel lateral deslizante); `RoundStats`/`RoundResult` (tela de resultado);
  `RoundState`, `RoundStatusInterface`.
- `TowerWarning` (lobby): avisa em RichText quando nenhuma torre equipada cabe no `StarterCash`.
- `RobuxShop`, `TraitStore` (rolagem de traits), `DataSync` (cache de dados do player + signals
  `GetKeyUpdateSignal("EquippedTowers")`).

### Configs importantes (`Shared.Modules.SharedConfig`)
`StarterCash = 400`, `DefaultGlobalPlacementLimit = 60`, `TowerSlots = 7`, `TimeScalePenalty =
0.75`, `WinMultipler = 0.35`, gamemodes com unlock por nivel (Campaign 0, Standard 3, Endless 10),
`SandboxConfig` (limites de spawn, 100 ondas, opcoes de skip/renda), `EnemyConfig` (HP max
u32, speed 0.1–20), `EndlessUpgrades` (SelfUpgrades por torre: +1 placement em tiers; TeamUpgrades:
+5 placement global em 5 tiers, +Base Health em 4 tiers, -3% enemy speed em 3 tiers).

### O que roubar
1. `ItemDatabase` + `BulkSanatizeEntries` para padronizar modelos (rig, collision groups, anims).
2. `TowerSharedService` com modificadores declarativos por trait (Override/Multiply/Add/Round).
3. `TowerStatDisplayFormat` + `Suffix` (registro unico de display/format de stats).
4. HUD com ghost damage, boss bar, votacao de skip e TopbarInset.
5. Upgrades de time em tiers (`GetTierPrice(tier)`) e botoes com estado por Attribute.
6. Path Bezier com setas animadas no chao durante a onda.

---

## 3. Fish TD e Fish TD Round — `fish_td.rbxl` / `fish_td_round.rbxl`

**Escala**: 1353 scripts; 197 scripts-chave extraidos (inclui ~80 modulos de inimigos).
Arquitetura avancada: **React-Lua** (`Modules.React`, `createElement`, hooks/contexts) + **ECS**
(`Packages.Jecs`, `Modules.Entities.ct` component types, `world`, `replicator`) + componentes
declarativos (`ClientModules.MainHud.Components.*`). Sem React/ECS no nosso TD, mas os padroes de
dados e componentes sao otimos referencia.

### Dados
- `Databases.Tower` = `TowerDB(LoadChildren({script}))`: cada ModuleScript em `Databases.Tower`
  e uma torre; `TowerDB` deriva `Types` (tags como `projectile`, `beam`, `splash`, `burn`, `aoe`,
  `booster`, `money`, `pierce`, `slow`, `stun`, `warp`, `aux`) varrendo `attack.attacks[].type` e
  `effects`; define defaults (`stats = {}`, `attack.attacks = {{type="instant", frame=0}}`,
  `onHit`, `Model = "Towers/<nome>/1"`).
- Torre (`Cannon`): `Description` (RichText com `<font color>`), `IndexDescription`, `limit`,
  `Order`, `Hidden`, `DisplayInStore`, `Thumbnail`, `Rarity` (Enum), `attack = {attacks={{source="Muzzle",
  type="projectile", frame=20, speed=60}}}`, `stats = { {range, damage, speed, cost, splash={...}}, ... }`
  — cada nivel e um item da array; `cost` no nivel 1 = preco de compra, nos outros = custo de
  upgrade; `speed` = ataques/segundo (a UI converte para cooldown `1/speed`).
  Torres especiais: `targetMode = {type="Radial"}` (GiantSquid com 10 ataques por frame 25..250),
  `warp = {in_frame=0, out_frame=1.25}` (ZombieMeg).
- `Databases.Enemies`: auto-load de descendentes ModuleScript + sons filhos (`v.Sounds`); cada
  inimigo e minusculo: `{Type="base", Health=800, WalkSpeed=2, LeakDamage=15, Name="Zombie Carp",
  Scale=0.4, Model="ZombieCarp"}`; boss: `IsFinalBoss = true`, `Health=10000`, `LeakDamage=1000`.
  Variantes (Deep-Ice, Hard, Mini, Eventos) sao outros modulos que herdam/ajustam.
- `Databases.Stats`: registro de stats para UI com `Name`, `Priority`, `Visible`, `Thumbnail`,
  `Color` (damage, cooldown, speed, range, maxHealth, money, boost...).
  `getTowerUIStats(tower, {from, to, unitStats, showCooldown})` retorna `{Id, Min, Max}` para cada
  stat visivel, aplicando buffs (`withBuffs` multiplica por `1 + sum`), multiplicando `damage` pelo
  numero de ataques e convertendo `speed` em `cooldown`; UI mostra `"min → max"`.
- `Databases.FeatureSettings.*`: `RoundSettings` (DefaultCameraZoom=20, WaveIntermission=30s,
  SkipWaveDelay=5, KillCashMultiplier=0.2, GameSpeeds `{1x, 2x, 3x com gamepass}`, mensagens de
  onda/inicio), `TowerSettings` (MaxLevel=60, 5 cores de evolucao, Shiny 4% +10% / Mega 1% +20%,
  DefaultSlots=5, HotbarViewportHeight/Radius, LevelExpCalculator e LevelScale), `TowerSellingSettings`
  (valores de venda por raridade: Common 20 ... Secret 1000, Shiny×2, Mega×3).
- Helpers de loader/`Constructors`: `TowerDB`, `Reward`, `RewardPool`; `MainDatabase.get(id)`.

### Modelos e mundo
- Workspace e um hub/lobby: `PlayArea/{ClassicMode,EndlessMode,ComingSoon}` com `Gamepads`
  (`Model` com attrs `Capacity`, `Mode`, `State` JSON `{occupants, mapIds}` e tag `Gamepad`),
  `Interiors/LighthouseBase`, `TowerPreviews`, `Paths`, `IslandBorder`, ilhas tematicas, `Boss` etc.
  `ClassicGamepad1..4` (55 parts) sao cabines com teclado de selecao; `MenuTrigger` usa ZonePlus
  para abrir menu ao entrar na zona (`attr menu="..."`).
- Pools de UI/assets em `Databases.UIAssets.*`: `TowerOverhead` (metricas in-world:
  `gui_width=18, y_offset=1, on_screen_scale=0.4, stroke_thickness=2, upgrade_green`,
  icones `priority/stats_container/main_container/upgrade_button/sell_button`),
  `RoundHudAssets` (icones mobs_alive, speed_button, heart, wave, cash, message_container,
  wave_sound), `TowerBackpackAssets`, `SurvivalMenuAssets`, `ToolTipAssets`, `LeftMenuAssets`.

### UI React-Lua (padroes que valem mesmo sem React)
- `MainHud` escolhe o HUD por estado: `AfkZone`, `RewardRevealHud`, `BannerHud` (FishingSpot),
  `GamepadHud` (Gamepad), `BuildHud` (building), `LobbyHud` (lobby), `RoundHud` (jogo).
- `RoundHud` compoe: `RoundInfoTop` (onda + boss bars de `IsFinalBoss` vivos + botoes de speed),
  `RoundInfoBottom` (stats com contadores suavizados `useSmooth` + efeito "+$N" subindo e sumindo
  em 1.5s), `Hotbar`, `TowerInfo` (painel da torre selecionada), `TowerStatListings`
  (`Min → Max` com icone), `SkipWave`, `MapVote`, `DifficultyVote`, `PauseScreen`, `GameOverScreen`,
  `KrakenRaidHud`, `InfiniteMenu`, `TutorialHud`.
- `Components.ScreenGui`: tema por device via `GuiService.ViewportDisplaySize` (Small=Mobile,
  Medium=Desktop, Large=Console), `Stylesheet` + `StyleLink`, `ResetOnSpawn=false`,
  `ZIndexBehavior=Sibling`; componentes base `Pane`, `Label`, `Image`, `Group`, `TextButton`,
  `WhiteButton`, `ScreenGui`, `TooltipTrigger`; tags de estilo tipo `"horizontal_list spacing_med"`.
- `TooltipTrigger`/`TowerToolTip`: tooltips posicionados com flip automatico de borda.
- `MenuTrigger` (mundo): abre/fecha menu por contexto ao entrar/sair da zona.
- Hooks uteis: `usePx` (escala px por viewport min), `useSmooth` (spring), `useAtom`,
  `useKeybind`, `useComponent`/`useQuery` (ECS -> UI).
- `RoundContext`: provider que expoe `towers`, `towerTotals`, `selected_entity`, `round_state`,
  `enemyTotal`, `setSpeed`, `toggle_priority`, `upgrade_tower`, `sell_tower`, `try_insert`,
  `toggle_placing`, `cancelPlacing` — ou seja, toda a API de jogo que a UI consome.
- `LoadingScreen` (ReplicatedFirst): Container CanvasGroup + Background com UIGradient + Studs +
  Shade + logo com Bounce + bolhas + Status; `DamageBillboard` para numeros de dano; NPC_UIS para
  dialogos.

### O que roubar
1. Schema de torre com `stats[]` por nivel (range/damage/speed/cost/splash) e `attack.attacks[]`
   com `frame` para sincronizar com a animacao; `TowerDB` deriva tags/types.
2. `Stats` registry + `getTowerUIStats` mostrando `"atual → proximo"` com buffs.
3. `RoundSettings`/`TowerSettings`/`TowerSellingSettings` como modulos de config separados.
4. `RoundInfoBottom`: numeros suavizados + efeito flutuante "+$N" quando entra dinheiro.
5. Tema por tamanho de tela (Mobile/Desktop/Console) e `usePx` para escalar HUD.
6. Skip wave com delay de 5s e votacao de mapa/dificuldade em multiplayer.

---

## 4. SpongeBob Defenders — `spongebob_defenders.rbxl`

**Escala**: 1000+ scripts so em `ReplicatedStorage.src` (inventario truncado em 1052 linhas; o script
`sb_count.lua` lista ~100 `Systems.*`: `Tower`, `Enemies`, `Levels`, `UI`, `Interface`, `Endless`,
`Matchmaking`, `Tutorial`, `Inventory`, `StatusEffect`, `Challenges`, `Cosmetics`, `Lobby`, ...).
`StarterGui` vazio: **HUD 100% em codigo**. A maioria dos scripts e cliente/replicado; cada sistema
tem `Slice` (estado), `Toolkit` (regras puras), `Controller`/`Root` (cliente) e `Net`.

### Stack e organizacao
- `require` customizado: `require = require(ReplicatedStorage.src.Import)(script)` com aliases
  (`@TowerToolkit`, `@Enemies/...`, `@Packages/Setti`, `@Shared/Assets/IconIds`);
  `src.Import` resolve por nome de modulo em qualquer pasta do projeto.
- Pacotes: `Fusion`, `Conch`/`Conch-UI`, `Reel`, `TableManager`/`TableReplicator`, `QuickZone`,
  `Lync` (rede), `Setti` (registro de configs com bind/observe), `RemoteComponent`, `NetWire`,
  `TopbarPlus`, `Sleitnick Input`, `UI Labs`, `Vide` (signals reativos), `Charm` (atoms/efeitos),
  `Janitor`, `Ripple`, `Ledger`, `Mock`, `RequireOnRails`, `RailUtil`.
- Configs como modulos: `TowerData/<Tower>.lua`, `EnemyData/<Enemy>.lua`, `LevelData/<Map>/<Map><N>.lua`;
  o agregador (`TowerData`, `EnemyData`) faz `for d in script:QueryDescendants("ModuleScript")`
  `tbl[d.Name] = require(d)` e `Setti.Configs:BindEach("Units", tbl)`; `EnemyData` usa
  `Configs:Observe("Enemies", cb)` para criar configs novas em runtime.

### Dados de torre (`TowerData/*` 3–8 KB cada)
- 13 torres (`TowerEnums.Towers`): SpongeBob, Patrick, Squidward, Sandy, Gary, MrKrabs, Pearl,
  Plankton, Resident, KingNeptune, Richard, Karen, Larry. `TowerEnums` define enums ricos:
  `TowerTypes` (Damage/Control/Support/Economy), `Behaviors` (Attack, Resource, Aura, Buff, Summon,
  Trap, Crowd), `Stats` (Damage, AttackSpeed, Range, Discount), `TrapTypes` (Spike, LandMine,
  BearTrap), `AttackTypes` (Single, AOE, Line, Splash, Cone, Explosion, Pierce), `Targeting`
  (First/Last/Strongest/Closest/Flying), `HitKinds` (Ground/Flying), `Proficiencies`
  (Ground/Flying/Armor/Groups/Heavy/Fast/Boss), `Gears` (10), `Abilities` (25), `Supers` (26),
  `LoadoutSlots` (Skin, GearSlot1, GearSlot2, Ability, Super), e **enums de resultado** de cada
  Remote (`PlacementResults`, `LevelUpResults`, `BuyResults`, `SetHotbarResults`, `UpgradeResults`...
  todos com `Success`, `Pending`, `Busy`, `RateLimited`, erro especifico).
- Modulo de torre: `{Order, ReferenceName, Skins = {Default = {ModelName, HotbarFraming = {Top,
  Share, Across}, HeadshotFraming = {...}, PortraitReach = {Top, Bottom, Left, Right}, Animations}},
  Animations = {Idle, Walk, Summon, Attack1, Attack2, Super1, Super2} cada `{Sequence = "NomeAnim",
  Channel = ActionChannel|LocomotionChannel, Priority = Enum.AnimationPriority.Action4, Looped}`,
  Behaviors = {[Behaviors.Attack] = {Damage, Range, Cooldown, Types, HitsFlying, PowerAttack},
  [Behaviors.Trap] = {...}, [Behaviors.Buff] = {Stats, Modes, Range}, [Behaviors.Resource] =
  {Amount, Currency, Interval, Trigger}, [Behaviors.Summon]= {...}, [Behaviors.Aura]= {...}},
  Upgrades = {[nivel] = {Behaviors = {...}}}, PowerLevels = {[n] = {Add = {Behaviors = {...}}}}}`.

### `TowerToolkit` (27 KB, fonte unica de leitura)
- `getBehavior(tower, behavior, level, powerLevel)`: `deepMerge(base.Behaviors, Upgrades[1..level]
  .Behaviors)` + `deepAdd(..., PowerLevels[<=power].Add.Behaviors)` com cache por torre
  (`Levels`/`Powered`). `deepMerge`/`deepAdd` congelam (`table.freeze`) e copiam tabelas.
- `getHitKinds`, `getPlacementLimit` (+ `PowerLevels[].Add.Placement.MaxPlacements`),
  `getPlacementCost`, `getSellRefund(paid) = paid * SellRefundShare (0.25)`,
  `getTowerTypeData`/`getAttackTypeData`/`getTrapData`/`getHitKindData`.
- **Modelos por chave**: `ModelStreamToolkit:MakeKey(ReferenceName, ModelName)` +
  `Has/Find/Await/Observe/Placeholder(Enum Kinds.Tower)`; `getVisualModel` cai no
  `ReplicatedStorage.Global.Assets.Templates.DEFAULT_TOWER` com aviso; `isHeldBack` le
  `UnreleasedTowers = {Karen = "2026-12-23T15:30:00Z", Larry = false}` e `InDevelopment`/`Hidden`
  (flags viram um `FlagsKey` de string e disparam re-render).
- **Framing por skin**: `HotbarFraming/HeadshotFraming = {Top, Share, Angle, Pitch, Across, Depth}`
  + `PortraitReach = {Top, Bottom, Left, Right}` -> `layerFraming(...)` devolve `{HeadshotTop,
  HeadshotShare, Angle, Pitch, Across, Reach}` para o ViewportFrame de retrato/icone encaixar o
  modelo perfeitamente em cada skin.
- `anchorVisual(model)` e `prepareDisplayModel(model, primaryPart)`: clona para preview/viewport —
  `CanCollide/CanQuery/CanTouch/AudioCanCollide = false`, `Massless = true`, destroi
  `BaseScript` dentro do modelo, desliga `Humanoid` (`EvaluateStateMachine = false`,
  `DisplayDistanceType = None`, `HealthDisplayType = AlwaysOff`, `RequiresNeck = false`), percorre
  grafos de `JointInstance`/`WeldConstraint`/`Constraint` (por Attachments) e recria
  `WeldConstraint` da `PrimaryPart` para todo o resto (copia o modelo sem quebrar o rig).

### Stats derivadas (`TowerStatToolkit`, `TowerSheetToolkit`)
- `getAttackStats(tower, level, bonuses, gears, powerLevel, ability)` -> `{Cycle, AttackRate,
  WindUp, HitsPerAttack, TypeCount, Damage, DamagePerAttack, DPS, Range}`; `Cycle` integra o
  comprimento da animacao (`TowerAnimationToolkit.getAttackTiming` -> `Length`, `HitTimes`) e a
  `PowerAttack.Every` (ataque especial a cada N ataques). `Damage` = base × `PowerLevel damageScale`
  × (bonus de gear + upgrades + habilidade + 1); `Range` = base × scales encadeadas.
- `getTrapStats` (Damage, Cycle, Range, MaxTraps), `getEffectStats` (`Slow` -> `-X%`, `StunTime`,
  `ExtraCash`), `formatStat` (corta zeros: `formatStat(12.50, 1) = "12.5"`), `formatEffectStat`.
- `TowerSheetToolkit.GetHeroStats(tower, player, towerName, powerLevel, level)` devolve as linhas
  prontas para a UI: `{Kind, Label, Value, Amount}` com `Label` uppercase (`ATTACK`, `SPEED`,
  `RANGE`, `TRAPS`, `SLOW`, `EXTRA CASH`, `STUN TIME`, `RANGE BUFF`, `ATTACK BUFF`, `SPEED BUFF`,
  `DISCOUNT`, `INCOME`, `EVERY`), no maximo `MaxHeroStats = 4` linhas; `GetDeployStat` (`COST` ou
  `FREE`), `GetSlots` (Gear 1/2, Ability, Super, Skin com `Unlocked`/`UnlockLevel`/`Icon`),
  `GetStatDescription`.
- **PowerLevel por torre** (`PowerLevelToolkit`): `MaxLevel`, `Levels[].DamageScale/StatScale`,
  `StatPerLevel`, `Costs` por nivel (`{PowerPearls, Doubloons}`), `UnlockLevels` para `GearSlot1`,
  `GearSlot2`, `Ability`, `Super`; `getDamageScale`, `getRangeScale`, `getSteps`, `canAffordNextLevel`.
- Gears/buffs/abilities/supers proficiencia em toolkits proprios (`TowerGearToolkit`: 2 slots,
  `getActiveGears` filtra por slot/nivel desbloqueado, `getConstantBonuses`, `getRangeScale`,
  `getStatusDurationScale`; `TowerBuffToolkit`: `Modes` com `Unlock`, `SwitchCooldown`,
  `getModeValue` interpola entre niveis, `getRadius`, `MaxDiscount = 0.9`; `TowerProficiencyToolkit`:
  Strong/Weak por tag de inimigo).

### Inimigos (`EnemyData/*`, `EnemyAssetToolkit`)
```lua
return {
    ReferenceName = "Pufferfish", DisplayName = "Pufferfish", Order = 2,
    BaseDamage = 15, MaxHealth = 150, MovementSpeed = 6,          -- BaseDamage = dano no vazamento
    Skins = {Default = {Models = {"Pufferfish1"}}},
    SpawnShields = {Bubble = 50},
    KillRewards = {{Type = "Currency", SubType = "Cash", Amount = 15}},
    StatusEffects = {
        {Effect = "Slow", Multiplier = 0.6, Duration = 3, ApplyInterval = 4, ApplyChance = 0.5, Range = 10},
        {Effect = "Stun", Duration = 1, ApplyInterval = 8, ApplyChance = 0.25, Range = 8},
    },
    OtherEffects = {
        Explosion = {Radius = 12, Effects = {{Effect = "Stun", Duration = 2}, {Effect = "Slow", Multiplier = 0.5, Duration = 4}}},
        SpeedBurst = {Interval = 4, Duration = 1.5, Multiplier = 2.5},
    },
}
```
`EnemyAssetToolkit` agrupa clips por `Group` (`Walk/Run`, `Death`, `Spawn` com marcador `Land`,
`Hit`, `Defeat`), skins de look `"Base*Frozen"`, modelos via `ModelStreamToolkit` (`Kinds.Enemy`).

### Fases, endless, matchmaking
- `LevelData/<Map>/<Map><Chapter>.lua`: `{ReferenceName, Order, Map, Chapter}` (ConchStreet1) ou
  `ChapterPlaceholderToolkit:Build({Map="ChumBucket", MapName="Chum Bucket", Chapter=1, Order=61})`.
- `Challenges.ChallengeMapData`/`ChallengeWaveSetData`: coletam `WaveSets` e registram configs
  `Waves.<nome>`; `EndlessToolkit`, `MatchmakingToolkit`, `TutorialToolkit`, `FirstDefenderToolkit`
  (primeira partida) e `Miscellaneous` (modificadores) seguem o mesmo formato Slice/Toolkit.

### UI (Vide + SBDTheme; ver `references/gui-patterns.md`)
- `Systems.UI.Util.SBDTheme` (17.7 KB): paleta fechada (`Ink #0b0e30`, `Navy #000540`, `Glass
  #080940`, `Rim #9caaf6`, `Selected #00e1f5`, `Accent #ebff00`, `Bad #ff4a4a`...), transparencias
  por tipo, cantos (`Panel=24, Tile=26, Button=18, Row=14`), strokes (`Panel=5, Selected=6`),
  **gradientes de texto** (`sheen(a,b)`), botoes nomeados (`Green/Cyan/Gold/Red/Purple/Magenta/
  Pearl/Grey/Slate/Steel/Dim/Navy` cada um `{Fill = ColorSequence, Stroke}`), `Panel = {Corner 37,
  Fill #000540→#0048b4, Rim #7c99ee}`, estados `Upgrade = {Ready/Short/Max/Locked}` com cor do
  botao + gradiente da bandeja, `CanvasSize = 2036x1146` e `CompactCanvasSize = 1697x955`.
- `Systems.UI.Util.Px`: **escala responsiva** — `px(n)` converte px de design para a tela atual
  (raiz em passos `{0.5, 0.6, 1, 1.25, 1.5, 1.75, 2, 3}` via `modifyScale(viewportY^0.5)`);
  `usePx` le `Camera.ViewportSize`; `fit(w,h,pad,mode)`/`fitRatio`/`fitScreen`/`hud` devolvem escala
  para caber uma resolucao de design descontando `CoreUISafeInsets`/`TopbarInset` (le `GuiService.
  TopbarInset` e mede dois `ScreenGui` de probe: `ScreenInsets.None` e `CoreUISafeInsets`).
- `HudBottomRow`: mede/empilha faixas do HUD (`setLaneTop("HudBottomRow", y)`), considera
  `TouchScale` e overlays para nada encostar na hotbar; `UseTopBarInset` e um hook que devolve
  `source(GuiService.TopbarInset)` atualizado.
- `GuiViewManager`: `RegisterView(container, {Name, Visible, VisiblePredicate, Group, Data})`,
  `SetView`, `GetView`, `ObserveView`, `IsAmbientVisible` — cada tela/zona sobe/desce por estado
  reativo (`Visible` atom) em grupos; `NoView = "__NO_VIEW__"`.
- `GenericComponents.UI`: `StatChip` (auto-ajusta fonte medindo a largura do texto: `UseTextWidth`
  + reduz `fontSize` ate caber; usa `TextGroup` p/ sincronizar varias copias), `TowerStatRow`
  (tabelas de layout congeladas `Large = 278x86` / `Compact = 152x42` com Tile, Glyph, Label, Value,
  Badge; `spinnable()` cria gradiente giratorio multiplicando o keypoint 1), `HudSlantButton`,
  `GenericProgressBar`, `BaseMenu`, `TowerTraitCircles`, `RarityElements`.
- `Interface.UI.HudCurrencyRow`: pills de moeda com `Rim`/`Sheen` por moeda (`PowerPearls` roxo,
  `Doubloons` dourado, `Imagination` branco, `Gems` verde), `formatAmount`, tooltip de recompensa.
- `HudSlantButton`, `Tooltip`, `Previews`, `Tutorial`, `Announcement`, `Cutscene`, `Transition`
  completam o HUD; `Components.MenuZone_ClientComponent` + `Systems.Lobby.Zones`: partes com tag
  `MenuZone` e attrs `View/Title/Description/Ring` viram anel no chao e chamam
  `GuiViewManager:SetView(View)` ao entrar (QuickZone).

### O que roubar
1. `TowerToolkit.getBehavior` (deepMerge/deepAdd de Behaviors por nivel/power level) — dados
   declarativos que a UI so le.
2. `TowerSheetToolkit.GetHeroStats` devolvendo linhas `{Kind, Label, Value, Amount}` prontas.
3. Enums de resultado com `Pending/Busy/RateLimited` em todo Remote (cliente trata sem erro).
4. `SBDTheme` como tabela unica de cores/gradientes/botoes/estados + `Px` para escala responsiva.
5. `prepareDisplayModel` para clonar rigs em ViewportFrame sem quebrar juntas.
6. `GuiViewManager` + `MenuZone` para menus por zona no lobby.

---

## 5. Reverse TD — `reverse_td.rbxl`

**Escala**: 171 scripts; `StarterGui` real (`Loadouts`, `MainGui`, `Centering`, `TeleportBack`,
`SkillTree`, `Settings`) com `gui_tree.txt` de 75 KB. Os scripts de cliente em
`StarterPlayer.StarterPlayerScripts.ClientModules.*` manipulam essa GUI pronta + clonam templates.

### `UnitStats` (38 KB, 1356 linhas) — tabela de unidades + tempo de animacao
```lua
-- {[Nome] = {...}}  (Rarity 1..6 + evolucoes Rarity 7 via EvolvedFrom)
Barb = {
    Damage = 10, AtkCd = 1.1, Movespeed = 9, Range = 4, SpawnCd = 2,
    Health = 30, EnergyCost = 2, Shield = 0,
    AttackAnimDelay = 0.4, AfterAttackAnimDelay = 0.4, LungeDelay = 0.1,
    Rarity = 1, AttackType = "Normal", Origin = "Grassland",
    Infos = {...},
    SpecialEffects = {["Push back units"] = {Chance = 100, Range = 4, Power = 5, Cooldown = 0.5,
        ApplyEffect = {Name = "Dazed", Duration = 1}}},
    OnDeathEffects = {...}, StartWithEffects = {...}, OnTowerPassEffects = {...}, AOEEffects = {...},
    EvolvedFrom = "Arrow",
}
```
- 28 bases + evolucoes: Arrow, Tornado, Barb, Archer, Rocky, Knight, RockGolem, EssenceCultist,
  Mummy, Boulder, Pharaoh's Curse, Monolith, Sun Priest, Eye Of The Dune, Snowy, Frost Spike,
  Cryogen, Aegis Of Frost, Winter's Edge, Snowy Squad, Rotling, Ghosty, Plague Bringer,
  Necromancer, Reaper, Grave Digger, Spirit Of Hope/Rebirth, Sproutling...
- `UnitStats.GetStats(name)` / `GetAllStats()`. `UnitStatsModifiers` ao lado.
- **Marker keyframes**: no servidor, `KeyframeSequenceProvider:GetKeyframeSequenceAsync(animId)`
  (com 3 tentativas e espera) le `GetKeyframes()` e guarda `AnimKeyTimes[anim][marker] = Time` para
  keyframes com nome minusculo (`hit`, `end`, `jump`); `AttackAnimDelay = hit+0.1`,
  `AfterAttackAnimDelay = end - AttackAnimDelay`, `LungeDelay = jump`, `HitTimes` para multi-hit.
  Fallback 0.4/0.4. (Ver `references/game-systems.md` §5.)

### `BalanceRules` (36 KB) — regras de balanceamento
- `Config`: `DifficultiesPerMap = 4`, `MapOrder = {"Grassland","Sands Of Eternity","Shiverpeak",
  "Undead Fields"}`, `Levels = {MaxLvl = 10, StepCost = {1,1,1,1,2,3,4,6,8}, RarityCostMult,
  UnlockAtPreviousRarityLvl = 2, StarterUnits = {Barb = 1}}`, `Energy`, `Power` (expoentes, Base
  DPS/Health/Movespeed/Range/SpawnCd, `BossMult = 4`, `LegendaryMult`, `NextMapMult = 1.2`),
  `UnitRoles` (`HealthBias`, `MaxHits`, `Targets`, `NoDamage`, `IgnoreMoveAndRange`),
  `UnitTags` (Spam/Tank/Damage/Shield/Heal/Energy e pesos por unidade), `Builds = {Spam, Tank,
  Shield, Damage, Crit, Frontline}` (cada `{Weight, CostPenalty, TagWeights, MinTags,
  SkipEnergyKeys, KeyUpgrades = {{Name, Lvl, MinSP}}, UpgradeWeights}`), `Runes`, `SkillTree`
  (pesos + `PriorityUpgrades`).
- Funcoes: `GetMapIndex`, `GetStepCost`, `GetUnitLvl`, `GetUnlockProgress`, `GetMapUnits`,
  `GetMapSpecialUnits`, `GetRequirements`, `CountUpgrades`, `GetPlayerLvl`, `GetRecommendedLvl`,
  `GetTargetPower`, `GetUnitPower`, `GetPowerParts`, `SolveDamageAndHealth` (inverte a formula de
  poder para achar Damage/Health alvo), `PrintPowerReport`, `RollSkillTree`, `DescribeRequirements`.
  Formulas em `references/game-systems.md` §6.

### GUI (StarterGui pronta + scripts que populam)
- `Loadouts`: `Frame MainFrame` (0.84x0.80 com `UIAspectRatioConstraint`), `Cards` (`Card1` com
  `UIScale ActiveScale`, `UIGradient`, 3 `UIStroke`, `UICorner`, `UIShadow ActiveGlow`), slots
  `Unit1..4`, `Rune3`, cada um `EmptySlot/NameText/LvlText/LockImg` + `ClickArea` cobrindo o cartao
  (ZIndex 20).
- `ClientModules.Gui.Units` (15 KB): monta os cartoes dinamicamente a partir de
  `ReplicatedStorage.Gui.UnitProfiles` (Frame por unidade) com `UnitDescFrame.CloneUnitProfile(name)`
  + `BuildCard(name, parent)`; posicoes vindas de Attributes de `Gui/UnitProfileParts/Inventory`
  (`CardSize`, `MainFramePosition`, `MainFrameAnchor`), clona `LvlBar` e `UnitButton` e adiciona
  icone de energia/boss (`AddEnergyOrBossIcon`); painel de descricao com `UpgradeFrame/EquipFrame`;
  fluxo de **evoluir** (itens `Evo`, tag rainbow `EvoRainbow`, custos em `CostRow`) e textos de
  falha (`UpgradeFailTexts`: `MaxLvl`, `Copies`, `Gold`, `Both`).
- `UnitDescFrame` (30 KB): `LvlBarColors` por estado (`Upgradeable` verde, `NotUpgradeable` azul,
  `Max` laranja/amarelo, `Evo` roxo) aplicadas como `UIStroke`+barra; `Window` com `DescType =
  "UnitWindow"`, `HiddenY = -0.6 -> 0`, `OpenTime = 0.4`, `CloseTime = 0.25`, `CloseKeys =
  {ButtonB}`, `HideInMain = {UpgradeFrame, EquipFrame, LeftLockedFrame, RightLockedFrame}`; abre
  com som `Hover/Open/Close`; `ApplyStarRarity(profileFrame, unitName)` troca o icone de raridade
  pelo `Gui.StarRarities[stats.Rarity]`.
- `EquipSlotsLocal`: cria `EquipGlow` com 3 `UIStroke` em camadas (Extra 0/4/6, Thickness 2/1/1) que
  pulsam entre `Min/Max` transparencia (tween alternado) + texto/gradiente "Equip" -> "Unequip";
  `ToSlotSpace` converte posicao entre espacos de UI.
- `LvlAndGoldAndSP`: `RemoteFunction GetPlayerLvlInfo/GetGoldInfo/GetSPInfo` com **retry loop**
  `repeat success,res = pcall(InvokeServer); task.wait(0.5) until ok`; `ExpBar.Size = UDim2.new(exp
  /250, 0, 1, 0)`; gold usa contador de corrida (`u84`) e ignora resposta se
  `LocalPlayer:GetAttribute("OwnCratesOpening")` ativo; `MikoModule.FormatNumber`.
- `UpgradeSceneModule` / `UnitFollowersLocal`: cena 3D de upgrade e seguidores no lobby;
  `MobileGuiScaleLocal` ajusta escala em telas pequenas; `GuideOrbsLocal` orbes-guia.

### Workspace
- `Lobby/MainIsland`: `RockWall`, `Spawns`, `FloatingRocks`, `Bridges` (Model `Bridge` 47 parts
  cada), `Trees` (`treeV2`, `small-tree`), `Bushes`, `Grass` (11 parts), `Flowers`, `SmallRocks`.
- `CatchPlayersParts` (`CatchPlayersPart` transparente com attr `CatchBound = true` formando uma
  caixa em volta do mapa para pegar jogadores caindo e reposicionar — truque simples contra queda
  no vazio).

### O que roubar
1. `UnitStats` como tabela unica de stats + `UnitStatsModifiers`; efeitos declarativos.
2. Marker keyframes para tempos de ataque exatos.
3. `BalanceRules` (Power, Builds, SolveDamageAndHealth) para balancear arquetipos diferentes.
4. `CloneUnitProfile` + `BuildCard` + `ApplyStarRarity`: templates no ReplicatedStorage, script so
   clona e preenche.
5. `EquipGlow` em camadas e `LvlBarColors` por estado.
6. Retry loop de `RemoteFunction` + guarda de corrida (`OwnCratesOpening`).
7. `CatchPlayersPart` para nao cair do mapa.

---

## 6. Padroes que se repetem nos 7 jogos

| Tema | Onde aparece | Padrao comum |
|---|---|---|
| Dados de torre | Dragon, Retro, Fish, SpongeBob, Reverse | 1 modulo por torre (ou 1 tabela) com stats base + upgrades/niveis; UI so le funcoes de "Toolkit/Service" |
| Stats derivadas | Retro (`GetTowerStats`), Fish (`getTowerUIStats`), SpongeBob (`getAttackStats`, `GetHeroStats`), Reverse (`UnitStatsModifiers`) | funcao unica aplica nivel + traits/gears/buffs e devolve `min -> max` / linhas rotuladas |
| Resultado de acoes | SpongeBob (`*Results` enums com Pending/Busy/RateLimited) | servidor devolve string de resultado; UI trata cada caso |
| HUD numerico | Dragon (`countTo`), Fish (`useSmooth` + `+$N`), Retro (`HealthEffect` ghost), SpongeBob (`StatChip` auto-fit, `Px`), Reverse (`ExpBar`) | contadores suavizados, ghost damage, texto auto-ajustado, escala por viewport |
| Escala/ancoragem | Retro (`TopbarInset`), SpongeBob (`Px` + `UseTopBarInset` + `HudBottomRow`), Fish (`usePx`, ScreenGui por device) | medir inset/safe area e escalar HUD a partir de resolucao de design |
| Menus | Dragon/Retro/SpongeBob (tudo por codigo), Reverse (StarterGui pronta + clone), Fish (React) | telas por modulo com Show/Hide por grupo; estado em atoms/attributes |
| Posicionamento | Dragon (`PlacementRules`), Retro (`PlacementAreas`/`TowerBarriers`/`NoPlacementArea`), SpongeBob (`PlacementResults`), Fish (`Placement` nos pads) | validar por raycast + areas permitidas + limite de torres; resultado sempre um enum |
| Modelos | Dragon (StudBuilder/DragonRig), Retro (R6 + HumanoidRootPart), SpongeBob (`prepareDisplayModel`, ModelStream), Fish (R15 + UIAssets) | rig com RootPart/PrimaryPart, anchoring, clone para preview, animacoes por nome/clip |
| Lobby/mundo | Dragon (`PlayPad`), Retro (bases tag), Fish (Gamepads/MapVote), SpongeBob (MenuZone/QueuePads), Reverse (MainIsland) | interativos por Attributes + CollectionService tags, menus por zona, teleport/queue por pad |
| Seguranca | todos | nada confia no cliente; referencias nao tem servidor entao o nosso `TD_Server.lua` e a autoridade |

**Como usar os arquivos extraidos**: `TowerDefense/refs/<jogo>/scripts/*.lua` (nomes truncados aos
ultimos 120 chars do `GetFullName`) para consultar implementacoes reais; `inventory.txt`/`gui_tree.
txt`/`ws_tree.txt` para achar caminhos; `refs_pick.mjs` para extrair mais scripts de um `.rbxl` em
`AppData/Local/Temp/opencode/refs`.
