---
name: tower-defense
description: >
  Designs and builds tower defense games, in any engine and specifically in Roblox (Luau, Studio,
  ModuleScript configs, server-authoritative remotes, code-built HUD). Covers lane and maze
  pathing, wave pacing, targeting priorities, armored/flying/boss counters, gold economy,
  upgrade/trait modifiers, placement pads or free placement, wave-skip voting, lobby/menu zones,
  procedural or rigged models, and a wave-curve checker. Includes patterns extracted from seven
  studied Roblox TD games (Dragon, Retro, Fish, SpongeBob Defenders, Reverse TD) and a ready
  reference implementation in assets/roblox-td-essential. Use for a Bloons- or Kingdom Rush-like,
  a Roblox tower defense, late waves that are impossible or trivial, or a dominant tower. Not for
  pathfinding algorithms (game-ai) or survival base building (survival-crafting).
---

# Tower defense

Owns the TD loop: paths, waves, towers, targeting and the economy that links them. The core
balance question is whether the DPS the player can afford keeps pace with the HP each wave
sends, so design both curves together and check them with the script before playtesting.

## When to use

- Towers attack waves on their own, the player spends earned currency to build, upgrade and
  sell, and leaks cost lives. Includes lane defense, mazing TD, TD-action hybrids and Roblox TD.
- Balancing waves and economy, choosing targeting modes, adding enemy types, fixing pathing.
- Roblox work: building the HUD in code, server-authoritative placement/upgrade/sell, wave
  state, lobby pads/menus, rigs and procedural models for towers/enemies.

**When not to use:** the player shoots directly (`fps-shooter`); free-form base building with
needs (`survival-crafting`); the A* or flow-field code itself (`game-ai`).

## Workflow (engine-neutral core)

1. **Pick the map model:** fixed lanes (most TDs; full control of pacing), maze (towers shape
   the path; needs placement validation) or open field with flow fields (large crowds).
2. **Write towers, enemies and waves as data.** Each tower has a role (single-target DPS,
   splash, slow, anti-air, armour pierce, support) and each enemy type exists to counter one
   lazy build: fast (beats slow single-target), armoured (beats rapid low-damage), flying
   (skips ground-only), swarm (beats single-target), boss (HP spike), regenerating or shielded
   (punish slow DPS).
3. **Set the curves:** enemy HP per wave grows geometrically (start near 1.12-1.18x per wave)
   and income grows from bounty growth plus enemy count. The two compound against each other,
   so small changes matter: in the script's example, HP growth 1.15 holds for 30 waves while
   1.25 walls by wave 2.
4. **Run the curve check** (path relative to this skill folder):
   `python3 scripts/td_curve_check.py waves.json`. It buys a reference tower with all gold
   before each wave and prints each wave's pressure (needed DPS / owned DPS x efficiency).
   Errors are walls (pressure above 1.0); warnings are runs of trivial waves. Aim for 0.6-0.95
   with breathers between spikes. `--help` shows the spec format; `--json` for tooling.
5. **Pace the session:** a short build phase between waves, a next-wave preview, an early-call
   bonus for confident players and a 2-3x fast-forward toggle.
6. **Check it.** Run the curve check and these tests, then report the numbers:
   - a fast enemy (speed x 10) on a path with sharp corners keeps its total travel time within
     one tick of `path_length / speed` (refs `balancing.md` §1);
   - maze maps: every placement that would cut the spawn or any walking enemy off from the goal
     is refused;
   - targeting "first" picks the enemy with the most path progress even when another is
     closer to the tower.

## Economy rules

| Lever | Start here | Why |
|-------|-----------|-----|
| Wave 1 | beatable with starting gold at pressure about 0.5-0.7 | the first wave teaches, it does not test |
| Kill bounty | most income early; wave-clear bonus grows later | late income should reward survival, not farming |
| Leaks | cost lives and the bounty | otherwise leaking can be optimal |
| Sell refund | 50-80% of money spent | repositioning possible, never free |
| Interest | optional, capped | rewards saving but snowballs |
| Upgrades | competitive gold-per-DPS with new towers, with diminishing tiers | "tall" and "wide" both viable |
| Early call | gold bonus scaled by time skipped | speeds the game for experts |
| Targeting | per tower: first (default), last, strongest, weakest, closest | changes play more than raw stats |

