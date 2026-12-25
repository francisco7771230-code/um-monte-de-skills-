-- ============================================================================
--  ARENA MÁGICA (Edit): templo em ruínas sob eclipse carmesim
--  Executar UMA vez via execute_luau Edit. Reexecutável (recria tudo).
-- ============================================================================
local WS = workspace
local Lighting = game:GetService("Lighting")
if WS:FindFirstChild("ArenaMagia") then WS.ArenaMagia:Destroy() end

local raiz = Instance.new("Model")
raiz.Name = "ArenaMagia"

local function pasta(nome, pai)
	local f = Instance.new("Folder")
	f.Name = nome
	f.Parent = pai or raiz
	return f
end

local function peca(nome, size, pos, cor, mat, pai, opts)
	opts = opts or {}
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = size
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = mat or Enum.Material.Slate
	p.Color = cor
	p.Transparency = opts.trans or 0
	if opts.shape then p.Shape = opts.shape end
	if opts.rot then
		p.CFrame = CFrame.new(pos) * opts.rot
	else
		p.CFrame = CFrame.new(pos)
	end
	if opts.refl then p.Reflectance = opts.refl end
	if opts.cast == false then p.CastShadow = false end
	p.Parent = pai
	return p
end

local function cil(nome, raio, alt, pos, cor, mat, pai, opts)
	opts = opts or {}
	opts.shape = Enum.PartType.Cylinder
	opts.rot = (opts.rot or CFrame.new()) * CFrame.Angles(0, 0, math.rad(90))
	return peca(nome, Vector3.new(alt, raio * 2, raio * 2), pos, cor, mat, pai, opts)
end

local function luz(pai, cor, brilho, alcance, pos)
	local l = Instance.new("PointLight")
	l.Color = cor
	l.Brightness = brilho
	l.Range = alcance
	if pos then l.Parent = pai else l.Parent = pai end
	return l
end

local COR = {
	pedra = Color3.fromRGB(44, 38, 64),
	pedraClara = Color3.fromRGB(62, 54, 88),
	pedraEscura = Color3.fromRGB(26, 22, 40),
	lajota = Color3.fromRGB(56, 48, 82),
	car = Color3.fromRGB(255, 70, 96),
	carEsc = Color3.fromRGB(150, 24, 60),
	roxo = Color3.fromRGB(150, 80, 255),
	roxoEsc = Color3.fromRGB(70, 40, 140),
	ouro = Color3.fromRGB(255, 190, 90),
}

-- ===== chão e piso ritual =====
local fChao = pasta("Chao")
peca("Chao", Vector3.new(160, 2, 160), Vector3.new(0, -1.4, 0), COR.pedraEscura, Enum.Material.Slate, fChao)
cil("Piso", 46, 0.5, Vector3.new(0, -0.25, 0), Color3.fromRGB(30, 26, 46), Enum.Material.SmoothPlastic, fChao)
-- anéis rúnicos finos (segmentos) em vez de discos
local function anel(nome, raio, esp, cor, trans, y)
	local n = math.clamp(math.floor(2 * math.pi * raio / 2.4), 24, 84)
	local seg = 2 * math.pi * raio / n + 0.06
	for i = 0, n - 1 do
		local a = (i / n) * math.pi * 2
		local x, z = math.sin(a) * raio, math.cos(a) * raio
		local p = peca(nome .. i, Vector3.new(seg, 0.08, esp), Vector3.new(x, y, z), cor, Enum.Material.Neon, fChao, { trans = trans })
		p.CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, a, 0)
	end
end
anel("Anel1", 44.6, 0.55, COR.carEsc, 0.1, 0.05)
anel("Anel2", 34.6, 0.4, COR.car, 0.15, 0.055)
anel("Anel2b", 34.0, 0.14, COR.car, 0.25, 0.06)
anel("Anel3", 20.0, 0.45, COR.roxo, 0.15, 0.06)
anel("Anel4", 9.0, 0.5, COR.car, 0.1, 0.07)
anel("Anel5", 15.0, 0.18, COR.roxoEsc, 0.3, 0.06)
-- 16 runas retangulares no anel externo e 8 no médio
for i = 0, 15 do
	local a = math.rad(i * 22.5)
	local r = 40
	local p = peca("Runa" .. i, Vector3.new(0.5, 0.08, 2.6), Vector3.new(math.sin(a) * r, 0.09, math.cos(a) * r), (i % 2 == 0) and COR.car or COR.roxo, Enum.Material.Neon, fChao, { trans = 0.15 })
	p.CFrame = CFrame.new(math.sin(a) * r, 0.09, math.cos(a) * r) * CFrame.Angles(0, a, 0)
