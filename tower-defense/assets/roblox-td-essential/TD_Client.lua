-- TD_Client: interface, camera e interacao (LocalScript em StarterPlayerScripts)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Config = require(ReplicatedStorage:WaitForChild("TD_Config"))
local remotes = ReplicatedStorage:WaitForChild("TD_Remotes")
local stateEvent = remotes:WaitForChild("State")
local actionEvent = remotes:WaitForChild("Action")

local mouse = player:GetMouse()
local camera = workspace.CurrentCamera

local function fire(action, payload)
	actionEvent:FireServer(action, payload)
end

local currentState = {
	coins = Config.START_COINS,
	lives = Config.START_LIVES,
	wave = 1,
	currentWave = 0,
	totalWaves = Config.TOTAL_WAVES,
	phase = "intermission",
	timeLeft = Config.INTERMISSION_TIME,
	speed = 1,
	preview = "",
	selected = nil,
	buildSelection = nil,
	enemiesAlive = 0,
}

--------------------------------------------------------------------------------
-- PALETA E HELPERS DE UI
--------------------------------------------------------------------------------
local C = {
	bg = Color3.fromRGB(17, 24, 39),
	panel = Color3.fromRGB(15, 23, 42),
	panel2 = Color3.fromRGB(30, 41, 59),
	panel3 = Color3.fromRGB(51, 65, 85),
	accent = Color3.fromRGB(56, 189, 248),
	gold = Color3.fromRGB(250, 204, 21),
	green = Color3.fromRGB(34, 197, 94),
	greenDark = Color3.fromRGB(22, 101, 52),
	red = Color3.fromRGB(239, 68, 68),
	redDark = Color3.fromRGB(127, 29, 29),
	blue = Color3.fromRGB(37, 99, 235),
	text = Color3.fromRGB(241, 245, 249),
	muted = Color3.fromRGB(148, 163, 184),
}

local function addCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 10)
	c.Parent = parent
	return c
end

local function addStroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1.5
	s.Transparency = transparency or 0
	s.Parent = parent
	return s
end

local function makePanel(parent, size, position, anchor, zIndex)
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = position
	if anchor then
		f.AnchorPoint = anchor
	end
	f.BackgroundColor3 = C.panel
	f.BackgroundTransparency = 0.06
	f.BorderSizePixel = 0
	f.Active = true
	f.ZIndex = zIndex or 5
	f.Parent = parent
	addCorner(f, 12)
	addStroke(f, Color3.fromRGB(71, 85, 105), 1.5, 0.35)
	return f
end

local function makeLabel(parent, text, size, position, color, font, textSize, alignment)
	local l = Instance.new("TextLabel")
	l.Text = text
	l.Size = size
	l.Position = position
	l.BackgroundTransparency = 1
	l.TextColor3 = color or C.text
	l.Font = font or Enum.Font.Gotham
	l.TextSize = textSize or 14
	l.TextXAlignment = alignment or Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.Parent = parent
	return l
end

local function makeButton(parent, text, size, position, bg, textColor, fontSize)
	local b = Instance.new("TextButton")
	b.Text = text
	b.Size = size
	b.Position = position
	b.BackgroundColor3 = bg or C.accent
	b.TextColor3 = textColor or C.text
	b.Font = Enum.Font.GothamBold
	b.TextSize = fontSize or 15
	b.AutoButtonColor = true
	b.BorderSizePixel = 0
	b.Parent = parent
	addCorner(b, 10)
	addStroke(b, Color3.fromRGB(255, 255, 255), 1, 0.82)
	return b
end

--------------------------------------------------------------------------------
-- CONSTRUCAO DA INTERFACE
--------------------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "TD_GUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 5
gui.Parent = playerGui

-- Captura cliques no cenario (fica atras dos paineis)
local clickCatcher = Instance.new("TextButton")
clickCatcher.Name = "ClickCatcher"
clickCatcher.Size = UDim2.fromScale(1, 1)
clickCatcher.BackgroundTransparency = 1
clickCatcher.Text = ""
clickCatcher.AutoButtonColor = false
clickCatcher.ZIndex = 1
clickCatcher.Parent = gui

