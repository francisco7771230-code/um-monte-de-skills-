-- acabamento_arena.luau — passe de acabamento da arena (rodar no Edit, idempotente).
-- 1) clareia a pedra (ruínas/torre/pilares/chão/cristais saíam pretos sob o eclipse)
-- 2) esculpe cornijas/plintos/faixas/coroas quebradas + contrafortes nas ruínas (silhueta legível sem Blender)
-- 3) acende 4 luzes de luar frias (sem sombra) para graxear a pedra e dar profundidade
-- Uso: node luau.mjs Edit acabamento_arena.luau
local WS = game:GetService("Workspace")
local L = game:GetService("Lighting")
local RGB = Color3.fromRGB
local arena = WS:FindFirstChild("ArenaMagia")
if not arena then return "sem ArenaMagia" end

-- Pedra CINZA-NEUTRA (levemente quente) para a luz azul do luar não "saturar" tudo em azul.
local PEDRA_ESC = RGB(82, 78, 88)   -- era 26,22,40 (preto)
local PEDRA_MED = RGB(100, 96, 106) -- era 44,38,64
local PEDRA_CLR = RGB(120, 116, 124)-- era 62,54,88
local PEDRA_ZERO = RGB(52, 48, 64)
local PEDRA_CHAO_ESC = RGB(26, 24, 38)
local PEDRA_LAJ = RGB(84, 80, 96)

local function perto(c, r, g, b, tol)
	return math.abs(c.R * 255 - r) <= tol and math.abs(c.G * 255 - g) <= tol and math.abs(c.B * 255 - b) <= tol
end
-- mapa de qualquer geração anterior de cor para a cor final (idempotente)
local mapa = {
	{ { 26, 22, 40 }, PEDRA_ESC }, { { 44, 38, 64 }, PEDRA_MED }, { { 62, 54, 88 }, PEDRA_CLR },
	{ { 74, 70, 102 }, PEDRA_ESC }, { { 92, 88, 124 }, PEDRA_MED }, { { 112, 108, 144 }, PEDRA_CLR },
	{ { 60, 58, 80 }, PEDRA_ESC }, { { 76, 74, 98 }, PEDRA_MED }, { { 94, 92, 114 }, PEDRA_CLR },
}
local function corPedra(c)
	for _, par in ipairs(mapa) do
		local o = par[1]
		if perto(c, o[1], o[2], o[3], 3) then return par[2] end
	end
	return nil
end

-- ===== 1. clarear a pedra =====
local nMuros = 0
for _, g in ipairs({ "Ruinas", "Torre", "Pilares", "Cristais" }) do
	local pasta = arena:FindFirstChild(g)
	if pasta then
		for _, d in ipairs(pasta:GetChildren()) do
			if d:IsA("BasePart") and d.Material ~= Enum.Material.Neon then
				local nova = corPedra(d.Color)
				if nova then d.Color = nova end
			end
		end
	end
end
local chao = arena:FindFirstChild("Chao")
if chao then
	for _, d in ipairs(chao:GetChildren()) do
		if d:IsA("BasePart") and d.Material ~= Enum.Material.Neon then
			local c = d.Color
			if perto(c, 26, 22, 40, 4) or perto(c, 60, 56, 86, 4) or perto(c, 40, 38, 60, 4) then d.Color = PEDRA_ZERO
			elseif perto(c, 10, 8, 20, 3) or perto(c, 30, 28, 46, 3) or perto(c, 22, 20, 36, 3) then d.Color = PEDRA_CHAO_ESC end
		end
	end
end
-- lajotas do centro: um pouco mais claras para ler o relevo
local laj = arena:FindFirstChild("Lajotas")
if laj then
	for _, d in ipairs(laj:GetChildren()) do
		if d:IsA("BasePart") then
			local c = d.Color
			if perto(c, 56, 48, 82, 4) or perto(c, 86, 80, 116, 4) or perto(c, 72, 68, 96, 4) then d.Color = PEDRA_LAJ end
		end
	end
end

-- ===== 2. detalhes arquitetônicos das ruínas =====
local veio = arena:FindFirstChild("DetalhesRuinas")
if veio then veio:Destroy() end
veio = Instance.new("Folder")
veio.Name = "DetalhesRuinas"
veio.Parent = arena

local ruinas = arena:FindFirstChild("Ruinas")
local function peca(nome, size, cf, cor, mat)
	local p = Instance.new("Part")
	p.Name = nome
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = cor
	p.Material = mat or Enum.Material.Slate
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = veio
	return p
end
local function sombra(p, interno)
	-- só as peças grandes que encostam no chão projetam sombra (custo controlado)
	p.CastShadow = interno and false or false
end

