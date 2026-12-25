# Roblox Tower Defense — arquitetura de referencia

Padrao usado no projeto `TowerDefense` (funciona em Studio: Edit -> Play). Tudo abaixo e testado.

## 1. Onde cada coisa mora

| Onde | O que | Por que |
|---|---|---|
| `ReplicatedStorage.TD_Config` (ModuleScript) | Tabelas puras: torres, niveis, inimigos, ondas, constantes | Server e client leem o mesmo balanceamento sem duplicar |
| `ReplicatedStorage.TD_Remotes` (Folder) | `State` (RemoteEvent S->C), `Action` (RemoteEvent C->S) | Poucos remotes genericos; 1 canal de estado + 1 de acoes |
| `ServerScriptService.TD_Server` (Script) | Loop autoritativo, remotes, economia, ondas | Cliente nunca decide dano/dinheiro |
| `StarterPlayer.StarterPlayerScripts.TD_Client` (LocalScript) | HUD (constroi tudo em codigo), camera, input | UI 100% client-side, sem StarterGui |
| `workspace.TD_Map` (Folder) | Ground, Path, PathPoints, TowerPads, Towers, Enemies, FX, Decor | Tudo do jogo agrupado e recriavel por script |

> Os 7 jogos de referencia estudados sao "client saves" (UniversalSynSaveInstance): nao tem `ServerScriptService`.Use-os para **UI, modelos, configs, VFX e maquiagem**; a logica de servidor e o ponto que voce precisa escrever do zero (autoritativo).

## 2. Contrato de remotes

- `TD_Remotes.State:FireClient/AllClients(state)` — snapshot pequeno e periodico (~0.15s) ou por evento.
  Campos do snapshot do nosso jogo:
  `coins, lives, wave (proxima), currentWave, totalWaves, phase ("intermission"|"wave"|"victory"|"defeat"), timeLeft, speed, preview, enemiesAlive, buildSelection, selected (nil ou {id,name,level,maxLevel,damage,range,cooldown,extra,upgradeCost,sellValue,targetLabel,pos})`.
- `TD_Remotes.Action:FireServer(action, payload)` com whitelist de acoes:
  `selectBuild(key|nil)`, `padClick(padId)`, `startWave`, `upgrade(towerId)`, `sell(towerId)`, `target(towerId)`, `toggleSpeed`, `deselect`, `restart`.
- **Sempre** validar tipo e faixa no servidor (`type(key)=="string"`, id existe, pertence ao jogador, fase correta, dinheiro suficiente). Nunca confiar no cliente para preco, alcance, alvo ou posicao.

## 3. Atributos de depuracao

`TD_Server.broadcastState()` tambem grava atributos em `ReplicatedStorage` (`TD_Coins`, `TD_Lives`, `TD_Wave`, `TD_Phase`, `TD_Enemies`). Servem para MCP/testes (`execute_luau` le atributos sem precisar abrir a UI) e nao substituem o remote.

## 4. Loop do servidor (um unico `task.spawn`)

```
while true do
  dt = RunService.Heartbeat:Wait()   -- ou task.wait(0.05)
  if running and phase == "wave" then
    scaledDt = dt * speed
    updateSpawner(scaledDt)   -- grupos da onda: count, spacing, delay
    updateEnemies(scaledDt)   -- avanca progresso no caminho, aplica slow, checa leak
    updateTowers(scaledDt)    -- cooldown, adquire alvo, dispara, aplica dano/splash/slow
  elseif phase == "intermission" then
    timeLeft -= dt; termina em startWave automatico
  end
  broadcastState() a cada ~0.15s
end
```

Regras que evitam bugs:
- **`scaledDt` para gameplay** (inimigos, cooldowns, timers de slow/spawn), `dt` real so para UI/contagem.
- **`speed` 1x/2x** so multiplica `scaledDt`; nao mexa em `task.wait` nem no relogio global.
- Listas de inimigos/torres: itere de tras para frente ou colete mortos e destrua depois.
- Todo inimigo guarda `progress` (distancia percorrida no caminho). Posicao = interpolar entre waypoints; **"first" = maior progress**, nao o mais perto fisicamente.
- Torre por id (tabela `towers[id]`), nao pela instancia no workspace; mas mantenha a parte/Model para o cliente ver e um `Attribute TowerId` no pad.