## Roblox Tower Defense

The reference implementation of a full Roblox TD lives in `assets/roblox-td-essential/`
(copied from a working place saved in Studio):

| File | Runs on | Role |
|---|---|---|
| `TD_Config.lua` | ReplicatedStorage (ModuleScript) | towers (4, with `levels`), enemies, waves, colors, hotkeys, `earlyCallRate`, game constants |
| `TD_Server.lua` | ServerScriptService (Script) | authoritative loop: spawner, path movement, targeting, damage/splash/frost, build/upgrade/sell/target/restart, State broadcast, VFX parts |
| `TD_Client.lua` | StarterPlayerScripts (LocalScript) | full code-built HUD: stat cards, wave panel + preview + early-call button, build bar with hotkeys, tower panel (upgrade/target/sell), hint, end overlay, camera, click-to-pad, hover highlights |
| `BuildGame.template.lua` | Studio Edit (one-shot) | builds `Workspace.TD_Map` (ground, path dashes, portals, 18 tower pads with PadId/Occupied/TowerId, decor, spawn), remotes and scripts from the sources above |

Architecture: **one server loop owns all state**, clients only render what the server broadcasts
(`State` RemoteEvent with snapshot) and send intents (`Action` RemoteEvent `{action, payload}`).
One RemoteEvent per direction instead of one per feature. Player stats live in a server table
and mirror into player attributes for debug (`Coins`, `Lives`, `Wave`).

Roblox build workflow (when asked to create or extend a Roblox TD):

1. **Data first:** add towers/enemies/waves to the config module (or one ModuleScript per
   tower for large rosters, see `references/code-templates.md` §1). Every tower: `id, name,
   role, hotkey, cost, levels[]` (damage, interval, range, cost, extras); every enemy: `id,
   name, hp, speed, bounty, leak, armor, flying, boss, color, size`.
2. **Server rules:** validate every intent (type, pad free, distance, money, placement limit,
   rate limit), return a result string enum (`Success`, `NotEnoughGold`, `Occupied`, `TooFar`,
   `LimitReached`, `RateLimited`), never trust client positions or amounts.
3. **Client HUD:** build with the helper patterns in `references/gui-patterns.md` (stat cards,
   wave panel with next-wave preview, build bar with hotkey badges and selected/affordable
   states, tower panel, hint line, end overlay, TopbarInset, scale by viewport).
4. **World feedback:** range ring on selected/hovered tower, pad color by state, damage
   number popups / tracers / explosions are server-spawned parts with short Tween lifetimes, or
   client-side billboards driven by attributes.
5. **Placement:** pads for our TD (`PadId/Occupied/TowerId` attributes); free placement =
   raycast + footprint + scenery overlap + distance checks (`references/models-and-maps.md` §4).
6. **Waves:** intermission timer, next-wave preview, early-call bonus, auto-start option, 1x/2x
   speed toggle (scale the clock, never the frame rate), optional skip vote in co-op.
7. **Verify:** run the place in Studio Play (or `deploy`/MCP build, see `references/
   roblox-architecture.md`), check the Output for errors, run `scripts/td_curve_check.py` on
   the wave spec, and test the checklist in `references/code-templates.md` §12.

Roblox gotchas already hit in practice:
- `StreamingEnabled` off for small TD maps or pads/path may vanish for clients.
- Tween-based HUD inside `StarterGui` resets on respawn: put the GUI in `PlayerGui` from a
  LocalScript with `ResetOnSpawn = false`.
- `Frame.Active = true` on panels so clicks do not fall through to the world raycast.
- Do not use `Humanoid:MoveTo` for enemies if you want exact timing: anchored root + CFrame
  along the path, or `BezierPath:CalculateUniformCFrame`.
- Scripts inside cloned models: destroy `BaseScript`s in clones used for preview/viewport.
- Keep UI strings ASCII when generated by scripts/MCP to avoid mojibake.
- Never attach game logic to `Script`s inside models; one server loop, one client GUI module.

## Systems cheat-sheet (details in references/game-systems.md)

- **Tower schema** (four proven shapes): single config table; one ModuleScript per tower +
  `TowerDB` loader deriving types; `ItemDatabase` with `Prefix/GetItem/GlobalID`; flat stats
  table with declarative `SpecialEffects/OnDeathEffects`.
