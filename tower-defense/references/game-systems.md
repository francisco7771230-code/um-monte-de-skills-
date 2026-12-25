# Sistemas de Tower Defense — padroes extraidos dos 7 jogos

Complementa `references/balancing.md` (matematica de curvas/economia) com as **estruturas de
codigo** que os jogos estudados usam e que voce pode copiar/adaptar. O nosso jogo pronto esta em
`assets/roblox-td-essential/` (`TD_Config.lua`, `TD_Server.lua`, `TD_Client.lua`,
`BuildGame.template.lua`).

---

## 1. Schema de torre (unidade) por dados

Quatro sabores encontrados; todos funcionam, escolha pelo tamanho do jogo:

### A. Config unica (Dragon TD)
`Shared.GameConfig` e um modulo gigante com tabelas `DRAGONS`, `ENEMIES`, `MAPS`, `SUMMON`,
`DIFFICULTIES`. Bom ate ~50 torres; acima disso vira arquivo de 350 KB dificil de mergear.

### B. Um ModuleScript por torre + construtor (Fish TD)
`Databases/Tower/<Nome>` e `Databases.Tower` agrega com `TowerDB(LoadChildren)`:

```lua
-- Databases/Tower/Cannon.lua (adaptado, ASCII)
return {
    Name = "Cannon",
    Description = "Canhao que dispara balas pesadas com splash.",
    Rarity = "Uncommon",
    limit = 5,                      -- maximo de copias na mochila/loadout
    Order = 185, Hidden = false,
    attack = {                      -- ataques com frame sincronizado a animacao
        attacks = { {source = "Muzzle", type = "projectile", frame = 20, speed = 60} },
    },
    stats = {                       -- 1 item por nivel; cost do [1] = preco de compra
        {range = 18, damage = 15, speed = 6, cost = 650, splash = {range = 8, damage = 6}},
        {range = 19, damage = 37, speed = 6, cost = 400, splash = {range = 8, damage = 13}},
        -- ...
    },
}
```
`TowerDB` normaliza defaults (`stats={}`, `attack.attacks={{type="instant",frame=0}}`,
`onHit`, `Model = "Towers/<nome>/1"`) e deriva tags (`Types`) varrendo `attack.attacks[].type`,
`effects` e `stats[].effects`: `projectile, beam, splash, burn, aoe, booster, money, pierce, slow,
stun, warp, aux` (cada uma com `Name` + `Color` em `Databases.TowerTypes`, usadas como badges e
filtros na UI). `speed` = ataques por segundo; a UI converte para cooldown `1/speed`.

### C. ItemDatabase com Prefix/GetItem/GlobalID (Retro TD)
`ItemDatabase` auto-carrega ModuleScripts filhos; cada DB tem `Prefix`, `Items`,
`GetItem(ItemID)`, `RegisterItem`, `BulkSanatizeEntries(items)`. `GlobalID = Prefix .. ItemID`.
`TowerSharedService:GetTowerStats(TowerID, Upgrade, Boosts, TraitID)` e a fonte unica de stats
finais (upgrade base + trais + boosts). Use quando ha **muitos** sistemas de itens (torres,
traits, skins, inimigos, mapas, missoes...).

### D. Tabela de stats unica + papéis (Reverse TD)
`Modules.UnitStats` = `{[nomeDoBicho] = {Damage, AtkCd, Movespeed, Range, SpawnCd, Health,
EnergyCost, Shield, AttackAnimDelay, LungeDelay, Rarity, AttackType, Origin, Infos,
SpecialEffects, OnDeathEffects, StartWithEffects, OnTowerPassEffects, AOEEffects}}`.
`GetStats(name)` / `GetAllStats()`. Efeitos sao dicionarios declarativos (ex.:
`SpecialEffects = {["Push back units"] = {Chance=100, Range=4, Power=5, Cooldown=0.5,
ApplyEffect={Name="Dazed", Duration=1}}}`). `BalanceRules` le esse schema para calcular poder.

**Minimo para o nosso TD (o que ja fazemos em `TD_Config.lua`)**: cada torre precisa de `id`,
`nome`, `papel`, `custo`, `dano`, `intervalo`, `alcance`, `alvo` (terrestre/aereo), `upgrades`
(array de niveis com custo+delta) e `modelo`/`cor`. Cada inimigo: `id`, `hp`, `velocidade`,
`bounty`, `vazamento` (dano a vida), `armadura`, `voador`, `boss`, `tags`.

---

## 2. Modificadores, traits e buffs

