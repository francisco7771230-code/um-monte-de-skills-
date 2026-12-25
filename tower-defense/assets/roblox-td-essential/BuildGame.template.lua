-- BuildGame: monta o mapa, remotes e scripts do Tower Defense no Studio (rodar em Edit via MCP)
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local Lighting = game:GetService("Lighting")

local SOURCE_CONFIG = [==[
%%CONFIG%%
]==]

local SOURCE_SERVER = [==[
%%SERVER%%
]==]

local SOURCE_CLIENT = [==[
%%CLIENT%%
]==]

--------------------------------------------------------------------------------
-- LIMPEZA
--------------------------------------------------------------------------------
local function destroyIfExists(parent, name)
	if parent then
		local old = parent:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
end

Workspace.StreamingEnabled = false
destroyIfExists(Workspace, "TD_Map")
for _, child in ipairs(Workspace:GetChildren()) do
	if child.Name == "Baseplate" or child:IsA("SpawnLocation") then
		child:Destroy()
	end
end
destroyIfExists(ReplicatedStorage, "TD_Config")
destroyIfExists(ReplicatedStorage, "TD_Remotes")
destroyIfExists(ServerScriptService, "TD_Server")
local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
destroyIfExists(sps, "TD_Client")

--------------------------------------------------------------------------------
-- HELPERS DE CONSTRUCAO
--------------------------------------------------------------------------------
local function newPart(parent, name, size, cframe, color, material, opts)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	opts = opts or {}
	if opts.shape then
		p.Shape = opts.shape
	end
	if opts.transparency then
		p.Transparency = opts.transparency
	end
	if opts.canQuery ~= nil then
		p.CanQuery = opts.canQuery
	else
		p.CanQuery = false
	end
	if opts.castShadow ~= nil then
		p.CastShadow = opts.castShadow
	end
	if opts.canCollide ~= nil then
		p.CanCollide = opts.canCollide
	end
	p.Parent = parent
	return p
end

local function verticalCylinderCFrame(x, y, z)
	return CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(90))
end

--------------------------------------------------------------------------------
-- MAPA
--------------------------------------------------------------------------------
local map = Instance.new("Folder")
map.Name = "TD_Map"
map.Parent = Workspace

local ground = newPart(map, "Ground", Vector3.new(160, 2, 108), CFrame.new(0, -1, 0), Color3.fromRGB(74, 150, 72), Enum.Material.Grass, { canCollide = true })
ground.CanQuery = false
ground.CastShadow = false

local decorFolder = Instance.new("Folder")
decorFolder.Name = "Decor"
decorFolder.Parent = map

-- manchas de grama para dar textura ao chao
local patches = {
	{ -66, 44, 16, 12, -12 }, { -28, -44, 18, 10, 8 }, { 10, 44, 20, 12, -5 },
	{ 62, 40, 16, 12, 14 }, { -70, -22, 12, 16, 4 }, { 72, -18, 10, 16, -8 },
	{ -8, -46, 14, 10, 6 }, { 40, -46, 16, 10, -10 }, { 44, 46, 14, 10, 12 },
}
for i, cfg in ipairs(patches) do
	local patch = newPart(decorFolder, "GrassPatch" .. i, Vector3.new(cfg[3], 0.05, cfg[4]), CFrame.new(cfg[1], 0.025, cfg[2]) * CFrame.Angles(0, math.rad(cfg[5]), 0), Color3.fromRGB(64, 138, 64), Enum.Material.Grass, { castShadow = false })
	patch.CanQuery = false
end

-- CAMINHO (S)
local PATH_WIDTH = 7.2
local waypoints = {
	Vector3.new(-54, 1.45, -34),
	Vector3.new(-54, 1.45, 34),
	Vector3.new(-18, 1.45, 34),
	Vector3.new(-18, 1.45, -34),
	Vector3.new(18, 1.45, -34),
	Vector3.new(18, 1.45, 34),
	Vector3.new(54, 1.45, 34),
	Vector3.new(54, 1.45, -34),
}

