# Receitas Luau prontas — Tower Defense no Roblox

Trechos curtos e adaptaveis extraidos dos 7 jogos (nomes entre parenteses) e alinhados com o nosso
jogo (`assets/roblox-td-essential/TD_Config.lua`, `TD_Server.lua`, `TD_Client.lua`). Tudo ASCII.

---

## 1. Loader de dados: um ModuleScript por torre/inimigo

```lua
-- ReplicatedStorage/Databases/init.lua (ModuleScript)
local Databases = {}
Databases.Tower = {}
for _, child in ipairs(script:WaitForChild("Tower"):GetChildren()) do
    if child:IsA("ModuleScript") then
        local data = require(child)
        data.Id = data.Id or child.Name
        Databases.Tower[child.Name] = data
        Databases.Tower[data.Id] = data
    end
end
-- variante com QueryDescendants (SpongeBob):
-- for _, d in script:QueryDescendants("ModuleScript") do tbl[d.Name] = require(d) end
return Databases
```

```lua
-- auto-sanitizador de modelo (Retro BulkSanatizeEntries, simplificado)
local function sanitizeModel(model, collisionGroup)
    local primary = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
    if not primary then
        primary = model:FindFirstChildWhichIsA("BasePart")
        model.PrimaryPart = primary
    end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.EvaluateStateMachine = false
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
    end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") then
            d.Anchored = (d == primary)
            if collisionGroup then d.CollisionGroup = collisionGroup end
            d.CanCollide = false
        end
    end
    return model
end
```

**Defaults do dado de torre** (para o jogo nao quebrar com campo faltando):
```lua
local function normalizeTower(t)
    t.levels = t.levels or {}
    t.role = t.role or "Dano unico"
    t.target = t.target or "first"
    t.upgrades = t.upgrades or {}   -- ou t.levels[n] com cost
    return t
end
```

---

## 2. Modificadores declarativos (Retro `TowerSharedService`)

```lua
-- upgrade/trait: {Modifiers = {Damage = {Multiply = 1.25, Add = 5, Round = true}, Cost = {Multiply = 0.9}}}
local function resolveModifier(value, mod)
    if mod.Override ~= nil then return mod.Override end
    local v = value * (mod.Multiply or 1) + (mod.Add or 0)
    if mod.Round then v = math.round(v) end
    return v
end

local function applyModifiers(stats, mods)
    for stat, mod in pairs(mods or {}) do
        if type(stats[stat]) == "number" then
            stats[stat] = resolveModifier(stats[stat], mod)
        end
    end
    -- tambem aplicar dentro de sub-tabelas como `abilities` (ver Retro) se existirem
    return stats
end

-- boost de equipe: para cada stat pega o MAIOR (ou MENOR, se Cooldown)
local function getBoostMultipliers(boosts)
    local out = {}
    for _, boost in ipairs(boosts) do
        for stat, mult in pairs(boost) do
            local pick = (stat == "Cooldown" or stat == "SpawnCd") and math.min or math.max
            out[stat] = out[stat] and pick(out[stat], mult) or mult
        end
    end
    return out
end

-- getTowerStats(towerId, level, boosts, traitId):
-- 1) copia stats do nivel  2) aplica modificadores de tranco/upgrade  3) aplica boosts  4) arredonda Price
```

---

## 3. Linhas de stats para a UI (SpongeBob `GetHeroStats` / Fish `Stats`)