end
for i = 0, 7 do
	local a = math.rad(i * 45 + 12)
	local r = 27
	local p = peca("RunaM" .. i, Vector3.new(0.45, 0.08, 3.4), Vector3.new(math.sin(a) * r, 0.1, math.cos(a) * r), COR.roxo, Enum.Material.Neon, fChao, { trans = 0.2 })
	p.CFrame = CFrame.new(math.sin(a) * r, 0.1, math.cos(a) * r) * CFrame.Angles(0, a, 0)
end

-- ===== lajotas quebradiças (estouram no impacto do Colosso) =====
local fLaj = pasta("Lajotas")
local idx = 0
local CFG_LAJ = { { 6, 3.0, 2.5 }, { 12, 6.6, 3.1 }, { 18, 10.4, 3.3 } }
for anel, cfg in ipairs(CFG_LAJ) do
	local qtd, raio, tam = cfg[1], cfg[2], cfg[3]
	for i = 0, qtd - 1 do
		idx += 1
		local a = (i / qtd) * math.pi * 2 + anel * 0.35
		local x, z = math.sin(a) * raio, math.cos(a) * raio
		local p = peca("Lajota" .. idx, Vector3.new(tam, 0.12, tam), Vector3.new(x, 0.06, z), COR.lajota, Enum.Material.Concrete, fLaj)
		p.CFrame = CFrame.new(x, 0.06, z) * CFrame.Angles(0, a, 0)
	end
end
-- ===== pilares destrutíveis (5 tambores + base + capitel + cristal) =====
local fPil = pasta("Pilares")
local posPil = { Vector3.new(-13.5, 0, -6.5), Vector3.new(13.5, 0, -6.5), Vector3.new(-16, 0, 8), Vector3.new(16, 0, 8) }
for n, pos in ipairs(posPil) do
	local m = Instance.new("Model")
	m.Name = "Pilar" .. n
	m.Parent = fPil
	peca("Base", Vector3.new(5, 1.5, 5), pos + Vector3.new(0, 0.75, 0), COR.pedraClara, Enum.Material.Slate, m)
	for d = 1, 5 do
		local cor = (d % 2 == 1) and COR.pedraClara or COR.pedra
		cil("F" .. d, 1.9, 3.0, pos + Vector3.new(0, 1.5 + (d - 1) * 3.0 + 1.5, 0), cor, Enum.Material.Slate, m)
	end
	cil("Runas", 1.96, 0.6, pos + Vector3.new(0, 10.5, 0), (n % 2 == 1) and COR.car or COR.roxo, Enum.Material.Neon, m, { trans = 0.1 })
	peca("Cap", Vector3.new(4.5, 1.2, 4.5), pos + Vector3.new(0, 16.5 + 0.6, 0), COR.pedraClara, Enum.Material.Slate, m)
	local cr = peca("Chama", Vector3.new(1.3, 2.0, 1.3), pos + Vector3.new(0, 19.2, 0), (n % 2 == 1) and COR.car or COR.roxo, Enum.Material.Neon, m)
	cr.CFrame = CFrame.new(pos + Vector3.new(0, 19.2, 0)) * CFrame.Angles(0, math.rad(45), 0)
	luz(cr, cr.Color, 2.2, 18)
end
-- ===== torre central (desaba no final) =====
local fTorre = pasta("Torre")
local T0 = Vector3.new(0, 0, -19)
local tm = Instance.new("Model")
tm.Name = "TorreCentral"
tm.Parent = fTorre
peca("TBase", Vector3.new(15, 3, 6.5), T0 + Vector3.new(0, 1.5, 0), COR.pedraClara, Enum.Material.Slate, tm)
peca("TColE", Vector3.new(3.4, 13, 3.4), T0 + Vector3.new(-5, 9.5, 0), COR.pedra, Enum.Material.Slate, tm)
peca("TColD", Vector3.new(3.4, 13, 3.4), T0 + Vector3.new(5, 9.5, 0), COR.pedra, Enum.Material.Slate, tm)
peca("TRunaE", Vector3.new(0.5, 10, 0.5), T0 + Vector3.new(-5, 9.5, 1.8), COR.roxo, Enum.Material.Neon, tm, { trans = 0.1 })
peca("TRunaD", Vector3.new(0.5, 10, 0.5), T0 + Vector3.new(5, 9.5, 1.8), COR.roxo, Enum.Material.Neon, tm, { trans = 0.1 })
for i, dx in ipairs({ -3.4, -1.6, 1.6, 3.4 }) do
	peca("TBrick" .. i, Vector3.new(1.6, 2.4, 3.2), T0 + Vector3.new(dx, 15.4, 0), COR.pedraClara, Enum.Material.Slate, tm)