local pointsFolder = Instance.new("Folder")
pointsFolder.Name = "PathPoints"
pointsFolder.Parent = map

for i, wp in ipairs(waypoints) do
	local marker = newPart(pointsFolder, tostring(i), Vector3.new(1, 1, 1), CFrame.new(wp), Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, { transparency = 1, canQuery = false })
	marker:SetAttribute("Index", i)
end

local pathFolder = Instance.new("Folder")
pathFolder.Name = "Path"
pathFolder.Parent = map
local pathColor = Color3.fromRGB(92, 98, 112)
local edgeColor = Color3.fromRGB(250, 204, 80)
local dashColor = Color3.fromRGB(255, 240, 150)

for i = 1, #waypoints - 1 do
	local a = waypoints[i]
	local b = waypoints[i + 1]
	local aFlat = Vector3.new(a.X, 0.2, a.Z)
	local bFlat = Vector3.new(b.X, 0.2, b.Z)
	local delta = bFlat - aFlat
	local len = delta.Magnitude
	local dir = delta.Unit
	local mid = (aFlat + bFlat) * 0.5
	local cf = CFrame.lookAt(mid, mid + dir)

	newPart(pathFolder, "Path" .. i, Vector3.new(PATH_WIDTH, 0.4, len + PATH_WIDTH), cf, pathColor, Enum.Material.Slate, { canQuery = false, canCollide = true })
	for _, side in ipairs({ -1, 1 }) do
		local edgePos = mid + cf.RightVector * (side * (PATH_WIDTH * 0.5 + 0.2))
		edgePos = Vector3.new(edgePos.X, 0.42, edgePos.Z)
		newPart(pathFolder, "Edge" .. i .. "_" .. tostring(side), Vector3.new(0.4, 0.06, len + PATH_WIDTH), CFrame.lookAt(edgePos, edgePos + dir), edgeColor, Enum.Material.SmoothPlastic, { canQuery = false, castShadow = false })
	end
	local s = 5.0
	while s < len - 3.0 do
		local p = aFlat + dir * s
		p = Vector3.new(p.X, 0.43, p.Z)
		newPart(pathFolder, "Dash", Vector3.new(0.38, 0.05, 1.9), CFrame.lookAt(p, p + dir), dashColor, Enum.Material.Neon, { canQuery = false, castShadow = false, transparency = 0.15 })
		s += 7.0
	end
end

for i = 1, #waypoints do
	local wp = waypoints[i]
	newPart(pathFolder, "Corner" .. i, Vector3.new(0.55, PATH_WIDTH + 0.5, PATH_WIDTH + 0.5), verticalCylinderCFrame(wp.X, 0.275, wp.Z), pathColor, Enum.Material.Slate, { shape = Enum.PartType.Cylinder, canQuery = false, canCollide = true })
end