-- ---------------- Cartoes de status (topo esquerdo) ----------------
local function makeStatCard(x, letter, caption, valueColor)
	local card = makePanel(gui, UDim2.fromOffset(176, 64), UDim2.fromOffset(x, 14), nil, 5)
	local icon = Instance.new("Frame")
	icon.Size = UDim2.fromOffset(40, 40)
	icon.Position = UDim2.fromOffset(12, 12)
	icon.BackgroundColor3 = valueColor
	icon.BackgroundTransparency = 0.82
	icon.BorderSizePixel = 0
	icon.Parent = card
	addCorner(icon, 20)
	local iconLabel = makeLabel(icon, letter, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), valueColor, Enum.Font.GothamBold, 19, Enum.TextXAlignment.Center)
	iconLabel.Size = UDim2.fromScale(1, 1)
	local value = makeLabel(card, "0", UDim2.fromOffset(100, 28), UDim2.fromOffset(60, 7), C.text, Enum.Font.GothamBold, 22)
	local cap = makeLabel(card, caption, UDim2.fromOffset(100, 16), UDim2.fromOffset(60, 36), C.muted, Enum.Font.GothamBold, 10)
	return value, cap
end

local coinValue = makeStatCard(14, "R$", "MOEDAS", C.gold)
local livesValue = makeStatCard(198, "V", "VIDAS", C.red)
local waveValue = makeStatCard(382, "O", "ONDA", C.accent)

-- ---------------- Painel da onda (topo direito) ----------------
local wavePanel = makePanel(gui, UDim2.fromOffset(372, 158), UDim2.new(1, -14, 0, 14), Vector2.new(1, 0), 5)
local statusLabel = makeLabel(wavePanel, "Proxima onda em 20s", UDim2.fromOffset(250, 28), UDim2.fromOffset(16, 10), C.text, Enum.Font.GothamBold, 18)
local speedBtn = makeButton(wavePanel, "1x", UDim2.fromOffset(64, 30), UDim2.fromOffset(292, 9), C.panel2, C.text, 15)
local previewLabel = makeLabel(wavePanel, "", UDim2.fromOffset(340, 42), UDim2.fromOffset(16, 42), C.muted, Enum.Font.Gotham, 13)
previewLabel.TextWrapped = true
previewLabel.TextYAlignment = Enum.TextYAlignment.Top
local startBtn = makeButton(wavePanel, "CHAMAR ONDA", UDim2.fromOffset(340, 40), UDim2.fromOffset(16, 104), C.green, C.text, 16)

-- ---------------- Barra de construcao (embaixo) ----------------
local cardWidth, cardGap, cardHeight = 168, 10, 96
local barWidth = #Config.TowerOrder * cardWidth + (#Config.TowerOrder - 1) * cardGap
local buildBar = Instance.new("Frame")
buildBar.Name = "BuildBar"
buildBar.Size = UDim2.fromOffset(barWidth, cardHeight)
buildBar.Position = UDim2.new(0.5, 0, 1, -14)
buildBar.AnchorPoint = Vector2.new(0.5, 1)
buildBar.BackgroundTransparency = 1
buildBar.Active = true
buildBar.ZIndex = 5
buildBar.Parent = gui

local hintLabel = makeLabel(gui, "", UDim2.fromOffset(760, 24), UDim2.new(0.5, 0, 1, -116), C.muted, Enum.Font.Gotham, 13, Enum.TextXAlignment.Center)
hintLabel.AnchorPoint = Vector2.new(0.5, 1)
hintLabel.Active = true
hintLabel.ZIndex = 5