end
peca("TArco", Vector3.new(13.5, 2.4, 4.2), T0 + Vector3.new(0, 17.6, 0), COR.pedraClara, Enum.Material.Slate, tm)
peca("TTopo", Vector3.new(7.5, 2.6, 3.8), T0 + Vector3.new(0, 20.1, 0), COR.pedra, Enum.Material.Slate, tm)
local tc = peca("TCristal", Vector3.new(2.6, 4.2, 2.6), T0 + Vector3.new(0, 23.4, 0), COR.roxo, Enum.Material.Neon, tm)
tc.CFrame = CFrame.new(T0 + Vector3.new(0, 23.4, 0)) * CFrame.Angles(0, math.rad(45), 0)
luz(tc, COR.roxo, 3.0, 26)
-- ===== ruínas laterais, fundo e frente =====
local fRuin = pasta("Ruinas")
local blocos = {
	-- {x, z, largura, altura, prof, cor}
	{ -34, -28, 12, 32, 12 }, { -40, -12, 14, 22, 12 }, { -35, 4, 10, 16, 10 }, { -40, 18, 14, 24, 12 }, { -33, 31, 11, 12, 10 },
	{ 34, -28, 12, 28, 12 }, { 40, -12, 14, 26, 12 }, { 35, 4, 10, 14, 10 }, { 40, 18, 14, 20, 12 }, { 33, 31, 11, 15, 10 },
	-- fundo (silhueta atrás da torre)
	{ -58, -52, 18, 30, 12 }, { -34, -56, 20, 38, 12 }, { -8, -60, 18, 46, 14 }, { 16, -58, 20, 36, 12 }, { 42, -54, 18, 42, 12 }, { 64, -50, 16, 28, 12 },
	-- frente (muro baixo)
	{ -42, 42, 16, 4, 4 }, { -20, 44, 14, 6, 4 }, { 4, 43, 12, 3, 4 }, { 26, 44, 16, 5, 4 }, { 46, 42, 14, 7, 4 },
}
for i, b in ipairs(blocos) do
	local x, z, w, h, d = b[1], b[2], b[3], b[4], b[5]
	local cor = (i % 3 == 0) and COR.pedra or COR.pedraEscura
	local p = peca("Muro" .. i, Vector3.new(w, h, d), Vector3.new(x, h / 2 - 0.5, z), cor, Enum.Material.Slate, fRuin)
	if h > 14 then
		-- faixa de janelas rúnicas acesas
		local n = math.floor(h / 7)
		for j = 1, n do
			local y = (h / n) * (j - 0.5) - 0.5
			local face = (x < 0) and (x + w / 2 + 0.08) or (x - w / 2 - 0.08)
			local corJ = ((i + j) % 2 == 0) and COR.car or COR.roxo
			peca("Janela" .. i .. "_" .. j, Vector3.new(0.12, 1.6, 1.1), Vector3.new(face, y, z + ((j % 2 == 0) and 1.6 or -1.2)), corJ, Enum.Material.Neon, p, { trans = 0.2 })
		end
	end
end
-- ===== cristais e braseiros =====
local fCris = pasta("Cristais")
for i = 0, 7 do
	local a = math.rad(i * 45 + 22)
	local r = 24 + (i % 2) * 5
	local x, z = math.sin(a) * r, math.cos(a) * r
	local cor = (i % 2 == 0) and COR.car or COR.roxo
	local m = Instance.new("Model")
	m.Name = "Aglomerado" .. (i + 1)
	m.Parent = fCris
	peca("Rocha", Vector3.new(3.2, 1.6, 3.2), Vector3.new(x, 0.8, z), COR.pedraEscura, Enum.Material.Slate, m)
	for j = -1, 1 do
		local cr = peca("Cristal" .. (j + 2), Vector3.new(0.9, 3.4 - math.abs(j) * 1.1, 0.9), Vector3.new(x + j * 1.0, 2.6 - math.abs(j) * 0.4, z + j * 0.3), cor, Enum.Material.Neon, m, { trans = 0.05 })
		cr.CFrame = CFrame.new(x + j * 1.0, 2.6 - math.abs(j) * 0.4, z + j * 0.3) * CFrame.Angles(math.rad(j * 14), a, math.rad(-j * 18))
	end
	local host = peca("LuzCristal", Vector3.new(0.2, 0.2, 0.2), Vector3.new(x, 3.2, z), cor, Enum.Material.Neon, m, { trans = 1 })
	luz(host, cor, 2.0, 20)
