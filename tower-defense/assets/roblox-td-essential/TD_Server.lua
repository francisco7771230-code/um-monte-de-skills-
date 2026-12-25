-- TD_Server: logica autoritativa do Tower Defense (Script em ServerScriptService)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("TD_Config"))
local Remotes = ReplicatedStorage:WaitForChild("TD_Remotes")
local StateEvent = Remotes:WaitForChild("State")
local ActionEvent = Remotes:WaitForChild("Action")

local map = Workspace:WaitForChild("TD_Map")
local padsFolder = map:WaitForChild("TowerPads")
local pointsFolder = map:WaitForChild("PathPoints")
local towersFolder = map:WaitForChild("Towers")
local enemiesFolder = map:WaitForChild("Enemies")
local fxFolder = map:WaitForChild("FX")

-- Limpa restos de uma sessao anterior
for _, folder in ipairs({ towersFolder, enemiesFolder, fxFolder }) do
	for _, child in ipairs(folder:GetChildren()) do
		child:Destroy()
	end
end

--------------------------------------------------------------------------------
-- CAMINHO (waypoints)
--------------------------------------------------------------------------------
local waypointParts = {}
for _, part in ipairs(pointsFolder:GetChildren()) do
	if part:IsA("BasePart") then
		table.insert(waypointParts, part)
	end
end
table.sort(waypointParts, function(a, b)
	return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0)
end)

local segments = {}
local totalLength = 0
for i = 1, #waypointParts - 1 do
	local a = waypointParts[i].Position
	local b = waypointParts[i + 1].Position
	local flat = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local len = flat.Magnitude
	if len > 0.01 then
		table.insert(segments, {
			a = Vector3.new(a.X, 0, a.Z),
			dir = flat / len,
			len = len,
			startDist = totalLength,
		})
		totalLength += len
	end
end

local function posAt(dist, yLevel)
	if #segments == 0 then
		return Vector3.new(0, yLevel, 0), Vector3.new(0, 0, 1)
	end
	dist = math.clamp(dist, 0, totalLength)
	local seg = segments[#segments]
	for _, s in ipairs(segments) do
		if dist <= s.startDist + s.len then
			seg = s
			break
		end
	end
	local t = math.clamp(dist - seg.startDist, 0, seg.len)
	local p = seg.a + seg.dir * t
	return Vector3.new(p.X, yLevel, p.Z), seg.dir
end

--------------------------------------------------------------------------------
-- PADS
--------------------------------------------------------------------------------
local pads = {}
for _, pad in ipairs(padsFolder:GetChildren()) do
	local id = pad:GetAttribute("PadId")
	if type(id) == "string" and id ~= "" and pad:IsA("BasePart") then
		pads[id] = {
			id = id,
			part = pad,
			top = Vector3.new(pad.Position.X, pad.Position.Y + 0.25, pad.Position.Z),
			towerId = nil,
		}
		pad:SetAttribute("Occupied", false)
		pad:SetAttribute("TowerId", "")
	end
end

--------------------------------------------------------------------------------
-- ESTADO DO JOGO (economia compartilhada)
--------------------------------------------------------------------------------
local state = {
	coins = Config.START_COINS,
	lives = Config.START_LIVES,
	wave = 0,
	phase = "intermission", -- intermission | wave | victory | defeat
	timeLeft = Config.INTERMISSION_TIME,
	speed = 1,
}

local enemies = {}
local enemyCounter = 0
local towers = {}
local towerCounter = 0
local selectedTower = {}
local buildSel = {}

local spawnQueue = {}
local spawnIndex = 1
local waveElapsed = 0
local waveScale = { hp = 1, bounty = 1, speed = 1 }

--------------------------------------------------------------------------------
-- HELPERS DE EFEITOS / PARTS
--------------------------------------------------------------------------------
local function newPart(parent, size, cframe, color, material, shape)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end

local function makeTracer(from, to, color, thickness, life)
	local delta = to - from
	local length = delta.Magnitude
	if length < 0.1 then
		return
	end
	local p = newPart(fxFolder, Vector3.new(thickness, thickness, length), CFrame.lookAt(from + delta * 0.5, to), color, Enum.Material.Neon)
	p.Name = "Tracer"
	p.CastShadow = false
	local tw = TweenService:Create(p, TweenInfo.new(life or 0.12), {
		Transparency = 1,
		Size = Vector3.new(thickness * 0.2, thickness * 0.2, length),
	})
	tw:Play()
	task.delay((life or 0.12) + 0.05, function()
		if p and p.Parent then
			p:Destroy()
		end
	end)
end

local function makeExplosion(pos, color, startSize, endSize, duration)
	local p = newPart(fxFolder, Vector3.new(startSize, startSize, startSize), CFrame.new(pos), color, Enum.Material.Neon, Enum.PartType.Ball)
	p.Name = "Explosion"
	p.CastShadow = false
	p.Transparency = 0.15
	local tw = TweenService:Create(p, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(endSize, endSize, endSize),
		Transparency = 1,
	})
	tw:Play()
	task.delay(duration + 0.05, function()
		if p and p.Parent then
			p:Destroy()
		end
	end)