## 5. Torres (config como dados)

Cada torre: `color`, `role`, `hotkey`, `levels = { {cost, damage, range, cooldown, ...extras} }`.
Extras opcionais por nivel: `splash` (raio), `slow` (fracao), `slowDuration`, `pierceArmor` (torre), `maxLevel = #levels`.
- `blaster`: single-target barato/rapido.
- `cannon`: splash (dano em area em todos no raio `splash`).
- `frost`: dano baixo + slow em area (aplicar `slowUntil`/`slowFactor` no inimigo; escolher o maior slow, nao empilhar).
- `sniper`: alcance longo, dano alto, `pierceArmor = true` (ignora `armor` do inimigo).

Calculo de dano: `dmg = damage * (1 - (pierceArmor and 0 or enemy.armor))`.
Selecao de alvo por modo (`first,last,strongest,weakest,closest`) usando `progress`, `hp`, distancia.

## 6. Inimigos e ondas

- Inimigo: `hp, speed, bounty, leak (vidas perdidas), armor, size, color, bodyColor`.
- Escala por onda em `Config.getWaveScale(waveNum)`: `hp = HP_GROWTH^(w-1)` (1.14), `bounty = BOUNTY_GROWTH^(w-1)` (1.07), `speed = min(SPEED_GROWTH^(w-1), 1.35)`.
- Onda = `{ groups = { {type, count, spacing}, ... }, bonus = N }`. Spawner percorre grupos em sequencia; `preview` (`Config.getWavePreview`) mostra `"6x Goblin, 5x Corredor"` no HUD.
- Ao matar: `coins += floor(bounty * scale.bounty)`. Ao vazar: `lives -= leak` e `phase = "defeat"` se `lives <= 0`.
- Ao terminar todos os spawns e morrer/escapar todos: `coins += bonus`, se `wave > TOTAL_WAVES` -> `phase = "victory"`, senao `wave += 1`, `phase = "intermission"`, `timeLeft = INTERMISSION_TIME`.
- `startWave` no intermissao: bonus `floor(timeLeft * EARLY_CALL_BONUS_PER_SEC)` e corta o timer.
- `sell`: `floor(totalSpent * SELL_REFUND)` (0.7), libera o pad (`Occupied=false`, `TowerId=nil`), destroe modelo.
- `upgrade`: cobra `levels[level+1].cost`, so ate `maxLevel`.
- `restart`: limpa tudo e volta ao estado inicial (moedas/vidas/onda 1/intermissao).

## 7. Mapa e instancias (BuildGame.template.lua)

- Construir tudo por script num so `execute_luau` (Edit) e o mais confiavel para reproduzir/apagar: `destroyIfExists(Workspace,"TD_Map")` e recria.
- **`Workspace.StreamingEnabled = false`** antes de tudo (com streaming ligado, o mapa distante da camera pode nao existir no cliente em Play -> tela vazia).
- `newPart(parent, name, size, cframe, color, material, opts)` com `opts`: `shape=Enum.PartType.Cylinder`, `transparency`, `canQuery=false`, `canCollide`, `castShadow`.
  - **Cilindro horizontal**: `CFrame.Angles(0,0,math.rad(90))` e tamanho `(altura, diametro, diametro)`. Helper `verticalCylinderCFrame(x, height, z)`.
  - **Pads**: `Shape=Cylinder`, `Size=(0.5, 5.7, 5.7)`, `CanQuery=true`, atributos `PadId`, `Occupied=false`, `TowerId=nil`; centro em y=0.45 (topo do pad em y=0.7) -> clique por raycast (`mouse.Target:GetAttribute("PadId")`).
  - Visuais/decor: `CanQuery=false` para nao roubar o clique dos pads; pad e chao/pista com `CanCollide=true` para o avatar andar.