- **Derived stats**: one function resolves level -> traits/gears -> boosts. Modifiers are data:
  `{[stat] = {Override | Multiply | Add | Round}}`. Team boosts pick max (min for cooldowns).
- **Economy**: kills are the main income; wave-clear bonus; early-call bonus; sell refund
  (25% in SpongeBob, ~50-80% typical); optional interest; Shiny/Mega mutation multipliers.
- **Waves/state**: attributes on a shared `RoundInfo` folder (`Wave`, `WaveActive`,
  `Intermission`, `BaseHealth`); client derives HUD/VFX from them. Skip/difficulty/map votes
  use one vote per player with timeout.
- **Enemies/combat**: status effects as data (`Slow {Multiplier, Duration, ApplyChance,
  ApplyInterval, Range}`, `Stun`), resistance multipliers (`DamageDefenses = {AOE = 0.5}`),
  boss flag for top-bar health, animation timing by marker keyframes.
- **Balance math** (Reverse TD): unit Power = `(DPSfactor * HPfactor) * OtherFactor * SlowMult
  / CostFactor`; target power scales with map and rarity; `SolveDamageAndHealth` inverts it.
  Use it to compare archetypes on the same currency; use `td_curve_check.py` for wave pacing.

## GUI cheat-sheet (details in references/gui-patterns.md)

- Clean HUD around the edges, action in the centre; always show price, next-wave preview,
  sell refund, and a hint line for the current mode.
- Design system in one module: palette, text gradients, named button styles, semantic states
  (`Ready/Short/Max/Locked`, `ActiveBlue/Inactive/ActiveOrange`), panel style (dark navy glass,
  rounded corners, rim stroke, subtle gradient).
- Numbers: smooth counters (`countTo`/`useSmooth`), floating `+$N`, ghost-damage boss/base bars
  (white lagging fill with 0.5s delay), stat rows with `min -> max` on upgrades.
- Scale: viewport-based `px()` scale, `TopbarInset` offset for the top bar, `TextScaled` +
  auto-shrink text measurement, safe-area probes; touch targets >= 44px; hotkeys as badges.
- Reference games: Dragon (`UIKit`, attribute-driven HUD, DifficultyMenu), Retro (ghost bar,
  boss bars, skip vote, state attributes, StatDisplayFormat), Fish (React + ECS, `useSmooth`,
  `RoundContext` API, ScreenGui per device), SpongeBob (`SBDTheme`, `Px`, `StatChip`,
  `TowerStatRow`, `GuiViewManager`, `MenuZone`), Reverse (`CloneUnitProfile`, `EquipGlow`,
  `LvlBarColors`, RemoteFunction retry).

## The seven studied Roblox TD games (details in references/studied-games.md)

| Game | File | Give it your attention for |
|---|---|---|
| Dragon Defense | `dragon_td.rbxl` | procedural stud models/rigs, `UIKit`, Path `posAt/closest`, `PlacementRules`, 30+ maps as data, summon pity |
| Retro TD (Teawork) | `retro_td_1/2.rbxl` | `ItemDatabase` + `TowerSharedService` modifiers, `TowerStatDisplayFormat`, ghost health bars, skip vote, world-space indicators, Bezier path arrows |
| Fish TD | `fish_td.rbxl` / `fish_td_round.rbxl` | React-Lua + ECS structure, `TowerDB` stats per level, `getTowerUIStats` `min -> max`, device themes, `RoundContext` |
| SpongeBob Defenders | `spongebob_defenders.rbxl` | `TowerToolkit.getBehavior`, `TowerSheetToolkit.GetHeroStats`, result enums, `SBDTheme`/`Px`/`StatChip`, `GuiViewManager` + `MenuZone` |
| Reverse TD | `reverse_td.rbxl` | `UnitStats` + marker keyframes, `BalanceRules` power formula/builds, `CloneUnitProfile` + `EquipGlow`, retry RemoteFunction, `CatchPlayersPart` |

Extracted reference files live in `C:/Users/Francisco/Documents/Projeto Padrão/TowerDefense/refs/
<game>/` (`inventory.txt`, `gui_tree.txt`, `ws_tree.txt`, `scripts/*.lua`). All seven are client
saves (no `ServerScriptService`): use them for data, UI, models and VFX patterns; server logic
stays our `TD_Server.lua` design.