```lua
-- devolve array pronto para desenhar: { Kind, Label, Value, Amount }
local function heroStatRows(tower, level, bonuses)
    local stats = getTowerStats(tower, level, bonuses)
    local rows = {}
    local function row(kind, label, amount, fmt)
        if amount == nil then return end
        table.insert(rows, {
            Kind = kind, Label = label, Amount = amount,
            Value = fmt and string.format(fmt, amount) or formatStat(amount),
        })
    end
    row("Attack", "ATTACK", stats.damage)
    row("Speed",  "SPEED",  stats.interval, "%.2fs")   -- cooldown, nao "speed"
    row("Range",  "RANGE",  stats.range)
    if stats.slow then
        table.insert(rows, { Kind = "Slow", Label = "SLOW", Amount = stats.slow,
            Value = string.format("-%d%%", math.round((1 - stats.slow) * 100)) })
    end
    -- limita a 4-6 linhas na barra; o resto vai para o painel de detalhes
    return rows
end

-- "atual -> proximo" no botao de upgrade (Fish getTowerUIStats)
local function upgradePreview(tower, level)
    local now, nxt = getTowerStats(tower, level), getTowerStats(tower, level + 1)
    if not nxt then return "NIVEL MAXIMO" end
    return string.format("Dano %s -> %s  |  Custo $%s", formatStat(now.damage), formatStat(nxt.damage), formatNumber(nxt.cost))
end
```

`formatStat` corta zeros (`12.50 -> 12.5`, `10.0 -> 10`); `formatNumber` usa sufixos K/M/B
(`Suffix.Comma` no Retro, `MikoModule.FormatNumber` no Reverse, `commas` no Dragon).

---

## 4. Remote autoritativo com enum de resultado (SpongeBob)

```lua
-- servidor
local RESULT = { Success = "Success", NotEnoughGold = "NotEnoughGold", Occupied = "Occupied",
    TooFar = "TooFar", LimitReached = "LimitReached", RateLimited = "RateLimited" }
local lastAction = {}   -- [player] = os.clock()

local function placeTower(player, padId, typeKey)
    local now = os.clock()
    if lastAction[player] and now - lastAction[player] < 0.1 then
        return RESULT.RateLimited
    end
    lastAction[player] = now
    -- valida TUDO no servidor: tipo, pad, posse, dinheiro, distancia, limite
    local data = playerData[player]; if not data then return "NotReady" end
    local pad = pads[padId]; if not pad then return "InvalidPosition" end
    if pad.Occupied then return RESULT.Occupied end
    local cfg = Config.towers[typeKey]; if not cfg then return "UnknownTower" end
    if data.cash < cfg.cost then return RESULT.NotEnoughGold end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or (hrp.Position - pad.Position).Magnitude > 26 then return RESULT.TooFar end
    if data.placed >= Config.maxPlaced then return RESULT.LimitReached end
    -- ... cobra, marca pad, cria torre ...
    return RESULT.Success
end
```

O cliente mostra a mensagem certa por `result` (nunca confie no "ok" do cliente); `Pending/Busy`
sao uteis quando o servidor processa compras/DataStore de forma assincrona.

---

## 5. HUD: contador animado, ghost bar, TopbarInset, escala

```lua
-- contador suavizado (Dragon countTo / Fish useSmooth)
local function countTo(label, from, to, duration, formatFn)
    local t0 = os.clock()
    task.spawn(function()
        while true do
            local a = math.min((os.clock() - t0) / duration, 1)
            local eased = 1 - (1 - a) ^ 3
            label.Text = (formatFn or tostring)(from + (to - from) * eased)
            if a >= 1 then break end
            task.wait()
        end
    end)
end

-- ghost damage bar (Retro RoundInfo.UpdateBar): Fill (0.25s) e HealthEffect (0.5s atrasado)
local function setHealthBar(bar, current, max)
    local frac = math.clamp(current / math.max(max, 1), 0, 1)
    TweenService:Create(bar.Fill, TweenInfo.new(0.25), { Size = UDim2.fromScale(frac, 1) }):Play()
    task.delay(0.5, function()
        if not bar.Parent then return end
        TweenService:Create(bar.HealthEffect, TweenInfo.new(0.4), { Size = UDim2.fromScale(frac, 1) }):Play()
    end)
end

-- topo-centro respeitando a barra do Roblox
local function anchorTop(guiObject)
    local function apply()
        guiObject.Position = UDim2.new(0.5, 0, 0, GuiService.TopbarInset.Height + 8)
    end
    apply()
    GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(apply)
end

-- escala responsiva (SpongeBob Px, simplificada)
local function pxScale()
    local vp = workspace.CurrentCamera.ViewportSize
    return math.clamp(vp.Y / 1080, 0.75, 1.6)   -- multiplicar offsets/tamanhos por isso
end
```