end
for i = 0, 3 do
	local a = math.rad(i * 90 + 45)
	local r = 17.5
	local x, z = math.sin(a) * r, math.cos(a) * r
	local m = Instance.new("Model")
	m.Name = "Braseiro" .. (i + 1)
	m.Parent = fCris
	cil("Pé", 0.55, 2.2, Vector3.new(x, 1.1, z), COR.pedraClara, Enum.Material.Slate, m)
	cil("Bacia", 1.25, 0.5, Vector3.new(x, 2.4, z), COR.pedraEscura, Enum.Material.Slate, m)
	peca("Fogo", Vector3.new(1.5, 1.3, 1.5), Vector3.new(x, 3.2, z), Color3.fromRGB(255, 130, 50), Enum.Material.Neon, m, { trans = 0.05 })
	luz(m.Fogo, Color3.fromRGB(255, 120, 50), 2.4, 24)
end
-- ===== eclipse carmesim no céu =====
local fCeu = pasta("Ceu")
peca("Lua", Vector3.new(92, 92, 92), Vector3.new(0, 165, -265), Color3.fromRGB(255, 84, 96), Enum.Material.Neon, fCeu, { shape = Enum.PartType.Ball, trans = 0.05, cast = false })
peca("LuaSombra", Vector3.new(86, 86, 86), Vector3.new(6, 169, -254), Color3.fromRGB(10, 7, 20), Enum.Material.SmoothPlastic, fCeu, { shape = Enum.PartType.Ball, cast = false })
peca("Halo", Vector3.new(120, 120, 120), Vector3.new(0, 165, -266), Color3.fromRGB(255, 60, 80), Enum.Material.Neon, fCeu, { shape = Enum.PartType.Ball, trans = 0.82, cast = false })
-- ===== spawn oculto + configuração =====
local sp = Instance.new("SpawnLocation")
sp.Name = "SpawnOculto"
sp.Size = Vector3.new(6, 1, 6)
sp.CFrame = CFrame.new(0, -80, 0)
sp.Anchored = true
sp.CanCollide = false
sp.Transparency = 1
sp.Parent = raiz

raiz.Parent = WS
raiz:SetAttribute("Pronto", true)

game:GetService("Players").CharacterAutoLoads = false

-- ===== iluminação: preset "Eclipse Carmesim" (mantido em sincronia com visual_filme.luau) =====
for _, ch in ipairs(Lighting:GetChildren()) do
	if ch:IsA("Atmosphere") or ch:IsA("Sky") or ch:IsA("BloomEffect") or ch:IsA("ColorCorrectionEffect") or ch:IsA("ColorGradingEffect") or ch:IsA("BlurEffect") or ch:IsA("SunRaysEffect") or ch:IsA("DepthOfFieldEffect") then
		ch:Destroy()
	end
end
pcall(function() Lighting.LightingStyle = Enum.LightingStyle.Realistic end)
pcall(function() Lighting.PrioritizeLightingQuality = true end)
Lighting.ClockTime = 0.2
Lighting.GeographicLatitude = 14
Lighting.Brightness = 1.45
Lighting.Ambient = Color3.fromRGB(16, 18, 42)
Lighting.OutdoorAmbient = Color3.fromRGB(46, 56, 112)
Lighting.ExposureCompensation = 0.12
Lighting.EnvironmentDiffuseScale = 0.6
Lighting.EnvironmentSpecularScale = 0.9
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.4
Lighting.ColorShift_Top = Color3.fromRGB(30, 26, 74)
Lighting.ColorShift_Bottom = Color3.fromRGB(64, 24, 60)
Lighting.FogColor = Color3.fromRGB(22, 20, 50)