local cards = {}
for i, key in ipairs(Config.TowerOrder) do
	local def = Config.Towers[key]
	local btn = Instance.new("TextButton")
	btn.Name = "Card_" .. key
	btn.Size = UDim2.fromOffset(cardWidth, cardHeight)
	btn.Position = UDim2.fromOffset((i - 1) * (cardWidth + cardGap), 0)
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = C.panel2
	btn.BorderSizePixel = 0
	btn.Parent = buildBar
	addCorner(btn, 12)
	local st = addStroke(btn, Color3.fromRGB(71, 85, 105), 1.2, 0.45)
	local nm = makeLabel(btn, def.name, UDim2.fromOffset(112, 24), UDim2.fromOffset(12, 8), C.text, Enum.Font.GothamBold, 17)
	local role = makeLabel(btn, def.role, UDim2.fromOffset(132, 18), UDim2.fromOffset(12, 33), C.muted, Enum.Font.Gotham, 12)
	local cost = makeLabel(btn, "R$ " .. tostring(def.levels[1].cost), UDim2.fromOffset(120, 22), UDim2.fromOffset(12, 64), C.gold, Enum.Font.GothamBold, 15)
	local hk = makeLabel(btn, def.hotkey, UDim2.fromOffset(24, 22), UDim2.fromOffset(cardWidth - 32, 8), C.muted, Enum.Font.GothamBold, 12, Enum.TextXAlignment.Center)
	hk.BackgroundTransparency = 0
	hk.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
	addCorner(hk, 6)
	cards[key] = { button = btn, stroke = st, name = nm, role = role, cost = cost, hotkey = hk }
	btn.MouseButton1Click:Connect(function()
		if currentState.phase == "victory" or currentState.phase == "defeat" then
			return
		end
		if currentState.buildSelection == key then
			fire("selectBuild", nil)
		else
			fire("selectBuild", key)
		end
	end)
end

-- ---------------- Painel da torre selecionada (direita) ----------------
local towerPanel = makePanel(gui, UDim2.fromOffset(306, 288), UDim2.new(1, -14, 0.5, 20), Vector2.new(1, 0.5), 5)
towerPanel.Visible = false
local tpTitle = makeLabel(towerPanel, "Blaster", UDim2.fromOffset(274, 26), UDim2.fromOffset(16, 10), C.text, Enum.Font.GothamBold, 19)
local tpLevel = makeLabel(towerPanel, "Nivel 1/4", UDim2.fromOffset(274, 18), UDim2.fromOffset(16, 37), C.muted, Enum.Font.GothamBold, 12)
local tpStats = makeLabel(towerPanel, "", UDim2.fromOffset(274, 40), UDim2.fromOffset(16, 58), C.text, Enum.Font.Gotham, 13)
tpStats.TextWrapped = true
tpStats.TextYAlignment = Enum.TextYAlignment.Top
local tpExtra = makeLabel(towerPanel, "", UDim2.fromOffset(274, 18), UDim2.fromOffset(16, 100), C.accent, Enum.Font.Gotham, 12)
local upgradeBtn = makeButton(towerPanel, "MELHORAR", UDim2.fromOffset(274, 42), UDim2.fromOffset(16, 128), C.green, C.text, 15)
local targetBtn = makeButton(towerPanel, "ALVO: PRIMEIRO", UDim2.fromOffset(274, 38), UDim2.fromOffset(16, 178), C.blue, C.text, 14)
local sellBtn = makeButton(towerPanel, "VENDER", UDim2.fromOffset(274, 40), UDim2.fromOffset(16, 224), C.redDark, C.text, 15)

-- ---------------- Overlay de fim de jogo ----------------
local overlayBg = Instance.new("TextButton")
overlayBg.Name = "EndOverlay"
overlayBg.Size = UDim2.fromScale(1, 1)
overlayBg.BackgroundColor3 = Color3.fromRGB(2, 6, 23)
overlayBg.BackgroundTransparency = 0.45
overlayBg.Text = ""
overlayBg.AutoButtonColor = false
overlayBg.Visible = false
overlayBg.ZIndex = 20
overlayBg.Parent = gui