### Modificadores declarativos (Retro TD `TowerSharedService`)
Trait/upgrade carrega `Modifiers = {[stat] = {Override | Multiply | Add | Round}}`:
```lua
local function ResolveModifier(valor, mod)
    if mod.Override ~= nil then return mod.Override end
    if mod.Round then return math.round(valor * (mod.Multiply or 1)) + (mod.Add or 0) end
    return valor * (mod.Multiply or 1) + (mod.Add or 0)
end
```
Aplica em stats numericas e tambem dentro de `Abilities[].stats`; `Price` e arredondado por
ultimo. Ordem: stats base do nivel -> cada trait -> boosts de aliados/equipe.

### Boost por equipe com regras min/max
`GetBoostMultipliers` combina varios boosts: para cada stat, `max` (ou `min` se `Cooldown`) entre
os boosts ativos, agrupando tambem os efeitos por origem. Boa forma de fazer sinergia/suporte sem
empilhar multiplicadores infinitos.

### Buffs aditivos (Fish TD `withBuffs`)
`statsFinais[i] = statBase[i] * (1 + somaDosBuffs[i])`; `unitStats = {flat={...}, sum={dano=0.2,...}}`
permite mostrar stats "com buff" sem alterar o dado base.

### Nivel/evolucao
- Fish TD: `MaxLevel = 60`, 5 cores de evolucao (por nivel/evolucao), `LevelExpCalculator` e
  `LevelScale` (quadratica no inicio: `lvl^2 * 0.0038 + lvl*1.1 + base`).
- Reverse TD: `Levels = {MaxLvl=10, StepCost={1,1,1,1,2,3,4,6,8}, RarityCostMult={[5]=2,[6]=3},
  UnlockAtPreviousRarityLvl=2}`; `EvolutionsInfo` + `EvolvedFrom` em `UnitStats`.
- Retro TD: `EndlessUpgrades` com `Tiers` e `GetTierPrice(tier)` (SelfUpgrades por torre: +1
  placement; TeamUpgrades: +5 placement global, +Base Health, -3% speed inimigo em 3 tiers).

---

## 3. Economia e progressao

| Mecanica | Onde foi vista | Detalhe |
|---|---|---|
| Starter cash | Dragon 600, Retro 400 | Tunado com o preco da torre inicial (Retro avisa se nenhuma torre equipada cabe no starter cash) |
| Kill bounty | Fish (`KillCashMultiplier = 0.2`), Retro (`KillReward` por inimigo) | Em Fish `KillCashSubtracted=false`: bounty nao e tirado do custo, e renda extra calculada por multiplicador |
| Wave clear bonus | Dragon `bonusCoins=100`, Retro `WaveBonusCash` | Pode ser mostrado como stat da torre |
| Early call bonus | Dragon (`bonusWave=2`, bonus por pular espera), nosso TD | Escala pelo tempo restante pulado |
| Speed toggle | Fish `GameSpeeds = {{speed=1},{speed=2},{speed=3, gamepass={...}}}`; Retro `TimescalePenalty=0.75` | 2x/3x embutido; opcional penalizar recompensa em velocidade alta |
| Sell | Fish `TowerSellingSettings` (por raridade: Common 20 ... Secret 1000, Shiny x2, Mega x3); nosso TD % | Vender por valor fixo de raridade ou % do gasto; nunca > gasto total |
| Interest | `references/balancing.md` | Opcional, com teto |
| Upgrade placements | Retro `EndlessUpgrades` (+1 por torre, +5 global) | Limite de colocacao como linha de progressao |
| Gacha/summon | Dragon `Shared.Summon` (`resetSeconds`, odds, `SUMMON_FORCE` por janela de tempo) | Pity deterministico por periodo `floor(t/resetSeconds)` |
| Mutacoes | Fish `TowerSettings.ShinyProbability=0.04` (+10% stats), `MegaProbability=0.01` (+20%) | Shiny/Mega escalam venda x2/x3 |
| Skill tree | Retro `BalanceRules.Config.SkillTree` (weights, key upgrades, priority upgrades); Reverse `SkillTreeInfo`/`SkillTree` screen | Sorteio ponderado por build + upgrades-chave com `MinSP` |
| Loadouts | Retro `TowerSlots=7`; Reverse 5 slots + runas/pocoes | Loadout salvo (`MaxSavedLoadouts=10`) |
| Niveis do jogador | Reverse `PlayerLvl = {ExpPerUpgrade=100, ExpPerLvl=250}`; Retro VIP/MVP multiplicadores de XP | XP por upgrade/onda |
| Daily rewards / missoes | Dragon `DailyRewards`; Retro `Missions/WeeklyChallenges` | Recompensa por `CreateReward.Currency/Tower` |

Regra pratica: **uma fonte principal de renda (kills) + bonus de fim de onda + bonus de early
call**; tudo o mais e meta-progressao. Sempre mostre o custo e o reembolso de venda na UI.

---

## 4. Ondas, rodadas e estado global