local sky = Instance.new("Sky")
sky.Name = "MagiaSky"
sky.StarCount = 6000
sky.CelestialBodiesShown = false
sky.MoonAngularSize = 9
sky.SunAngularSize = 0
sky.SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex"
sky.SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex"
sky.SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex"
sky.SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex"
sky.SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex"
sky.SkyboxUp = "rbxasset://textures/sky/sky512_up.tex"
sky.Parent = Lighting

local atm = Instance.new("Atmosphere")
atm.Name = "MagiaAtmosfera"
atm.Density = 0.26
atm.Offset = 0.18
atm.Glare = 0.3
atm.Haze = 1.3
atm.Color = Color3.fromRGB(96, 116, 196)
atm.Decay = Color3.fromRGB(132, 44, 84)
atm.Parent = Lighting

local grading = Instance.new("ColorGradingEffect")
grading.Name = "MagiaGrading"
grading.TonemapperPreset = Enum.TonemapperPreset.Default
grading.Parent = Lighting

local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "MagiaCor"
cc.Brightness = 0.0
cc.Contrast = 0.20
cc.Saturation = 0.08
cc.TintColor = Color3.fromRGB(236, 240, 255)
cc.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Name = "MagiaBloom"
bloom.Intensity = 0.45
bloom.Size = 24
bloom.Threshold = 1.20
bloom.Parent = Lighting

local raios = Instance.new("SunRaysEffect")
raios.Name = "MagiaRaios"
raios.Intensity = 0.04
raios.Spread = 0.4
raios.Parent = Lighting

local dof = Instance.new("DepthOfFieldEffect")
dof.Name = "MagiaDof"
dof.FarIntensity = 0.22
dof.FocusDistance = 46
dof.InFocusRadius = 90
dof.NearIntensity = 0
dof.Parent = Lighting

local terr = WS:FindFirstChildOfClass("Terrain")
if terr then
	local cl = terr:FindFirstChildOfClass("Clouds")
	if not cl then
		cl = Instance.new("Clouds")
		cl.Name = "MagiaNuvens"
		cl.Parent = terr
	end
	cl.Enabled = true
	cl.Cover = 0.55
	cl.Density = 0.5
	cl.Color = Color3.fromRGB(118, 104, 168)
end

-- Lua de sangue: coroa e halo
local luaP = fCeu:FindFirstChild("Lua")
if luaP then
	luaP.Material = Enum.Material.Neon
	luaP.Color = Color3.fromRGB(255, 70, 96)
	local function camada(nome, fator, cor, trans)
		local c = Instance.new("Part")
		c.Name = nome
		c.Shape = Enum.PartType.Ball
		c.Anchored = true
		c.CanCollide = false
		c.CanTouch = false
		c.CanQuery = false
		c.CastShadow = false
		c.Material = Enum.Material.Neon
		c.Size = luaP.Size * fator
		c.CFrame = luaP.CFrame
		c.Color = cor
		c.Transparency = trans
		c.Parent = fCeu
	end
	camada("LuaCoroa", 1.10, Color3.fromRGB(255, 150, 160), 0.82)
	camada("LuaHalo", 1.38, Color3.fromRGB(200, 60, 110), 0.93)
end

-- orçamento de luzes/sombras (tudo decorativo sem sombra; VFX não projeta sombra)
for _, d in ipairs(raiz:GetDescendants()) do
	if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
		d.Shadows = false
		if d:IsA("PointLight") then
			local nome = d.Parent and d.Parent.Name or ""
			if nome == "LuzCristal" then d.Brightness = 0.9; d.Range = 15
			elseif nome == "Chama" then d.Brightness = 1.0; d.Range = 14
			elseif nome == "Fogo" then d.Brightness = 1.3; d.Range = 18
			elseif nome == "TCristal" then d.Brightness = 1.4; d.Range = 20
			elseif d.Range > 34 then d.Range = 34 end
			end
	elseif d:IsA("BasePart") then
		local maxDim = math.max(d.Size.X, d.Size.Y, d.Size.Z)
		if (maxDim < 2.2 or d.Transparency > 0.15 or d.Material == Enum.Material.Neon) and d.CastShadow then
			d.CastShadow = false
		end
	end
end
local nLuz = 0
for _, d in ipairs(raiz:GetDescendants()) do if d:IsA("Light") then nLuz += 1 end end

local total = #raiz:GetDescendants()
return "ArenaMagia construida: " .. total .. " objetos; luzes=" .. nLuz