- Caminho em S: lista `WAYPOINTS` (8 pontos) -> `PathPoints` (parts pequenos marcando o caminho?) + `Path` (segmentos retos + cantos cilindricos). Comprimento total ~380 studs. Cliente nao precisa dos waypoints: servidor anda os inimigos e manda so o snapshot; inimigos visiveis no workspace sao movidos pelo servidor? (no nosso: servidor move e cliente le; instancias em `TD_Map.Enemies`).
- Spawn do jogador: `SpawnLocation` dentro de `TD_Map` (funciona em Folder), `Neutral=true`, `Enabled=true`, `Duration=0`, `Size=(6,1,6)` no topo central, com `BillboardGui` "VOCE". Paredes invisiveis (`Transparency=1`, CanCollide=true) nas 4 bordas para o avatar nao cair.
- Portais: modelo simples (frame + parte neon) nas pontas do caminho em cores diferentes (inimigo = vermelho, base = verde/ciano).
- Decoracao barata: arvores (tronco + 2-3 esferas/partes), pedras, flores; `Lighting` com `ClockTime`, `Brightness`, `Ambient/OutdoorAmbient`, `Atmosphere`, `Bloom`. Tudo em `Decor`/`Lighting` para o mapa continuar leve.
- `StarterPlayer.CharacterAutoLoads` nao e escrito no template; `Players.CharacterAutoLoads` existe (default true) — nao precisa mexer. Com `StarterPlayerScripts`, o personagem carrega normal no Play.

## 8. Camera e input no cliente

- Camera fixa panoramica: `camera.CameraType = Scriptable; camera.FieldOfView = 52; camera.CFrame = CFrame.lookAt(Vector3.new(0,98,86), Vector3.new(0,0,3))`; reaplicar em `CurrentCamera` mudou e a cada `RenderStepped` (barato) — sem isso o Roblox volta a camera para o personagem.
- Cliques no cenario: `ScreenGui.IgnoreGuiInset=true`, `ClickCatcher` (TextButton transparente `ZIndex=1`) atras dos paineis; paineis precisam `Active=true` para engolir o clique e nao vazar pro cenario.
- Hover: `Highlight` em `workspace` com `Adornee = mouse.Target`, cores por estado (vazio + build selecionado = verde, ocupado = dourado, vazio = cinza).
- Range ring: `Part` cylinder fino no workspace, `Transparency=1` quando escondido (Part **nao tem** propriedade `Visible`), `Transparency=0.86` + `Size=(0.2, range*2, range*2)` quando ha torre selecionada. `CanQuery=false, CanCollide=false, Anchored=true, CastShadow=false`.
- Hotkeys via `UserInputService.InputBegan` (ignore `gameProcessed`): 1-4 selecionam torre, Espaco chama onda, F alterna velocidade, Esc desseleciona. Bloquear quando `phase` for victory/defeat.

## 9. Armadilhas ja encontradas (nao repita)

| Erro | Correcao |
|---|---|
| `UDim2.fromPoint` nao existe | use `Vector2.new(x, y)` para `AnchorPoint` |
| `Part.Visible` nao existe | use `Transparency` (1 = invisivel) |
| Mapa invisivel em Play | `Workspace.StreamingEnabled = false` |
| Clique no pad nao chega / hover errado | `CanQuery=true` so nos pads; decor com `CanQuery=false` |
| Painel deixa clique vazar pro cenario | `Frame.Active = true` nos paineis; `ClickCatcher` no ZIndex 1 |
| Range indicator roubava clique | `CanQuery=false; CanCollide=false; Shape=Cylinder; Transparency` |
| `StarterPlayer.CharacterAutoLoads` nao existe | `Players.CharacterAutoLoads` (default true) ou nao use |
| Fonte/acentos quebrados via MCP | UI em texto ASCII (sem acentos) ou escreva arquivo UTF-8 sem BOM |
| `PowerShell 5.1` comendo aspas de JSON | passe args pro MCP via `$env:MCP_ARGS='...'` (nao inline) ou arquivo `@args.json` |
| Script do cliente morre e para tudo | faca `pcall`/checagens antes de indexar `CurrentCamera`, `PlayerGui`, `Character` |
| `Color3.fromRGB(0,0,0)` em icone/fundo sem contraste | paleta minima: bg `17,24,39`, panel `15,23,42`, panel2 `30,41,59`, accent `56,189,248`, gold `250,204,21`, green `34,197,94`, red `239,68,68`, text `241,245,249`, muted `148,163,184` |