### Estado por Attributes + Observers (Retro TD)
`ReplicatedStorage.RoundInfo` tem atributos (`BaseHealth`, `BaseMaxHealth`, `Running`,
`WaveActive`, ...). Scripts clientes observam (`Observers.observeAttribute(RoundInfo, "WaveActive", fn)`,
`RoundInfo:GetAttributeChangedSignal("Running")`) e fazem side-effects visuais (ex.: flechas
animadas no caminho enquanto `WaveActive == false`). Vantagem: o servidor so muda atributos; o
cliente deriva HUD, VFX, som.

### Config de rodada (Fish `RoundSettings`)
`DefaultCameraZoom=20`, `WaveIntermission=30`, `SkipWaveDelay=5`, `GameStartMessages` com `pause=3`,
mensagens de inicio de onda, `GameSpeeds`, `KillCashMultiplier`. Nosso TD: `intermission = 12s`,
`firstIntermission` menor, `autoStart` opcional.

### Votacao de skip / rodada (Retro `SkipWave`, Fish `SkipWave`/`DifficultyVote`/`MapVote`)
Fluxo: evento `Show` -> botoes Yes/No com contagem por lado -> `Vote.send(bool)` -> evento
`VotesUpdated {Yes, No}` -> fecha quando decide/passa `SkipWaveDelay`. Em single-player basta um
botao "pular preparo" com bonus/penalidade; em multiplayer use votacao com timeout.

### Endless e dificuldades
- Retro: `GamemodeUnlockLevels = {Campaign=0, Standard=3, Endless=10}`, `SandboxConfig.MaxWaves=100`,
  `WaveSkipOptions`, `WaveIncomeOptions`.
- Dragon: `RaidMatch.baseOf(i)` mapeia 10 ondas em Normal/Normal/Hard/Hard/Insane/Insane/Nightmare×4;
  `RaidStages.setup` monta grupos e boss. `DifficultyMenu` lista dificuldades com "Recommended".
- Reverse: `MapOrder = {"Grassland","Sands Of Eternity","Shiverpeak","Undead Fields"}`,
  `DifficultiesPerMap = 4`, `NightmareModifiersInfo`.

### Tutorial / primeira partida
- Dragon `FIRST_MATCH = {startSeconds=10, bonusWave=2, bonusDelay=2, bonusCoins=100, speedTipWave=3}`:
  a primeira partida tem pausas e bonus diferentes, sem tela de tutorial separada.
- SpongeBob: `MainGui.TutorialRequest` (pergunta "Do you want to play the Tutorial?" com Yes/No).
- Retro: `TutorialController` com `PlacementZones` (SurfaceGuis de contorno em fases Phase1..3).

---

## 5. Inimigos e combate

- **Atributos no modelo**: `Model:SetAttribute("Health", hp)` e `Model:SetAttribute("UID", n)`;
  cliente le para barra de vida/tooltips; `EnemyDestroying` limpa UI. (`retro_td_1`)
- **Status effects**: `EnemyStunEffects`, `SpecialEffects`/`OnDeathEffects`/`AOEEffects`
  declarativos; `CanBeStunned` por tipo; `DamageDefenses = {AOE = 0.5}` para resistencia a AOE.
- **Variacoes automaticas**: inimigo com `CanReanimate` gera `Reanimated_<id>` clonando modelo e
  ajustando health (`retro_td_1`); inimigos por tema/dificuldade sao modulos separados
  (`DeepIceZombieCarp`, `ZombieCarp_Hard`, `..._Mini`, `FishyBoss_1..3`).
- **Health por dificuldade**: `Health = {Insane = 300}` (`retro_td_1`).
- **Boss/leak**: `IsFinalBoss=true`, `LeakDamage` alto (1000), barra de boss no HUD para todos
  `IsFinalBoss` vivos com `ClientHealth.health/max` (`Fish RoundInfoTop`).
- **Animacoes sincronizadas por markers** (`Reverse UnitStats`): leia o `KeyframeSequence` da
  animacao via `KeyframeSequenceProvider:GetKeyframeSequenceAsync(animId)` e extraia keyframes com
  nome (`"hit"`, `"end"`, `"jump"`) para definir `AttackAnimDelay` (primeiro hit + 0.1),
  `AfterAttackAnimDelay` (`end - AttackAnimDelay`), `LungeDelay` (`jump time`) e `HitTimes` (multi
  hit). Fallback: `AttackAnimDelay=0.4`, `AfterAttackAnimDelay=0.4`. Roda no servidor com
  `pcall` e espera ate 20s no boot. Isso deixa o dano no frame certo sem chutar tempos.
- **Path seguinte**: caminhos como Bezier/curvas com `PathLength`; progresso = `distancia /
  PathLength`; posicao = `BezierPath:CalculateUniformCFrame(progresso)`; setas no chao mostram o
  caminho durante a onda (`retro_td_1 Observers.WaveActive`).

---