end

local function makeCoinPopup(pos, amount)
	local holder = newPart(fxFolder, Vector3.new(0.2, 0.2, 0.2), CFrame.new(pos), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	holder.Name = "CoinPopup"
	holder.Transparency = 1
	holder.CastShadow = false
	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(90, 26)
	bill.AlwaysOnTop = true
	bill.Parent = holder
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "+R$ " .. tostring(amount)
	label.TextColor3 = Color3.fromRGB(255, 220, 90)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextStrokeTransparency = 0.2
	label.Parent = bill
	TweenService:Create(holder, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = holder.CFrame + Vector3.new(0, 4.5, 0),
	}):Play()
	task.delay(0.45, function()
		if label and label.Parent then
			TweenService:Create(label, TweenInfo.new(0.3), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
	task.delay(0.85, function()
		if holder and holder.Parent then
			holder:Destroy()
		end
	end)
end

--------------------------------------------------------------------------------
-- INIMIGOS
--------------------------------------------------------------------------------
local function updateHealthBar(e)
	if not e.fill then
		return
	end
	local pct = math.clamp(e.hp / e.maxHp, 0, 1)
	e.fill.Size = UDim2.fromScale(pct, 1)
	if pct > 0.5 then
		e.fill.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
	elseif pct > 0.25 then
		e.fill.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
	else
		e.fill.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
	end
end

local function createEnemyModel(e)
	local def = e.def
	local s = e.size
	local model = Instance.new("Model")
	model.Name = "Enemy_" .. e.type

	local bodySize = Vector3.new(2.0 * s, 2.0 * s, 2.0 * s)
	local body = newPart(model, bodySize, CFrame.new(0, 0, 0), def.bodyColor, Enum.Material.SmoothPlastic)
	body.Name = "Body"

	local eyeSize = Vector3.new(0.42 * s, 0.42 * s, 0.12 * s)
	local eyeZ = -(bodySize.Z * 0.5 + 0.04 * s)
	local eyeColor = Color3.fromRGB(245, 245, 255)
	for _, side in ipairs({ -1, 1 }) do
		newPart(model, eyeSize, CFrame.new(side * 0.42 * s, 0.28 * s, eyeZ), eyeColor, Enum.Material.Neon)
		newPart(model, Vector3.new(0.18 * s, 0.18 * s, 0.1 * s), CFrame.new(side * 0.42 * s, 0.28 * s, eyeZ - 0.04 * s), Color3.fromRGB(15, 15, 20), Enum.Material.SmoothPlastic)
	end

	if e.type == "armored" then
		newPart(model, Vector3.new(2.3 * s, 0.55 * s, 2.3 * s), CFrame.new(0, 0.75 * s, 0), def.color, Enum.Material.Metal)
		newPart(model, Vector3.new(0.3 * s, 0.8 * s, 0.3 * s), CFrame.new(-0.65 * s, 1.25 * s, 0), def.color, Enum.Material.Metal)
		newPart(model, Vector3.new(0.3 * s, 0.8 * s, 0.3 * s), CFrame.new(0.65 * s, 1.25 * s, 0), def.color, Enum.Material.Metal)
	elseif e.type == "runner" then
		newPart(model, Vector3.new(0.22 * s, 0.7 * s, 1.2 * s), CFrame.new(0, 1.15 * s, 0), def.color, Enum.Material.SmoothPlastic)
	elseif e.type == "boss" then
		local gold = Color3.fromRGB(255, 200, 70)
		newPart(model, Vector3.new(0.45 * s, 1.1 * s, 0.45 * s), CFrame.new(-0.7 * s, 1.25 * s, 0) * CFrame.Angles(0, 0, math.rad(20)), gold, Enum.Material.Neon)
		newPart(model, Vector3.new(0.45 * s, 1.1 * s, 0.45 * s), CFrame.new(0.7 * s, 1.25 * s, 0) * CFrame.Angles(0, 0, math.rad(-20)), gold, Enum.Material.Neon)
		newPart(model, Vector3.new(1.4 * s, 0.35 * s, 1.4 * s), CFrame.new(0, 1.1 * s, 0), gold, Enum.Material.Neon)
	end

	model.PrimaryPart = body

	local bill = Instance.new("BillboardGui")
	bill.Name = "HealthBar"
	bill.Size = UDim2.fromOffset(64 * s, 8)
	bill.StudsOffsetWorldSpace = Vector3.new(0, 1.55 * s, 0)
	bill.AlwaysOnTop = true
	bill.MaxDistance = 220
	bill.Parent = body

	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	back.BorderSizePixel = 0
	back.Parent = bill
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = back

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
	fill.BorderSizePixel = 0
	fill.Parent = back
	local fc = Instance.new("UICorner")
	fc.CornerRadius = UDim.new(0, 4)
	fc.Parent = fill
	e.fill = fill

	if e.type == "boss" then
		local nameBill = Instance.new("BillboardGui")
		nameBill.Size = UDim2.fromOffset(130, 24)
		nameBill.StudsOffsetWorldSpace = Vector3.new(0, 2.35 * s + 0.1, 0)
		nameBill.AlwaysOnTop = true
		nameBill.MaxDistance = 250
		nameBill.Parent = body
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.fromScale(1, 1)
		tl.BackgroundTransparency = 1
		tl.Text = "CHEFE"
		tl.TextColor3 = Color3.fromRGB(255, 215, 90)
		tl.Font = Enum.Font.GothamBold
		tl.TextScaled = true
		tl.TextStrokeTransparency = 0.15
		tl.Parent = nameBill
	end

	model.Parent = enemiesFolder
	return model
end

local function spawnEnemy(typeKey, scale)
	local def = Config.Enemies[typeKey]
	if not def then
		return
	end
	enemyCounter += 1
	local e = {
		id = enemyCounter,
		type = typeKey,
		def = def,
		maxHp = math.max(1, math.floor(def.hp * scale.hp + 0.5)),
		speed = def.speed * scale.speed,
		bounty = math.max(1, math.floor(def.bounty * scale.bounty + 0.5)),
		leak = def.leak,
		armor = def.armor or 0,
		size = def.size,
		dist = 0,
		slowFactor = 1,
		slowTime = 0,
		dead = false,
		y = 1.45 + (def.size - 1) * 1.05,
	}
	e.hp = e.maxHp
	e.model = createEnemyModel(e)
	local pos, dir = posAt(0, e.y)
	e.pos = pos
	e.dir = dir
	e.model:PivotTo(CFrame.lookAt(pos, pos + dir))
	enemies[e.id] = e
end

local function removeEnemy(e)
	e.dead = true
	enemies[e.id] = nil
	if e.model then
		e.model:Destroy()
		e.model = nil
	end
end

local function killEnemy(e)
	if e.dead then
		return
	end
	state.coins += e.bounty
	local pos = e.pos
	local def = e.def
	removeEnemy(e)
	makeExplosion(pos, def.color, e.size * 0.8, e.size * 3.2, 0.28)
	makeCoinPopup(pos + Vector3.new(0, e.size * 1.4, 0), e.bounty)
end

local function damageEnemy(e, rawDamage, pierceArmor)
	if e.dead then
		return
	end
	local dmg = rawDamage
	if not pierceArmor then
		dmg = dmg * (1 - (e.armor or 0))
	end
	e.hp -= dmg
	if e.hp <= 0 then
		killEnemy(e)
	else
		updateHealthBar(e)
	end
end

local function dealSplash(centerPos, radius, rawDamage, pierceArmor)
	local r2 = radius * radius
	local targets = {}
	for _, e in pairs(enemies) do
		if not e.dead then
			local dx = e.pos.X - centerPos.X
			local dz = e.pos.Z - centerPos.Z
			if dx * dx + dz * dz <= r2 then
				table.insert(targets, e)
			end
		end
	end
	for _, e in ipairs(targets) do
		damageEnemy(e, rawDamage, pierceArmor)
	end
end

local function applyFrost(centerPos, radius, rawDamage, slowFactor, slowDuration)
	local r2 = radius * radius
	local targets = {}
	for _, e in pairs(enemies) do
		if not e.dead then
			local dx = e.pos.X - centerPos.X
			local dz = e.pos.Z - centerPos.Z
			if dx * dx + dz * dz <= r2 then
				table.insert(targets, e)
			end
		end
	end
	for _, e in ipairs(targets) do
		if not e.dead then
			damageEnemy(e, rawDamage, false)
			if not e.dead then
				if e.slowTime > 0 then
					e.slowFactor = math.min(e.slowFactor, slowFactor)
					e.slowTime = math.max(e.slowTime, slowDuration)
				else
					e.slowFactor = slowFactor
					e.slowTime = slowDuration
				end
			end
		end
	end
end

--------------------------------------------------------------------------------
-- TORRES
--------------------------------------------------------------------------------
local function createTowerVisual(typeKey, pos)
	local def = Config.Towers[typeKey]
	local model = Instance.new("Model")
	model.Name = "Tower_" .. typeKey

	local base = newPart(model, Vector3.new(0.7, 3.8, 3.8), CFrame.new(pos + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(40, 48, 66), Enum.Material.Slate, Enum.PartType.Cylinder)
	base.Name = "Base"

	local turret
	local turretOffset = 0.7
	local turretY = 2.65

	if typeKey == "blaster" then
		newPart(model, Vector3.new(2.0, 1.6, 2.0), CFrame.new(pos + Vector3.new(0, 1.5, 0)), Color3.fromRGB(45, 110, 220), Enum.Material.SmoothPlastic)
		newPart(model, Vector3.new(0.4, 2.4, 2.4), CFrame.new(pos + Vector3.new(0, 2.4, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(30, 70, 160), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		turret = newPart(model, Vector3.new(0.6, 0.6, 3.0), CFrame.new(pos + Vector3.new(0, 2.65, 0)), Color3.fromRGB(120, 190, 255), Enum.Material.Neon)
		turretOffset = 0.7
		turretY = 2.65
	elseif typeKey == "cannon" then
		newPart(model, Vector3.new(3.0, 1.4, 3.0), CFrame.new(pos + Vector3.new(0, 1.35, 0)), Color3.fromRGB(190, 90, 30), Enum.Material.Metal)
		turret = newPart(model, Vector3.new(1.35, 1.15, 3.4), CFrame.new(pos + Vector3.new(0, 2.45, 0)), Color3.fromRGB(255, 140, 50), Enum.Material.Metal)
		turretOffset = 0.85
		turretY = 2.45
	elseif typeKey == "frost" then
		newPart(model, Vector3.new(1.6, 2.2, 1.6), CFrame.new(pos + Vector3.new(0, 1.6, 0)), Color3.fromRGB(130, 205, 245), Enum.Material.Ice)
		newPart(model, Vector3.new(1.6, 0.8, 1.6), CFrame.new(pos + Vector3.new(0, 3.1, 0)), Color3.fromRGB(190, 240, 255), Enum.Material.Neon)
		turret = newPart(model, Vector3.new(0.75, 0.75, 2.2), CFrame.new(pos + Vector3.new(0, 2.3, 0)), Color3.fromRGB(170, 235, 255), Enum.Material.Neon)
		turretOffset = 0.6
		turretY = 2.3
	else
		newPart(model, Vector3.new(1.4, 2.6, 1.4), CFrame.new(pos + Vector3.new(0, 2.0, 0)), Color3.fromRGB(55, 70, 90), Enum.Material.Metal)
		newPart(model, Vector3.new(0.5, 1.6, 1.6), CFrame.new(pos + Vector3.new(0, 3.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(35, 45, 60), Enum.Material.Metal, Enum.PartType.Cylinder)
		turret = newPart(model, Vector3.new(0.32, 0.32, 4.8), CFrame.new(pos + Vector3.new(0, 3.45, 0)), Color3.fromRGB(120, 255, 220), Enum.Material.Neon)
		turretOffset = 1.5
		turretY = 3.45
	end

	turret.Name = "Turret"
	model.PrimaryPart = base
	model.Parent = towersFolder

	local bill = Instance.new("BillboardGui")
	bill.Name = "LevelTag"
	bill.Size = UDim2.fromOffset(70, 22)
	bill.StudsOffsetWorldSpace = Vector3.new(0, 6.0, 0)
	bill.AlwaysOnTop = true
	bill.MaxDistance = 250
	bill.Parent = base
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = "Nv 1"
	lbl.TextColor3 = Color3.fromRGB(255, 235, 150)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextScaled = true
	lbl.TextStrokeTransparency = 0.25
	lbl.Parent = bill

	return model, turret, turretOffset, turretY, lbl
end

local function getTowerLevel(tower)
	return tower.def.levels[tower.level]
end

local function aimTurret(tower, targetPos)
	local flat = Vector3.new(targetPos.X - tower.pos.X, 0, targetPos.Z - tower.pos.Z)
	if flat.Magnitude < 0.05 then
		return
	end
	local dir = flat.Unit
	local headPos = Vector3.new(tower.pos.X, tower.pos.Y + tower.turretY, tower.pos.Z)
	local center = headPos + dir * tower.turretOffset
	tower.turret.CFrame = CFrame.lookAt(center, center + dir)
end

local function findTarget(tower)
	local best = nil
	local bestVal = nil
	local r2 = tower.range * tower.range
	local mode = tower.targetMode
	for _, e in pairs(enemies) do
		if not e.dead then
			local dx = e.pos.X - tower.pos.X
			local dz = e.pos.Z - tower.pos.Z
			local d2 = dx * dx + dz * dz
			if d2 <= r2 then
				local val
				if mode == "first" then
					val = e.dist
				elseif mode == "last" then
					val = -e.dist
				elseif mode == "strongest" then
					val = e.hp
				elseif mode == "weakest" then
					val = -e.hp
				else
					val = -d2
				end
				if best == nil or val > bestVal then
					best = e
					bestVal = val
				end
			end
		end
	end
	return best
end

local function fireTower(tower, target, lv)
	local dir = Vector3.new(target.pos.X - tower.pos.X, 0, target.pos.Z - tower.pos.Z)
	if dir.Magnitude < 0.05 then
		dir = Vector3.new(0, 0, 1)
	else
		dir = dir.Unit
	end
	local muzzle = Vector3.new(tower.pos.X, tower.pos.Y + tower.turretY, tower.pos.Z) + dir * (tower.turretOffset + 0.8 + (lv.splash and 0.3 or 0))
	local to = target.pos
	local pierce = tower.def.pierceArmor == true

	if tower.typeKey == "cannon" then
		makeTracer(muzzle, to, Color3.fromRGB(255, 170, 70), 0.5, 0.14)
		makeExplosion(to, Color3.fromRGB(255, 150, 60), 1.0, (lv.splash or 7) * 1.05, 0.3)
		dealSplash(to, lv.splash or 7, lv.damage, pierce)
	elseif tower.typeKey == "frost" then
		makeTracer(muzzle, to, Color3.fromRGB(150, 230, 255), 0.3, 0.12)
		makeExplosion(to, Color3.fromRGB(130, 220, 255), 0.8, (lv.splash or 5) * 0.95, 0.25)
		applyFrost(to, lv.splash or 5, lv.damage, lv.slow or 0.6, lv.slowDuration or 1.6)
	elseif tower.typeKey == "sniper" then
		makeTracer(muzzle, to, Color3.fromRGB(140, 255, 225), 0.2, 0.14)
		makeExplosion(to, Color3.fromRGB(140, 255, 225), 0.5, 2.0, 0.16)
		damageEnemy(target, lv.damage, true)
	else
		makeTracer(muzzle, to, Color3.fromRGB(120, 190, 255), 0.32, 0.09)
		makeExplosion(to, Color3.fromRGB(120, 190, 255), 0.5, 1.7, 0.14)
		damageEnemy(target, lv.damage, pierce)
	end
end

local function updateTowers(dt)
	for _, tower in pairs(towers) do
		local target = findTarget(tower)
		if target then
			aimTurret(tower, target.pos)
		end
		tower.cooldown -= dt
		if tower.cooldown < 0 then
			tower.cooldown = 0
		end
		if target and tower.cooldown <= 0 then
			fireTower(tower, target, getTowerLevel(tower))
			tower.cooldown = tower.cooldownTime
		end
	end
end

--------------------------------------------------------------------------------
-- ACOES DE JOGO
--------------------------------------------------------------------------------
local function countEnemies()
	local n = 0
	for _, e in pairs(enemies) do
		if not e.dead then
			n += 1
		end
	end
	return n
end

local function towerDetails(tower)
	local def = tower.def
	local lv = getTowerLevel(tower)
	local extra = ""
	if tower.typeKey == "cannon" then
		extra = string.format("Area: %.1f studs", lv.splash or 7)
	elseif tower.typeKey == "frost" then
		extra = string.format("Lentidao: -%d%% por %.1fs", math.floor((1 - (lv.slow or 0.6)) * 100 + 0.5), lv.slowDuration or 1.6)
	elseif tower.typeKey == "sniper" then
		extra = "Ignora armadura"
	end
	local nextLv = def.levels[tower.level + 1]
	return {
		id = tower.id,
		typeKey = tower.typeKey,
		name = def.name,
		level = tower.level,
		maxLevel = Config.MAX_LEVEL,
		damage = lv.damage,
		range = lv.range,
		cooldown = lv.cooldown,
		pos = tower.pos,
		extra = extra,
		upgradeCost = nextLv and nextLv.cost or nil,
		sellValue = math.floor(tower.totalSpent * Config.SELL_REFUND),
		targetMode = tower.targetMode,
		targetLabel = Config.TargetLabels[tower.targetMode] or tower.targetMode,
	}
end

local function broadcastState()
	ReplicatedStorage:SetAttribute("TD_Coins", state.coins)
	ReplicatedStorage:SetAttribute("TD_Lives", state.lives)
	ReplicatedStorage:SetAttribute("TD_Wave", state.wave)
	ReplicatedStorage:SetAttribute("TD_Phase", state.phase)
	ReplicatedStorage:SetAttribute("TD_Enemies", countEnemies())

	local displayWave
	if state.phase == "victory" or state.phase == "defeat" then
		displayWave = state.wave
	elseif state.phase == "wave" then
		displayWave = state.wave
	else
		displayWave = math.min(state.wave + 1, Config.TOTAL_WAVES)
	end

	local preview = ""
	if state.phase == "intermission" then
		local nextWave = state.wave + 1
		if nextWave <= Config.TOTAL_WAVES then
			preview = "Proxima: " .. Config.getWavePreview(nextWave)
		end
	elseif state.phase == "wave" then
		preview = "Em andamento: " .. Config.getWavePreview(state.wave)
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		local selId = selectedTower[plr]
		local sel = nil
		if selId and towers[selId] then
			sel = towerDetails(towers[selId])
		else
			selectedTower[plr] = nil
		end
		StateEvent:FireClient(plr, {
			coins = state.coins,
			lives = state.lives,
			wave = displayWave,
			currentWave = state.wave,
			totalWaves = Config.TOTAL_WAVES,
			phase = state.phase,
			timeLeft = state.timeLeft,
			speed = state.speed,
			preview = preview,
			selected = sel,
			buildSelection = buildSel[plr],
			enemiesAlive = countEnemies(),
		})
	end
end

local function startWave()
	if state.phase ~= "intermission" then
		return
	end
	if state.wave >= Config.TOTAL_WAVES then
		return
	end
	state.wave += 1
	state.phase = "wave"
	state.timeLeft = 0
	waveElapsed = 0
	spawnQueue = {}
	spawnIndex = 1
	waveScale = Config.getWaveScale(state.wave)
	local waveDef = Config.Waves[state.wave]
	local t = 0
	for _, group in ipairs(waveDef.groups) do
		for _ = 1, group.count do
			table.insert(spawnQueue, { type = group.type, time = t })
			t += group.spacing
		end
		t += 0.8
	end
	broadcastState()
end

local function finishWave()
	local waveDef = Config.Waves[state.wave]
	state.coins += waveDef.bonus or 0
	spawnQueue = {}
	spawnIndex = 1
	if state.wave >= Config.TOTAL_WAVES then
		state.phase = "victory"
		state.timeLeft = 0
		makeExplosion(Vector3.new(0, 4, 0), Color3.fromRGB(255, 220, 90), 2.0, 18.0, 0.6)
	else
		state.phase = "intermission"
		state.timeLeft = Config.INTERMISSION_TIME
	end
	broadcastState()
end

local function triggerDefeat()
	if state.phase == "defeat" or state.phase == "victory" then
		return
	end
	state.phase = "defeat"
	state.timeLeft = 0
	spawnQueue = {}
	spawnIndex = 1
	for _, e in pairs(enemies) do
		e.dead = true
		if e.model then
			e.model:Destroy()
			e.model = nil
		end
	end
	enemies = {}
	broadcastState()
end

local function leakEnemy(e)
	if e.dead then
		return
	end
	state.lives = math.max(0, state.lives - e.leak)
	local pos = e.pos
	removeEnemy(e)
	makeExplosion(pos, Color3.fromRGB(255, 60, 60), 1.0, 4.0, 0.3)
	if state.lives <= 0 and state.phase == "wave" then
		triggerDefeat()
	end
end

local function updateEnemies(dt)
	local toLeak = {}
	for _, e in pairs(enemies) do
		if not e.dead then
			local sp = e.speed
			if e.slowTime > 0 then
				e.slowTime -= dt
				if e.slowTime > 0 then
					sp = sp * e.slowFactor
				end
			end
			e.dist += sp * dt
			if e.dist >= totalLength then
				table.insert(toLeak, e)
			else
				local pos, dir = posAt(e.dist, e.y)
				e.pos = pos
				e.dir = dir
				e.model:PivotTo(CFrame.lookAt(pos, pos + dir))
			end
		end
	end
	for _, e in ipairs(toLeak) do
		leakEnemy(e)
	end
end

local function updateSpawner(dt)
	waveElapsed += dt
	while spawnIndex <= #spawnQueue and spawnQueue[spawnIndex].time <= waveElapsed do
		local item = spawnQueue[spawnIndex]
		spawnIndex += 1
		if state.phase == "wave" then
			spawnEnemy(item.type, waveScale)
		end
	end
end

local function attemptBuild(player, padId, typeKey)
	local pad = pads[padId]
	if not pad or pad.towerId then
		return
	end
	local def = Config.Towers[typeKey]
	if not def then
		return
	end
	local cost = def.levels[1].cost
	if state.coins < cost then
		return
	end
	state.coins -= cost
	towerCounter += 1
	local model, turret, turretOffset, turretY, lbl = createTowerVisual(typeKey, pad.top)
	local tower = {
		id = towerCounter,
		typeKey = typeKey,
		def = def,
		level = 1,
		padId = padId,
		pos = pad.top,
		model = model,
		turret = turret,
		turretOffset = turretOffset,
		turretY = turretY,
		range = def.levels[1].range,
		cooldown = 0,
		cooldownTime = def.levels[1].cooldown,
		targetMode = "first",
		totalSpent = cost,
		levelLabel = lbl,
	}
	towers[tower.id] = tower
	pad.towerId = tower.id
	pad.part:SetAttribute("Occupied", true)
	pad.part:SetAttribute("TowerId", tostring(tower.id))
	selectedTower[player] = tower.id
	buildSel[player] = nil
	makeExplosion(pad.top + Vector3.new(0, 1.5, 0), def.color, 1.0, 3.5, 0.25)
	broadcastState()
end

local function upgradeTower(player, towerId)
	local tower = towers[tonumber(towerId) or towerId]
	if not tower then
		return
	end
	if tower.level >= Config.MAX_LEVEL then
		return
	end
	local nextLv = tower.def.levels[tower.level + 1]
	if not nextLv or state.coins < nextLv.cost then
		return
	end
	state.coins -= nextLv.cost
	tower.totalSpent += nextLv.cost
	tower.level += 1
	tower.range = nextLv.range
	tower.cooldownTime = nextLv.cooldown
	tower.cooldown = math.min(tower.cooldown, nextLv.cooldown)
	if tower.levelLabel then
		tower.levelLabel.Text = "Nv " .. tostring(tower.level)
	end
	makeExplosion(tower.pos + Vector3.new(0, 2.2, 0), tower.def.color, 1.0, 3.8, 0.28)
	selectedTower[player] = tower.id
	broadcastState()
end

local function sellTower(player, towerId)
	local id = tonumber(towerId) or towerId
	local tower = towers[id]
	if not tower then
		return
	end
	local refund = math.floor(tower.totalSpent * Config.SELL_REFUND)
	state.coins += refund
	local pad = pads[tower.padId]
	if pad then
		pad.towerId = nil
		pad.part:SetAttribute("Occupied", false)
		pad.part:SetAttribute("TowerId", "")
	end
	if tower.model then
		tower.model:Destroy()
	end
	towers[id] = nil
	for plr, sel in pairs(selectedTower) do
		if sel == id then
			selectedTower[plr] = nil
		end
	end
	makeCoinPopup(tower.pos + Vector3.new(0, 3, 0), refund)
	broadcastState()
end

local function cycleTarget(player, towerId)
	local tower = towers[tonumber(towerId) or towerId]
	if not tower then
		return
	end
	local modes = Config.TargetModes
	local idx = 1
	for i, mode in ipairs(modes) do
		if mode == tower.targetMode then
			idx = i
			break
		end
	end
	idx = (idx % #modes) + 1
	tower.targetMode = modes[idx]
	broadcastState()
end

local function restartGame()
	for _, tower in pairs(towers) do
		if tower.model then
			tower.model:Destroy()
		end
		local pad = pads[tower.padId]
		if pad then
			pad.towerId = nil
			pad.part:SetAttribute("Occupied", false)
			pad.part:SetAttribute("TowerId", "")
		end
	end
	towers = {}
	for id, e in pairs(enemies) do
		e.dead = true
		if e.model then
			e.model:Destroy()
			e.model = nil
		end
	end
	enemies = {}
	for _, folder in ipairs({ fxFolder, enemiesFolder }) do
		for _, child in ipairs(folder:GetChildren()) do
			child:Destroy()
		end
	end
	spawnQueue = {}
	spawnIndex = 1
	waveElapsed = 0
	state.coins = Config.START_COINS
	state.lives = Config.START_LIVES
	state.wave = 0
	state.phase = "intermission"
	state.timeLeft = Config.INTERMISSION_TIME
	state.speed = 1
	for plr in pairs(selectedTower) do
		selectedTower[plr] = nil
	end
	for plr in pairs(buildSel) do
		buildSel[plr] = nil
	end
	broadcastState()
end

--------------------------------------------------------------------------------
-- LOOP PRINCIPAL
--------------------------------------------------------------------------------
RunService.Heartbeat:Connect(function(dtRaw)
	local dt = math.min(dtRaw, 0.1) * state.speed
	if state.phase == "intermission" then
		state.timeLeft = math.max(0, state.timeLeft - dt)
		if state.timeLeft <= 0 and state.wave < Config.TOTAL_WAVES then
			startWave()
		end
	elseif state.phase == "wave" then
		updateEnemies(dt)
		if state.phase == "wave" then
			updateSpawner(dt)
		end
		if state.phase == "wave" then
			updateTowers(dt)
		end
		if state.phase == "wave" and spawnIndex > #spawnQueue and next(enemies) == nil then
			finishWave()
		end
	end
end)

task.spawn(function()
	while true do
		broadcastState()
		task.wait(0.15)
	end
end)

--------------------------------------------------------------------------------
-- REMOTES
--------------------------------------------------------------------------------
ActionEvent.OnServerEvent:Connect(function(player, action, payload)
	if type(action) ~= "string" then
		return
	end
	if action == "selectBuild" then
		if type(payload) == "string" and Config.Towers[payload] then
			buildSel[player] = payload
			selectedTower[player] = nil
		else
			buildSel[player] = nil
		end
		broadcastState()
	elseif action == "padClick" then
		if type(payload) ~= "string" then
			return
		end
		local pad = pads[payload]
		if not pad then
			return
		end
		if pad.towerId and towers[pad.towerId] then
			selectedTower[player] = pad.towerId
			buildSel[player] = nil
		else
			local sel = buildSel[player]
			if sel then
				attemptBuild(player, payload, sel)
			end
		end
		broadcastState()
	elseif action == "upgrade" then
		upgradeTower(player, payload)
	elseif action == "sell" then
		sellTower(player, payload)
	elseif action == "target" then
		cycleTarget(player, payload)
	elseif action == "startWave" then
		if state.phase == "intermission" then
			local bonus = math.floor(state.timeLeft * Config.EARLY_CALL_BONUS_PER_SEC)
			if bonus > 0 then
				state.coins += bonus
			end
			startWave()
		end
	elseif action == "toggleSpeed" then
		state.speed = (state.speed == 1) and 2 or 1
		broadcastState()
	elseif action == "restart" then
		if state.phase == "victory" or state.phase == "defeat" then
			restartGame()
		end
	elseif action == "deselect" then
		selectedTower[player] = nil
		buildSel[player] = nil
		broadcastState()
	end
end)

Players.PlayerAdded:Connect(function(plr)
	buildSel[plr] = nil
	selectedTower[plr] = nil
	task.wait(0.2)
	broadcastState()
end)

Players.PlayerRemoving:Connect(function(plr)
	buildSel[plr] = nil
	selectedTower[plr] = nil
end)

print("[TD] Servidor iniciado. Waypoints: " .. tostring(#waypointParts) .. " | Comprimento: " .. tostring(math.floor(totalLength)) .. " | Pads: " .. tostring(#padsFolder:GetChildren()))