-- PORTAIS (entrada e base)
local function makePortal(position, color, text, textColor)
	local dir = Vector3.new(0, 0, 1)
	if position.Z > 0 then
		dir = Vector3.new(0, 0, -1)
	end
	local right = Vector3.new(1, 0, 0)
	local basePos = Vector3.new(position.X, 0, position.Z)
	local sideDist = PATH_WIDTH * 0.5 + 0.9
	for _, side in ipairs({ -1, 1 }) do
		local pillarPos = basePos + right * (side * sideDist) + Vector3.new(0, 4.6, 0) - dir * 1.2
		newPart(decorFolder, "PortalPillar", Vector3.new(1.4, 9.2, 1.4), CFrame.new(pillarPos), Color3.fromRGB(35, 42, 60), Enum.Material.Slate, { canQuery = false })
		local glowPos = pillarPos + Vector3.new(0, 0, 0) - dir * 0.72
		newPart(decorFolder, "PortalGlow", Vector3.new(0.5, 8.2, 0.16), CFrame.new(glowPos), color, Enum.Material.Neon, { canQuery = false, castShadow = false })
	end
	local beamPos = basePos + Vector3.new(0, 9.4, 0) - dir * 1.2
	newPart(decorFolder, "PortalBeam", Vector3.new(sideDist * 2 + 1.4, 1.4, 1.6), CFrame.new(beamPos), Color3.fromRGB(35, 42, 60), Enum.Material.Slate, { canQuery = false })
	local beamGlowPos = beamPos - dir * 0.82
	newPart(decorFolder, "PortalBeamGlow", Vector3.new(sideDist * 2, 0.45, 0.14), CFrame.new(beamGlowPos), color, Enum.Material.Neon, { canQuery = false, castShadow = false })
	local padPos = basePos + Vector3.new(0, 0.48, 0)
	newPart(decorFolder, "PortalPad", Vector3.new(0.3, PATH_WIDTH + 2.8, PATH_WIDTH + 2.8), verticalCylinderCFrame(padPos.X, padPos.Y, padPos.Z), color, Enum.Material.Neon, { shape = Enum.PartType.Cylinder, canQuery = false, transparency = 0.25, castShadow = false })
	local signPos = basePos + Vector3.new(0, 11.2, 0) - dir * 1.2
	local sign = newPart(decorFolder, "PortalSign", Vector3.new(0.2, 0.2, 0.2), CFrame.new(signPos), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { transparency = 1, canQuery = false, castShadow = false })
	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(170, 40)
	bill.AlwaysOnTop = true
	bill.MaxDistance = 400
	bill.Parent = sign
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = textColor
	lbl.Font = Enum.Font.GothamBold
	lbl.TextScaled = true
	lbl.TextStrokeTransparency = 0.15
	lbl.Parent = bill
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 18
	light.Brightness = 1.6
	light.Parent = sign
end