local overlayPanel = makePanel(overlayBg, UDim2.fromOffset(480, 290), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5), 21)
overlayPanel.BackgroundTransparency = 0.02
local overlayTitle = makeLabel(overlayPanel, "VITORIA!", UDim2.fromOffset(440, 56), UDim2.fromOffset(20, 22), C.green, Enum.Font.GothamBold, 42, Enum.TextXAlignment.Center)
local overlaySub = makeLabel(overlayPanel, "", UDim2.fromOffset(440, 56), UDim2.fromOffset(20, 88), C.text, Enum.Font.Gotham, 16, Enum.TextXAlignment.Center)
overlaySub.TextWrapped = true
local overlayInfo = makeLabel(overlayPanel, "", UDim2.fromOffset(440, 24), UDim2.fromOffset(20, 148), C.muted, Enum.Font.Gotham, 13, Enum.TextXAlignment.Center)
local restartBtn = makeButton(overlayPanel, "JOGAR NOVAMENTE", UDim2.fromOffset(240, 46), UDim2.fromOffset(120, 208), C.green, C.text, 16)

restartBtn.MouseButton1Click:Connect(function()
	fire("restart")
end)
startBtn.MouseButton1Click:Connect(function()
	if currentState.phase == "intermission" then
		fire("startWave")
	end
end)
speedBtn.MouseButton1Click:Connect(function()
	fire("toggleSpeed")
end)
upgradeBtn.MouseButton1Click:Connect(function()
	local sel = currentState.selected
	if sel and sel.upgradeCost then
		fire("upgrade", sel.id)
	end
end)
targetBtn.MouseButton1Click:Connect(function()
	local sel = currentState.selected
	if sel then
		fire("target", sel.id)
	end
end)
sellBtn.MouseButton1Click:Connect(function()
	local sel = currentState.selected
	if sel then
		fire("sell", sel.id)
	end
end)