if ruinas then
	for _, m in ipairs(ruinas:GetChildren()) do
		if m:IsA("BasePart") and m.Name:match("^Muro%d+$") then
			nMuros += 1
			local pos, sz = m.Position, m.Size
			local w, h, d = sz.X, sz.Y, sz.Z
			local topo = pos.Y + h / 2
			local fundo = pos.Y - h / 2
			-- plinto
			local pl = peca("Plinto_" .. m.Name, Vector3.new(w + 1.8, 1.8, d + 1.8), CFrame.new(pos.X, fundo + 0.9, pos.Z), PEDRA_MED)
			-- cornija no topo
			local co = peca("Cornija_" .. m.Name, Vector3.new(w + 1.6, 1.3, d + 1.6), CFrame.new(pos.X, topo - 0.65, pos.Z), PEDRA_CLR)
			-- faixa horizontal a ~62% da altura
			local yf = fundo + h * 0.62
			local fa = peca("Faixa_" .. m.Name, Vector3.new(w + 0.7, 0.7, d + 0.7), CFrame.new(pos.X, yf, pos.Z), PEDRA_CLR)
			-- coroa quebrada (cunha inclinada para dentro) — variação determinística
			local s = ((nMuros * 37) % 10) / 10
			local lw = w * (0.42 + 0.12 * s)
			local lh = 1.4 + 1.6 * s
			local off = (s - 0.5) * w * 0.35
			-- vetor do muro para a arena (origem)
			local px, pz = -pos.X, -pos.Z
			local pl_ = math.sqrt(px * px + pz * pz)
			px, pz = px / pl_, pz / pl_
			local alvo = Vector3.new(pos.X + px * 20 + pz * off, topo + lh / 2, pos.Z + pz * 20 - px * off)
			local cfw = CFrame.lookAt(Vector3.new(pos.X + pz * off, topo + lh / 2, pos.Z - px * off), alvo)
			local cunha = Instance.new("WedgePart")
			cunha.Name = "Coroa_" .. m.Name
			cunha.Anchored = true
			cunha.Size = Vector3.new(lw, lh, d * 0.6)
			cunha.CFrame = cfw
			cunha.Color = PEDRA_MED
			cunha.Material = Enum.Material.Slate
			cunha.CastShadow = false
			cunha.Parent = veio
			-- contrafortes na face voltada para a arena
			local ax, az = math.abs(px), math.abs(pz)
			if ax >= az then
				local fx = pos.X + (px > 0 and 1 or -1) * (w / 2 + 0.3)
				for _, sinal in ipairs({ -1, 1 }) do
					local zz = pos.Z + sinal * (d / 2 - 1.8)
					peca("Contraforte_" .. m.Name, Vector3.new(1.2, h, 1.2), CFrame.new(fx + (px > 0 and 0.3 or -0.3), pos.Y, zz), PEDRA_MED)
				end
			else
				local fz = pos.Z + (pz > 0 and 1 or -1) * (d / 2 + 0.3)
				for _, sinal in ipairs({ -1, 1 }) do
					local xx = pos.X + sinal * (w / 2 - 1.8)
					peca("Contraforte_" .. m.Name, Vector3.new(1.2, h, 1.2), CFrame.new(xx, pos.Y, fz + (pz > 0 and 0.3 or -0.3)), PEDRA_MED)
				end
			end
		end
	end
end

-- ===== 3. luz de luar (PointLights frias, sem sombra) =====
local vl = arena:FindFirstChild("LuzesLua")
if vl then vl:Destroy() end
vl = Instance.new("Folder")
vl.Name = "LuzesLua"
vl.Parent = arena
local function luzLua(nome, pos, cor, brilho, raio)
	local host = Instance.new("Part")
	host.Name = "Host_" .. nome
	host.Anchored = true
	host.CanCollide = false
	host.CanQuery = false
	host.CanTouch = false
	host.CastShadow = false
	host.Transparency = 1
	host.Size = Vector3.new(0.2, 0.2, 0.2)
	host.Position = pos
	host.Parent = vl
	local l = Instance.new("PointLight")
	l.Name = nome
	l.Color = cor
	l.Brightness = brilho
	l.Range = raio
	l.Shadows = false
	l.Parent = host
	return l
end
luzLua("LuaAlta", Vector3.new(0, 34, -28), RGB(150, 168, 255), 1.0, 82)
luzLua("LuaNorte", Vector3.new(0, 28, -50), RGB(140, 160, 250), 0.7, 62)
luzLua("LuaOeste", Vector3.new(-32, 26, 8), RGB(150, 168, 255), 0.55, 50)
luzLua("LuaLeste", Vector3.new(32, 26, 8), RGB(150, 168, 255), 0.55, 50)
luzLua("LuaSul", Vector3.new(0, 14, 26), RGB(140, 156, 240), 0.4, 40)
-- preenchem o "corredor" sul (card inicial e planos frontais): sem elas as ruínas laterais viram blocos pretos
luzLua("LuaSulOeste", Vector3.new(-14, 16, 30), RGB(140, 160, 250), 0.6, 42)
luzLua("LuaSulLeste", Vector3.new(14, 16, 30), RGB(140, 160, 250), 0.6, 42)

-- ===== 4. ambiente de volta ao eclipse (só um toque mais azul) =====
L.OutdoorAmbient = RGB(50, 58, 108)
L.Ambient = RGB(18, 20, 42)

local nDet = #veio:GetChildren()
return string.format("Acabamento ok: muros=%d detalhes=%d luzesLua=%d | OutdoorAmbient=%s Ambient=%s",
	nMuros, nDet, #vl:GetChildren(), tostring(L.OutdoorAmbient), tostring(L.Ambient))