makePortal(waypoints[1], Color3.fromRGB(255, 80, 80), "ENTRADA", Color3.fromRGB(255, 140, 140))
makePortal(waypoints[#waypoints], Color3.fromRGB(90, 240, 140), "BASE", Color3.fromRGB(150, 255, 180))

-- PADS DE TORRE
local padsFolder = Instance.new("Folder")
padsFolder.Name = "TowerPads"
padsFolder.Parent = map

local padPositions = {}
for _, z in ipairs({ -21, -7, 7, 21 }) do
	for _, x in ipairs({ -36, 0, 36 }) do
		table.insert(padPositions, { x = x, z = z })
	end
end
for _, z in ipairs({ -16, 0, 16 }) do
	table.insert(padPositions, { x = -66, z = z })
	table.insert(padPositions, { x = 66, z = z })
end

local padIndex = 0
for _, pos in ipairs(padPositions) do
	padIndex += 1
	local padId = "Pad" .. tostring(padIndex)
	newPart(padsFolder, "PadRing_" .. tostring(padIndex), Vector3.new(0.28, 6.7, 6.7), verticalCylinderCFrame(pos.x, 0.15, pos.z), Color3.fromRGB(56, 189, 248), Enum.Material.Neon, { shape = Enum.PartType.Cylinder, canQuery = false, transparency = 0.2, castShadow = false })
	local pad = newPart(padsFolder, padId, Vector3.new(0.5, 5.7, 5.7), verticalCylinderCFrame(pos.x, 0.45, pos.z), Color3.fromRGB(51, 65, 85), Enum.Material.Slate, { shape = Enum.PartType.Cylinder, canQuery = true, canCollide = true })
	pad:SetAttribute("PadId", padId)
	pad:SetAttribute("Occupied", false)
	pad:SetAttribute("TowerId", "")
end

-- ARVORES E PEDRAS (decoracao nas bordas)
local function makeTree(x, z, scale)
	local s = scale or 1
	newPart(decorFolder, "Trunk", Vector3.new(0.9 * s, 3.2 * s, 0.9 * s), CFrame.new(x, 1.6 * s, z), Color3.fromRGB(112, 78, 48), Enum.Material.Wood, { canQuery = false })
	newPart(decorFolder, "Leaves", Vector3.new(4.2 * s, 3.4 * s, 4.2 * s), CFrame.new(x, 4.6 * s, z), Color3.fromRGB(54, 140, 62), Enum.Material.Grass, { shape = Enum.PartType.Ball, canQuery = false })
	newPart(decorFolder, "Leaves", Vector3.new(3.0 * s, 2.6 * s, 3.0 * s), CFrame.new(x + 1.1 * s, 6.4 * s, z - 0.6 * s), Color3.fromRGB(70, 165, 78), Enum.Material.Grass, { shape = Enum.PartType.Ball, canQuery = false })
end

local treeSpots = {
	{ -74, -48, 1.1 }, { -50, -47, 0.95 }, { -24, -48, 1.05 }, { 10, -49, 1.0 }, { 28, -47, 1.1 }, { 52, -48, 0.95 }, { 75, -47, 1.05 },
	{ -75, 47, 1.0 }, { -48, 48, 1.1 }, { -22, 47, 0.95 }, { 4, 48, 1.05 }, { 30, 47, 1.0 }, { 54, 48, 1.1 }, { 76, 47, 0.95 },
	{ -75, -26, 0.95 }, { -75, -4, 1.05 }, { -75, 18, 1.0 }, { -75, 34, 0.9 },
	{ 75, -26, 1.0 }, { 75, -6, 0.95 }, { 75, 20, 1.05 }, { 75, 36, 0.9 },
}
for _, t in ipairs(treeSpots) do
	makeTree(t[1], t[2], t[3])
end

local rockSpots = {
	{ -68, 42, 3.2 }, { -62, 46, 1.8 }, { 66, -44, 2.6 }, { 60, -47, 1.5 },
	{ -6, -42, 2.2 }, { 34, 43, 2.0 }, { -42, -18, 1.3 }, { 44, 18, 1.4 },
}
for _, r in ipairs(rockSpots) do
	newPart(decorFolder, "Rock", Vector3.new(r[3], r[3] * 0.65, r[3] * 0.85), CFrame.new(r[1], r[3] * 0.3, r[2]) * CFrame.Angles(0, math.rad(r[1] * 3), math.rad(8)), Color3.fromRGB(120, 124, 132), Enum.Material.Rock, { canQuery = false })
end

-- SPAWN DO JOGADOR (avatar visivel no mapa) + PAREDES INVISIVEIS
local spawn = Instance.new("SpawnLocation")
spawn.Name = "SpawnLocation"
spawn.Anchored = true
spawn.CanCollide = true
spawn.Neutral = true
spawn.Enabled = true
spawn.Duration = 0
spawn.Size = Vector3.new(6, 1, 6)
spawn.CFrame = CFrame.new(0, 0.5, -44)
spawn.Color = Color3.fromRGB(56, 189, 248)
spawn.Material = Enum.Material.Neon
spawn.Transparency = 0.25
spawn.TopSurface = Enum.SurfaceType.Smooth
spawn.BottomSurface = Enum.SurfaceType.Smooth
spawn.Parent = map

local spawnBill = Instance.new("BillboardGui")
spawnBill.Name = "SpawnSign"
spawnBill.Size = UDim2.fromOffset(150, 26)
spawnBill.StudsOffsetWorldSpace = Vector3.new(0, 3.2, 0)
spawnBill.AlwaysOnTop = true
spawnBill.MaxDistance = 300
spawnBill.Parent = spawn
local spawnLbl = Instance.new("TextLabel")
spawnLbl.Size = UDim2.fromScale(1, 1)
spawnLbl.BackgroundTransparency = 1
spawnLbl.Text = "VOCE"
spawnLbl.TextColor3 = Color3.fromRGB(191, 240, 255)
spawnLbl.Font = Enum.Font.GothamBold
spawnLbl.TextScaled = true
spawnLbl.TextStrokeTransparency = 0.15
spawnLbl.Parent = spawnBill

-- paredes invisiveis para o avatar nao cair do mapa
local wallColor = Color3.fromRGB(255, 255, 255)
newPart(decorFolder, "WallNorth", Vector3.new(164, 16, 2), CFrame.new(0, 8, -55), wallColor, Enum.Material.SmoothPlastic, { transparency = 1, canCollide = true })
newPart(decorFolder, "WallSouth", Vector3.new(164, 16, 2), CFrame.new(0, 8, 55), wallColor, Enum.Material.SmoothPlastic, { transparency = 1, canCollide = true })
newPart(decorFolder, "WallWest", Vector3.new(2, 16, 112), CFrame.new(-81, 8, 0), wallColor, Enum.Material.SmoothPlastic, { transparency = 1, canCollide = true })
newPart(decorFolder, "WallEast", Vector3.new(2, 16, 112), CFrame.new(81, 8, 0), wallColor, Enum.Material.SmoothPlastic, { transparency = 1, canCollide = true })

-- PASTAS DE JOGO
for _, folderName in ipairs({ "Towers", "Enemies", "FX" }) do
	local folder = Instance.new("Folder")
	folder.Name = folderName
	folder.Parent = map
end

--------------------------------------------------------------------------------
-- ILUMINACAO
--------------------------------------------------------------------------------
Lighting.ClockTime = 14.6
Lighting.Brightness = 2.2
Lighting.Ambient = Color3.fromRGB(72, 78, 94)
Lighting.OutdoorAmbient = Color3.fromRGB(135, 155, 175)
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.25

for _, name in ipairs({ "TD_Atmosphere", "TD_Bloom", "TD_ColorCorrection" }) do
	destroyIfExists(Lighting, name)
end

local atmo = Instance.new("Atmosphere")
atmo.Name = "TD_Atmosphere"
atmo.Density = 0.28
atmo.Haze = 1.4
atmo.Glare = 0.12
atmo.Color = Color3.fromRGB(200, 220, 240)
atmo.Decay = Color3.fromRGB(106, 130, 160)
atmo.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Name = "TD_Bloom"
bloom.Intensity = 0.55
bloom.Size = 22
bloom.Threshold = 1.1
bloom.Parent = Lighting

local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "TD_ColorCorrection"
cc.Brightness = 0.02
cc.Contrast = 0.08
cc.Saturation = 0.12
cc.Parent = Lighting

--------------------------------------------------------------------------------
-- REMOTES E SCRIPTS
--------------------------------------------------------------------------------
local remotes = Instance.new("Folder")
remotes.Name = "TD_Remotes"
remotes.Parent = ReplicatedStorage

local stateRemote = Instance.new("RemoteEvent")
stateRemote.Name = "State"
stateRemote.Parent = remotes

local actionRemote = Instance.new("RemoteEvent")
actionRemote.Name = "Action"
actionRemote.Parent = remotes

local configModule = Instance.new("ModuleScript")
configModule.Name = "TD_Config"
configModule.Source = SOURCE_CONFIG
configModule.Parent = ReplicatedStorage

local serverScript = Instance.new("Script")
serverScript.Name = "TD_Server"
serverScript.Source = SOURCE_SERVER
serverScript.Parent = ServerScriptService

if not sps then
	sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
end
local clientScript = Instance.new("LocalScript")
clientScript.Name = "TD_Client"
clientScript.Source = SOURCE_CLIENT
clientScript.Parent = sps

return "OK: mapa com " .. tostring(padIndex) .. " pads, " .. tostring(#waypoints) .. " waypoints, scripts instalados"