--------------------------------------------------------------------------------
-- ATUALIZACAO VISUAL
--------------------------------------------------------------------------------
local function refresh()
	local s = currentState
	coinValue.Text = tostring(s.coins)
	livesValue.Text = tostring(s.lives)
	waveValue.Text = tostring(s.wave) .. "/" .. tostring(s.totalWaves)
	speedBtn.Text = tostring(s.speed) .. "x"

	local phase = s.phase
	local timeLeft = math.ceil(s.timeLeft)
	if phase == "intermission" then
		statusLabel.Text = "Proxima onda em " .. tostring(timeLeft) .. "s"
		local bonus = math.floor(s.timeLeft * Config.EARLY_CALL_BONUS_PER_SEC)
		startBtn.Text = "CHAMAR ONDA" .. (bonus > 0 and ("  (+R$ " .. tostring(bonus) .. ")") or "")
		startBtn.BackgroundColor3 = C.green
	elseif phase == "wave" then
		statusLabel.Text = "Onda " .. tostring(s.currentWave) .. "/" .. tostring(s.totalWaves) .. " em andamento"
		startBtn.Text = "ONDA EM ANDAMENTO"
		startBtn.BackgroundColor3 = C.panel3
	elseif phase == "victory" then
		statusLabel.Text = "VITORIA!"
		startBtn.Text = "VOCE VENCEU!"
		startBtn.BackgroundColor3 = C.greenDark
	else
		statusLabel.Text = "DERROTA!"
		startBtn.Text = "FIM DE JOGO"
		startBtn.BackgroundColor3 = C.redDark
	end
	previewLabel.Text = s.preview ~= "" and s.preview or "..."

	-- cartoes de construcao
	for _, key in ipairs(Config.TowerOrder) do
		local def = Config.Towers[key]
		local card = cards[key]
		local cost = def.levels[1].cost
		local selected = s.buildSelection == key
		local afford = s.coins >= cost
		card.button.BackgroundColor3 = selected and Color3.fromRGB(25, 58, 86) or (afford and C.panel2 or Color3.fromRGB(22, 28, 40))
		card.stroke.Color = selected and C.accent or Color3.fromRGB(71, 85, 105)
		card.stroke.Thickness = selected and 2.5 or 1.2
		card.stroke.Transparency = selected and 0 or 0.45
		local trans = (afford or selected) and 0 or 0.45
		card.name.TextTransparency = trans
		card.role.TextTransparency = trans
		card.hotkey.TextTransparency = trans
		card.cost.TextColor3 = (afford or selected) and C.gold or Color3.fromRGB(150, 130, 80)
		card.cost.TextTransparency = trans
	end

	-- painel da torre selecionada
	local sel = s.selected
	if sel then
		towerPanel.Visible = true
		tpTitle.Text = sel.name
		tpLevel.Text = "Nivel " .. tostring(sel.level) .. "/" .. tostring(sel.maxLevel)
		tpStats.Text = string.format("Dano: %d  |  Alcance: %.0f  |  Cadencia: %.2fs", sel.damage, sel.range, sel.cooldown)
		tpExtra.Text = sel.extra ~= "" and sel.extra or "Torre de defesa"
		if sel.upgradeCost then
			local affordUp = s.coins >= sel.upgradeCost
			upgradeBtn.Text = "MELHORAR  -  R$ " .. tostring(sel.upgradeCost)
			upgradeBtn.BackgroundColor3 = affordUp and C.green or Color3.fromRGB(45, 65, 55)
			upgradeBtn.TextTransparency = affordUp and 0 or 0.4
		else
			upgradeBtn.Text = "NIVEL MAXIMO"
			upgradeBtn.BackgroundColor3 = C.panel3
			upgradeBtn.TextTransparency = 0
		end
		targetBtn.Text = "ALVO: " .. string.upper(sel.targetLabel or "")
		sellBtn.Text = "VENDER  +  R$ " .. tostring(sel.sellValue)
	else
		towerPanel.Visible = false
	end

	-- dica
	if phase == "victory" or phase == "defeat" then
		hintLabel.Text = ""
	elseif s.buildSelection then
		local def = Config.Towers[s.buildSelection]
		hintLabel.Text = "Selecionado: " .. def.name .. " (R$ " .. tostring(def.levels[1].cost) .. ") - clique em um terreno vazio. Esc cancela."
	else
		hintLabel.Text = "Clique em uma torre para melhorar/vender  |  Teclas 1-4: torres  |  Espaco: chamar onda  |  F: velocidade"
	end

	-- overlay de fim de jogo
	if phase == "victory" or phase == "defeat" then
		overlayBg.Visible = true
		if phase == "victory" then
			overlayTitle.Text = "VITORIA!"
			overlayTitle.TextColor3 = C.green
			overlaySub.Text = "Voce defendeu a base de todas as " .. tostring(s.totalWaves) .. " ondas!"
			overlayInfo.Text = "Moedas restantes: R$ " .. tostring(s.coins) .. "  |  Vidas: " .. tostring(s.lives)
		else
			overlayTitle.Text = "DERROTA"
			overlayTitle.TextColor3 = C.red
			overlaySub.Text = "A base caiu na onda " .. tostring(s.wave) .. " de " .. tostring(s.totalWaves) .. "."
			overlayInfo.Text = "Moedas restantes: R$ " .. tostring(s.coins) .. "  |  Chegue mais longe na proxima!"
		end
	else
		overlayBg.Visible = false
	end
end

stateEvent.OnClientEvent:Connect(function(newState)
	if type(newState) == "table" then
		currentState = newState
		refresh()
	end
end)

--------------------------------------------------------------------------------
-- CAMERA, HOVER, CLIQUE NO CENARIO E ATALHOS
--------------------------------------------------------------------------------
local function setupCamera()
	if not camera or camera.CameraType ~= Enum.CameraType.Scriptable then
		camera = workspace.CurrentCamera
		if camera then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.FieldOfView = 52
			camera.CFrame = CFrame.lookAt(Vector3.new(0, 98, 86), Vector3.new(0, 0, 3))
		end
	end
