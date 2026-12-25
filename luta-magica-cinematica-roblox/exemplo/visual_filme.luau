-- ============================================================================
--  visual_filme.luau — preset "Eclipse Carmesim" (idempotente)
--  Uso: execute_luau no Edit (MCP) com este arquivo. Pode rodar quantas vezes quiser.
--  Ajusta Lighting, Atmosphere, Sky, Clouds, pós-processamento e otimiza luzes da arena.
--  LightingStyle/PrioritizeLightingQuality NÃO são scriptáveis: definir à mão no painel
--  (Realistic + Enabled) — este script tenta via pcall e avisa se não conseguir.
-- ============================================================================
local Lighting = game:GetService("Lighting")
local WS = game:GetService("Workspace")
local Terrain = WS:FindFirstChildOfClass("Terrain")
local RGB = Color3.fromRGB
local mudou = {}

local function setP(obj, prop, valor)
	local ok = pcall(function() obj[prop] = valor end)
	return ok
end

local function pegar(cls, nome, pai)
	pai = pai or Lighting
	for _, c in ipairs(pai:GetChildren()) do
		if c:IsA(cls) then return c, false end
	end
	local n = Instance.new(cls)
	n.Name = nome
	n.Parent = pai
	return n, true
end

local function efeitoUnico(cls, nome, props, desligarExtras)
	local alvo
	local lista = {}
	for _, c in ipairs(Lighting:GetChildren()) do
		if c:IsA(cls) then lista[#lista + 1] = c end
	end
	if #lista > 0 then
		alvo = lista[1]
	else
		alvo = Instance.new(cls)
		alvo.Name = nome
		alvo.Parent = Lighting
	end
	if desligarExtras then
		for i = 2, #lista do setP(lista[i], "Enabled", false) end
	end
	setP(alvo, "Enabled", true)
	for k, v in pairs(props) do setP(alvo, k, v) end
	mudou[#mudou + 1] = cls
	return alvo
end

-- ===== 1. Lighting global (noite de eclipse) =====
local okEstilo = setP(Lighting, "LightingStyle", Enum.LightingStyle.Realistic)
local okQual = setP(Lighting, "PrioritizeLightingQuality", true)
setP(Lighting, "Ambient", RGB(16, 18, 42))
setP(Lighting, "OutdoorAmbient", RGB(46, 56, 112))
setP(Lighting, "Brightness", 1.45)
setP(Lighting, "ClockTime", 0.2)
setP(Lighting, "GeographicLatitude", 14)
setP(Lighting, "ExposureCompensation", 0.12)
setP(Lighting, "EnvironmentDiffuseScale", 0.6)
setP(Lighting, "EnvironmentSpecularScale", 0.9)
setP(Lighting, "GlobalShadows", true)
setP(Lighting, "ShadowSoftness", 0.4)
setP(Lighting, "ColorShift_Top", RGB(30, 26, 74))
setP(Lighting, "ColorShift_Bottom", RGB(64, 24, 60))
setP(Lighting, "FogColor", RGB(22, 20, 50))

-- ===== 2. Atmosfera =====
local atmo = pegar("Atmosphere", "MagiaAtmosfera")
atmo.Density = 0.26
atmo.Offset = 0.18
atmo.Glare = 0.3
atmo.Haze = 1.3
atmo.Color = RGB(96, 116, 196)
atmo.Decay = RGB(132, 44, 84)
mudou[#mudou + 1] = "Atmosphere"

-- ===== 3. Sky (estrelas + texturas padrão embutidas; eclipse é a Part Lua) =====
local sky = Lighting:FindFirstChildOfClass("Sky")
if not sky then
	sky = Instance.new("Sky")
	sky.Name = "MagiaSky"
	sky.Parent = Lighting
	setP(sky, "SkyboxBk", "rbxasset://textures/sky/sky512_bk.tex")
	setP(sky, "SkyboxDn", "rbxasset://textures/sky/sky512_dn.tex")
	setP(sky, "SkyboxFt", "rbxasset://textures/sky/sky512_ft.tex")
	setP(sky, "SkyboxLf", "rbxasset://textures/sky/sky512_lf.tex")
	setP(sky, "SkyboxRt", "rbxasset://textures/sky/sky512_rt.tex")
	setP(sky, "SkyboxUp", "rbxasset://textures/sky/sky512_up.tex")
end
setP(sky, "StarCount", 6000)
setP(sky, "CelestialBodiesShown", false)
setP(sky, "MoonAngularSize", 9)
setP(sky, "SunAngularSize", 0)
mudou[#mudou + 1] = "Sky"

-- ===== 4. Clouds (filho de Terrain) =====
if Terrain then
	local cl = Terrain:FindFirstChildOfClass("Clouds")
	if not cl then
		cl = Instance.new("Clouds")
		cl.Name = "MagiaNuvens"
		cl.Parent = Terrain
	end
	cl.Enabled = true
	cl.Cover = 0.55
	cl.Density = 0.5
	cl.Color = RGB(118, 104, 168)
	mudou[#mudou + 1] = "Clouds"
end

-- ===== 5. Pós-processamento =====
efeitoUnico("ColorGradingEffect", "MagiaGrading", { TonemapperPreset = Enum.TonemapperPreset.Default }, false)
efeitoUnico("ColorCorrectionEffect", "MagiaCor", {
	Brightness = 0.0, Contrast = 0.20, Saturation = 0.08, TintColor = RGB(236, 240, 255),
}, true)
efeitoUnico("BloomEffect", "MagiaBloom", { Intensity = 0.45, Size = 24, Threshold = 1.20 }, true)
efeitoUnico("SunRaysEffect", "MagiaRaios", { Intensity = 0.04, Spread = 0.4 }, true)
efeitoUnico("DepthOfFieldEffect", "MagiaDof", {
	FarIntensity = 0.22, FocusDistance = 46, InFocusRadius = 90, NearIntensity = 0,
}, true)
for _, c in ipairs(Lighting:GetChildren()) do
	if c:IsA("BlurEffect") then setP(c, "Enabled", false) end
end

-- ===== 6. Lua de sangue: coroa e halo (se ArenaMagia.Ceu.Lua existir) =====
local arena = WS:FindFirstChild("ArenaMagia")
local ceu = arena and arena:FindFirstChild("Ceu")
local lua = ceu and ceu:FindFirstChild("Lua")
if lua and lua:IsA("BasePart") then
	setP(lua, "Material", Enum.Material.Neon)
	setP(lua, "Color", RGB(255, 70, 96))
	local sz = lua.Size
	local function camada(nome, fator, cor, trans)
		local c = ceu:FindFirstChild(nome)
		if not c then
			c = Instance.new("Part")
			c.Name = nome
			c.Shape = Enum.PartType.Ball
			c.Anchored = true
			c.CanCollide = false
			c.CanTouch = false
			c.CanQuery = false
			c.CastShadow = false
			c.Material = Enum.Material.Neon
			c.Parent = ceu
		end
		c.Size = sz * fator
		c.CFrame = lua.CFrame
		c.Color = cor
		c.Transparency = trans
		return c
	end
	camada("LuaCoroa", 1.10, RGB(255, 150, 160), 0.82)
	camada("LuaHalo", 1.38, RGB(200, 60, 110), 0.93)
	mudou[#mudou + 1] = "Lua(coroa/halo)"
end

-- ===== 7. Orçamento de luzes/sombras da arena =====
local nLuz, nSombra, nPartes = 0, 0, 0
if arena then
	for _, d in ipairs(arena:GetDescendants()) do
		if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
			nLuz += 1
			if d.Shadows then nSombra += 1 end
			setP(d, "Shadows", false)
			if d:IsA("PointLight") then
				local nome = d.Parent and d.Parent.Name or ""
				if nome == "LuzCristal" then d.Brightness = 0.9; d.Range = 15
				elseif nome == "Chama" then d.Brightness = 1.0; d.Range = 14
				elseif nome == "Fogo" then d.Brightness = 1.3; d.Range = 18
				elseif nome == "TCristal" then d.Brightness = 1.4; d.Range = 20
				elseif d.Range > 34 then d.Range = 34 end
				end
			elseif d.Range > 34 then setP(d, "Range", 34) end
		elseif d:IsA("BasePart") then
			local maxDim = math.max(d.Size.X, d.Size.Y, d.Size.Z)
			if (maxDim < 2.2 or d.Transparency > 0.15 or d.Material == Enum.Material.Neon) and d.CastShadow then
				setP(d, "CastShadow", false)
				nPartes += 1
			end
		end
	end
end

return table.concat({
	"VisualFilme aplicado: " .. table.concat(mudou, ", "),
	(string.format("luzes=%d (sombras desligadas; havia %d com sombra), partes sem CastShadow=%d", nLuz, nSombra, nPartes)),
	"LightingStyle scriptável=" .. tostring(okEstilo) .. " PrioritizeLightingQuality scriptável=" .. tostring(okQual),
	(okEstilo and okQual) and "OK" or "ATENÇÃO: definir à mão no painel Lighting: LightingStyle=Realistic, PrioritizeLightingQuality=Enabled",
}, " | ")