## Pattern 1: wave data

```python
# A wave is data: groups spawn in order, each with its own spacing.
WAVES = [
    {"groups": [{"type": "grunt", "count": 10, "spacing": 0.6},
                {"type": "runner", "count": 6, "spacing": 0.3}], "clear_bonus": 30},
    {"groups": [{"type": "armored", "count": 4, "spacing": 1.2}], "clear_bonus": 35,
     "preview": "armored"},                     # shown one wave ahead in the UI
]
```

Telegraph every new enemy type a wave ahead, and introduce it alone before mixing it with
others, so the counter feels learnable rather than random.

## Gotchas

- **Late game impossible or trivial** -> HP growth and income growth set separately. Tune them
  together with the curve check; geometric HP needs geometric income or upgrade efficiency.
- **One tower wins everything** -> no enemy counters it. Add the counter type (step 2) and
  diminishing upgrade returns.
- **Enemies stuck, or the goal unreachable** -> a maze placement severed the path. Validate with
  one search from the goal before committing (`references/balancing.md` §1).
- **Fast enemies slow down at corners or overshoot** -> movement stops at each waypoint. Carry
  the leftover distance.
- **Towers ignore the enemy about to leak** -> "closest" used as the default. Default to
  "first" by path progress.
- **Wave timers drift on slow machines** -> spawn spacing counted in frames. Use the game clock;
  fast-forward multiplies the clock, not the frame rate.
- **Specials feel unfair** -> no preview. Show the next wave's composition.
- **Monotonic ramp exhausts players** -> every wave harder than the last. Spike, breather,
  spike.
- **Duplicated/forged money or placement** -> client sent amounts; the server must own the
  wallet, pad occupancy and placement cap, and return an enum result.
- **Timing of attack animations is guessed** -> extract marker keyframe times
  (`KeyframeSequenceProvider:GetKeyframeSequenceAsync`) and derive wind-up/after-delay.

## References

- `references/balancing.md`: path representations (waypoint carry-over, maze validation),
  targeting code, DPS/"can this lane hold" math, HP scaling, economy, lives, pacing.
- `references/game-systems.md`: tower/enemy schemas, modifiers/traits/buffs, economy levers,
  waves/rounds/votes, status effects, animation timing, the Power formula, networking/data
  robustness, VFX.
- `references/gui-patterns.md`: HUD layout, code helpers, design systems and themes from all
  studied games, world-space indicators, ghost bars, state attributes, skip vote, number/stat
  formatting.
- `references/roblox-architecture.md`: where everything lives in the place, remote contract,
  debug attributes, server loop, config-as-data, build template, camera/input, traps.
- `references/models-and-maps.md`: map folders/pads/waypoints, tower and enemy models (primitives,
  StudBuilder rigs, R6/R15 Humanoid rigs, skins, preview cloning), placement rules, range rings,
  path arrows, lobby/menu zones, workspace layout.
- `references/code-templates.md`: copy-paste Luau recipes for every system above plus a test
  checklist.
- `references/studied-games.md`: per-game notes and cross-game patterns from the seven `.rbxl`
  files, with where to find extracted scripts.
- `assets/roblox-td-essential/`: working `TD_Config.lua`, `TD_Server.lua`, `TD_Client.lua`,
  `BuildGame.template.lua`.
- `scripts/td_curve_check.py --help`: spec format and the pressure model's limits.

Related: `game-ai` (A*, flow fields), `level-design` (map layouts), `roblox-architecture`
patterns, `game-ui-ux` (build menu, wave preview, HUD), `game-feel` and `audio-design`.

## Version notes

Last verified: 2026-12-23.

- Roblox sections and the `assets/roblox-td-essential/` reference implementation were validated
  by building and saving the place in Roblox Studio (Play mode, clean console) before this
  rewrite.
- Patterns were extracted from seven `.rbxl` client saves with UniversalSynSaveInstance
  (Dragon 363 scripts, Retro 593/563, Fish 1353, SpongeBob 1000+, Reverse 171); script names
  and sizes referenced in `studied-games.md` come from that extraction.
- Engine-neutral curve figures (1.15 holds, 1.25 walls) come from running the bundled checker
  on its `--help` example. Godot 4.7 `Path2D`/`PathFollow2D`/`AStarGrid2D` notes from the
  earlier version still apply.