## 6. Matematica de poder (Reverse `BalanceRules`, otimo para balancear)

Em vez de olhar so DPS, o Reverse TD calcula um **Poder** unico por unidade:

```
OtherFactor = (Movespeed / 20)^0.20 * (Range / 6)^0.25 * (4 / max(SpawnCd, 0.5))^0.08
CostFactor  = max(EnergyCost, 1)^0.9                 -- boss: 5^0.9; custo 0: 0.5^0.9
ShieldFactor= 1 + 0.15 * Shield                      -- * HealthWorth / HealthBias do papel
DPSfactor   = (Damage * Targets / AtkCd / BaseDPS=0.667)^0.5
HPfactor    = (Health * ShieldFactor / BaseHealth=20)^0.5
Power       = (DPSfactor * HPfactor) * OtherFactor * SlowMult / CostFactor
```
- Unidades `NoDamage` (muros, suportes) usam `(HP/baseHP)^(DamageExp + HealthExp) / HealthBias`.
- Unidades com `Thorns`/`PressureTargets` trocam DPS por refletir dano (`Health / ReferenceLifeTime`).
- Poder alvo por mapa/dificuldade/raridade:
  `targetPower = (LegendaryMult * NextMapMult)^(mapIndex-1) * LegendaryMult^((rarity-1)/4)`
  (normal 2^a); dificuldade >= 6 multiplica tambem `BossMult` (4).
- `SolveDamageAndHealth(unit, stats?, targetPower?)` inverte a formula para achar Damage e Health
  que batem o alvo (exponenciais 0.5 -> quadrados). `PrintPowerReport()` imprime alvo vs atual.
- `UnitRoles`/`UnitTags` adicionam vies: `HealthBias` (Tank 2.2, Spam 0.25...), `Targets`
  (multi-alvo), `NoDamage`, `IgnoreMoveAndRange`, `MaxHits` (boulders), `PermanentTowerSlow`.
- Construcoes de build (`Builds = {Spam, Tank, Shield, Damage, Crit, Frontline}`) definem
  `TagWeights`, `MinTags`, `UpgradeWeights`, upgrades-chave com `MinSP` e `Runes` permitidas.

Para o nosso TD (torres contra inimigos), o analogo e o `scripts/td_curve_check.py`: pressao =
DPS necessario / DPS comprado x eficiencia. Use a formulae de Poder acima quando quiser comparar
torres de **arquetipos diferentes** (suporte, muro, spam) numa mesma moeda.

---

## 7. Rede, dados e robustez

- **Servidor autoritativo sempre**: referencias sao client saves (sem ServerScriptService); nossa
  logica fica em `TD_Server.lua` validando args de RemoteEvent/Function (tipo, posicao em pad
  valido, distancia, posse, dinheiro, cooldown).
- **Retry de RemoteFunction no boot** (`Reverse LvlAndGoldAndSP`): `repeat pcall(InvokeServer)
  task.wait(0.5) until ok`; para dinheiro usa contador de corrida (`u84`) para descartar respostas
  velhas apos crates abrindo (`Player:GetAttribute("OwnCratesOpening")`).
- **DataSync/cache + signals** (Retro): dados do jogador em atributos/tabela com
  `GetKeyUpdateSignal(key)`; UI atualiza sem polling.
- **Atributos para estado de UI** (`State = ActiveBlue/Inactive`, `InfoString`, `Health`, `UID`).
- **Formato de numeros**: `Suffix.Comma` (1,234), `FixDisplayFloat(v,2)` (12.5), formatos
  `$%s`, `%ss`, `%sm`, `%s%%`, `x%s`; no Reverse `MikoModule.FormatNumber`; Fish `formatNumber`/
  `FormatUtils`; sempre mostre delta `"15 → 37"` no upgrade.
- **Save/anti-dupe**: referencias usam DataStore + Rollbacks (`Databases.DataRollbacks`), nunca
  confie em valor enviado pelo cliente.

---

## 8. VFX / juice (barato e eficaz)

- Numeros de dano flutuantes: `BillboardGui` (`DamageBillboard`) com `TextLabel` e tween de
  subida + fade (Fish).
- `+$N` flutuante no contador de dinheiro (`cashEffect` 1.5s Quad Out) e contador suavizado
  (`useSmooth` / `countTo`).
- Pop/scale em botoes e moedas (`UIKit.pop`, `TweenService`), moeda voando para o HUD
  (`UIKit.flyReward`).
- Flash de dano no inimigo (`DamageHighlight` attribute + tween), trail/beam/pulse por ataque.
- Anel de alcance no chao: `SurfaceGui`/part circular com `UICorner` ou textura ring, aparece ao
  selecionar torre; indicador de pad verde/vermelho/dourado no hover.
- Setas/ribbon no chao durante a onda; `Highlight` para boss; shake leve de camera em boss.