end
setupCamera()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	camera = workspace.CurrentCamera
	setupCamera()
end)

local hover = Instance.new("Highlight")
hover.Name = "TD_PadHover"
hover.Enabled = false
hover.FillTransparency = 0.55
hover.OutlineTransparency = 0
hover.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hover.Parent = workspace

local rangeIndicator = Instance.new("Part")
rangeIndicator.Name = "TD_RangeIndicator"
rangeIndicator.Anchored = true
rangeIndicator.CanCollide = false
rangeIndicator.CanQuery = false
rangeIndicator.CanTouch = false
rangeIndicator.Shape = Enum.PartType.Cylinder
rangeIndicator.TopSurface = Enum.SurfaceType.Smooth
rangeIndicator.BottomSurface = Enum.SurfaceType.Smooth
rangeIndicator.Material = Enum.Material.Neon
rangeIndicator.Color = C.accent
rangeIndicator.Transparency = 1
rangeIndicator.CastShadow = false
rangeIndicator.Size = Vector3.new(0.2, 10, 10)
rangeIndicator.CFrame = CFrame.new(0, 0.58, 0) * CFrame.Angles(0, 0, math.rad(90))
rangeIndicator.Parent = workspace

clickCatcher.MouseButton1Click:Connect(function()
	if currentState.phase == "victory" or currentState.phase == "defeat" then
		return
	end
	local target = mouse.Target
	if target then
		local padId = target:GetAttribute("PadId")
		if type(padId) == "string" and padId ~= "" then
			fire("padClick", padId)
		end
	end
end)

local hotkeyMap = {
	[Enum.KeyCode.One] = "blaster",
	[Enum.KeyCode.Two] = "cannon",
	[Enum.KeyCode.Three] = "frost",
	[Enum.KeyCode.Four] = "sniper",
}

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	local key = hotkeyMap[input.KeyCode]
	if key then
		if currentState.phase == "victory" or currentState.phase == "defeat" then
			return
		end
		if currentState.buildSelection == key then
			fire("selectBuild", nil)
		else
			fire("selectBuild", key)
		end
	elseif input.KeyCode == Enum.KeyCode.Space then
		if currentState.phase == "intermission" then
			fire("startWave")
		end
	elseif input.KeyCode == Enum.KeyCode.F then
		fire("toggleSpeed")
	elseif input.KeyCode == Enum.KeyCode.Escape then
		fire("deselect")
	end
end)

RunService.RenderStepped:Connect(function()
	setupCamera()
	local phase = currentState.phase
	if phase == "victory" or phase == "defeat" then
		hover.Enabled = false
		rangeIndicator.Transparency = 1
		return
	end

	local target = mouse.Target
	local padId = target and target:GetAttribute("PadId")
	if type(padId) == "string" and padId ~= "" then
		hover.Adornee = target
		hover.Enabled = true
		local occupied = target:GetAttribute("Occupied") == true
		if occupied then
			hover.FillColor = C.gold
			hover.OutlineColor = C.gold
		elseif currentState.buildSelection then
			hover.FillColor = C.green
			hover.OutlineColor = C.green
		else
			hover.FillColor = Color3.fromRGB(148, 163, 184)
			hover.OutlineColor = Color3.fromRGB(226, 232, 240)
		end
	else
		hover.Enabled = false
	end

	local sel = currentState.selected
	if sel and sel.pos then
		rangeIndicator.Transparency = 0.86
		local diameter = sel.range * 2
		rangeIndicator.Size = Vector3.new(0.2, diameter, diameter)
		rangeIndicator.CFrame = CFrame.new(sel.pos.X, 0.58, sel.pos.Z) * CFrame.Angles(0, 0, math.rad(90))
	else
		rangeIndicator.Transparency = 1
	end
end)

refresh()