---

## 6. Onda: early call, pausa e votacao de skip (Retro/Fish)

```lua
-- servidor: estado da onda em Attributes de um Folder (cliente le e desenha)
local RoundInfo = Instance.new("Folder"); RoundInfo.Name = "RoundInfo"; RoundInfo.Parent = ReplicatedStorage
RoundInfo:SetAttribute("Wave", 0)
RoundInfo:SetAttribute("WaveActive", false)
RoundInfo:SetAttribute("Intermission", 12)
RoundInfo:SetAttribute("BaseHealth", 20)
RoundInfo:SetAttribute("BaseMaxHealth", 20)

-- votacao de skip: papeis 1 voto por jogador, fecha quando todos votam ou timeout
local votes, yesCount, noCount = {}, 0, 0
local function onVote(player, wantSkip)
    if votes[player] ~= nil or not RoundInfo:GetAttribute("Intermission") then return end
    votes[player] = wantSkip
    if wantSkip then yesCount += 1 else noCount += 1 end
    SkipVoteUpdated:FireAllClients(yesCount, noCount)
    local total = 0
    for _ in pairs(votes) do total += 1 end
    if total >= #Players:GetPlayers() and yesCount > noCount then startWave() end
end
```

- **Bonus de early call**: `bonus = math.floor(intermissionLeft * Config.earlyCallRate)` — mostre
  `"+$bonus"` no botao `CHAMAR ONDA`.
- **Preview da proxima onda**: mande `{[{type, count, spacing}], boss = bool}` em `State` para o
  painel de ondas (nunca surpreenda com tipo novo sem aviso).

---

## 7. Caminho: waypoints com comprimento acumulado + setas no chao

```lua
-- comprimentos cumulativos (Dragon Path)
local function buildPath(points)
    local segs, cum = {}, { 0 }
    for i = 1, #points - 1 do
        local delta = points[i + 1] - points[i]
        table.insert(segs, delta)
        cum[i + 1] = cum[i] + delta.Magnitude
    end
    return segs, cum, cum[#cum]
end

local function posAt(points, segs, cum, total, dist, yOverride)
    dist = math.clamp(dist, 0, total)
    for i = 1, #segs do
        if dist <= cum[i + 1] or i == #segs then
            local t = (dist - cum[i]) / math.max(cum[i + 1] - cum[i], 1e-6)
            local p = points[i] + segs[i] * t
            if yOverride then p = Vector3.new(p.X, yOverride, p.Z) end
            return p, i, t   -- i = segmento, t = 0..1 dentro do segmento
        end
    end
    return points[#points], #segs, 1
end

-- setas animadas durante a preparacao (Retro Observers.WaveActive)
task.spawn(function()
    while RoundInfo:GetAttribute("Intermission") and RoundInfo:GetAttribute("Intermission") > 0 do
        local startDist = 0
        while startDist < pathTotal and RoundInfo:GetAttribute("Intermission") > 0 do
            local arrow = makeArrow()             -- Part Neon 1x0.1x2 com seta
            arrow.CFrame = pathCFrame(startDist)
            task.wait(0.25)
            startDist += 6
            arrow:Destroy()
        end
        task.wait(0.5)
    end
end)
```

- **Bezier (Retro/Fish)**: `BezierPath:CalculateUniformCFrame(progress / PathLength)` — se tiver um
  `Path2D`/`BezierPath` pronto no mapa, prefira; senao waypoints com `cum` e interpolacao linear.

---

## 8. Tempos de ataque exatos por marker keyframes (Reverse)

```lua
-- SOMENTE servidor, em task.spawn (pcall + fallback)
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local function loadAnimKeyTimes(animId)
    for attempt = 1, 3 do
        local ok, seq = pcall(function() return KeyframeSequenceProvider:GetKeyframeSequenceAsync(animId) end)
        if ok and seq then
            local out = { Length = 0 }
            for _, kf in ipairs(seq:GetKeyframes()) do
                out.Length = math.max(out.Length, kf.Time)
                if string.match(kf.Name, "^%l+$") then out[kf.Name] = kf.Time end
            end
            return out
        end
        task.wait(0.5)
    end
    return { Length = 0.8, hit = 0.4, ["end"] = 0.8 }
end
-- AttackAnimDelay = (k.hit or 0.4) + 0.1 ; AfterAttackAnimDelay = k.Length - AttackAnimDelay ; LungeDelay = k.jump or 0.1
```

---

## 9. Clonar modelo para preview/ViewportFrame sem quebrar o rig (SpongeBob)

```lua
local function prepareDisplayModel(model, primary)
    primary = primary or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    local parts = {}
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") then
            d.Anchored = (d == primary)
            d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
            d.AudioCanCollide = false; d.Massless = true
            table.insert(parts, d)
        elseif d:IsA("BaseScript") then
            d:Destroy()
        elseif d:IsA("Humanoid") then
            d.EvaluateStateMachine = false
            d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            d.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
            d.RequiresNeck = false
        end
    end
    for _, d in ipairs(parts) do
        if d ~= primary then
            local weld = Instance.new("WeldConstraint")
            weld.Part0, weld.Part1 = primary, d
            weld.Parent = d
        end
    end
    return model
end
-- ViewportFrame: clone em um WorldModel, Camera.CFrame na frente do modelo, luz = Instance.new("PointLight")
```

---

## 10. RemoteFunction com retry e corrida (Reverse `LvlAndGoldAndSP`)

```lua
local function invokeWithRetry(remote, ...)
    while true do
        local ok, result = pcall(function() return remote:InvokeServer(...) end)
        if ok and result ~= nil then return result end
        task.wait(0.5)
        print("Retrying:", remote.Name)
    end
end

-- evita resposta velha sobrescrever a nova (contador de corrida + atributo de trava)
local goldToken = 0
local function refreshGold()
    goldToken += 1
    local myToken = goldToken
    local value = invokeWithRetry(GetGoldInfo)
    local t0 = os.clock()
    while (player:GetAttribute("OwnCratesOpening") or 0) > 0 and os.clock() - t0 < 60 do
        task.wait(0.2)
    end
    if myToken ~= goldToken then return end
    goldLabel.Text = formatNumber(value)
end
```

---

## 11. Formatacao de numeros e textos

```lua
local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi" }
local function formatNumber(n)
    if typeof(n) ~= "number" then return tostring(n) end
    local neg = n < 0; n = math.abs(n)
    local i = 0
    while n >= 1000 and i < #SUFFIXES - 1 do n /= 1000; i += 1 end
    local s = i == 0 and tostring(math.floor(n + 0.5)) or string.format("%.1f%s", n, SUFFIXES[i + 1])
    return neg and ("-" .. s) or s
end

local function formatStat(v)
    local s = string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "")
    return s
end
-- RichText em descricoes: RichText = true; <b>, <font color="#FFE500">, <stroke color="#1b1b1b">
```

---

## 12. Checklist de testes antes de publicar

- [ ] `td_curve_check.py` rodado nas ondas (aspecto 0.6–0.95, sem muro > 1.0).
- [ ] Servidor revalida posicao/pad/dinheiro/limite (testar com RemoteEvent disparado na mao).
- [ ] Sem vazamento entre ondas: `countEnemies() == 0` antes de iniciar a proxima.
- [ ] Inimigo rapido (speed x10) chega no fim no tempo `distancia/speed` (sem travar em quina).
- [ ] Pause/speed nao aceleram timers de spawn (use `os.clock`/`task.wait(dt)` escalado).
- [ ] HUD nao cobre TopbarInset nem a hotbar em mobile (simular `ViewportSize` 844x390).
- [ ] `RunContext`/modo Edit: script roda sem erro no Output ao iniciar o servidor.
