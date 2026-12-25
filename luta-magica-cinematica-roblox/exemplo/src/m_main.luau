-- ============================================================================
--  MAIN (Magia): diretor da luta â€” relÃ³gio com hitstop/slow-mo, eventos, cÃ¢mera
-- ============================================================================
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local WS = game:GetService("Workspace")
local V3 = Vector3.new
local RND = math.random
local LP = Players.LocalPlayer
local cam = WS.CurrentCamera
local arena = WS:WaitForChild("ArenaMagia")

local DUR = DADOS.DUR
local COR = FX.COR
local SFX = FX.SFX
local Lighting = game:GetService("Lighting")
local UserSettings = game:GetService("UserSettings")

-- ===== grade cinematogrÃ¡fico dinÃ¢mico (CLIMA) + pulsos de impacto =====
local lc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
local lb = Lighting:FindFirstChildOfClass("BloomEffect")
local lAtm = Lighting:FindFirstChildOfClass("Atmosphere")
local lDof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
local lRaios = Lighting:FindFirstChildOfClass("SunRaysEffect")
-- v4: "grade rica" (lição SpongeBob/Avengers: exposição base menor + contraste maior + threshold de bloom 1.20) — pedra define melhor, menos leitoso
local BASE = { exp = 0.12, bloom = 0.45, sat = 0.08, contra = 0.20, brilho = 0.0, r = 236, g = 240, b = 255 }
-- {t, exp, bloom, sat, contra, tintR, tintG, tintB} (desvios sobre a base)
-- v3: topo do grade mais contido (pedra clareada pelo acabamento reflete mais; sem estourar em branco)
local CLIMA = {
	{ 0.0, 0.00, 0.00, 0.00, 0.00, 0, 0, 0 },
	{ 2.1, 0.02, 0.02, 0.01, 0.00, 0, 0, 0 },
	{ 3.1, 0.03, 0.04, 0.02, 0.01, -4, 0, 2 },
	{ 4.1, 0.04, 0.05, 0.03, 0.01, 0, 6, 0 },
	{ 4.96, 0.07, 0.07, 0.04, 0.02, 6, 4, 2 },
	{ 5.46, 0.09, 0.09, 0.05, 0.02, 8, 2, 4 },
	{ 6.06, 0.11, 0.11, 0.05, 0.03, 10, 2, 6 },
	{ 7.62, 0.14, 0.14, 0.06, 0.03, 10, 0, 8 },
	{ 8.42, 0.20, 0.22, 0.10, 0.04, 6, 4, 6 },
	{ 9.10, 0.15, 0.14, 0.07, 0.03, 0, 4, 8 },
	{ 10.02, 0.22, 0.25, 0.10, 0.05, 12, 4, 8 },
	{ 10.62, 0.18, 0.18, 0.08, 0.03, 14, 2, 8 },
	{ 11.45, 0.16, 0.14, 0.10, 0.03, 16, 8, 4 },
	{ 14.95, 0.14, 0.11, 0.12, 0.02, 18, 8, 2 },
}
local pulso = { exp = 0, bloom = 0, sat = 0, contra = 0 }
local function pulsoAdd(e, b, s, c)
	pulso.exp = math.max(pulso.exp, e or 0)
	pulso.bloom = math.max(pulso.bloom, b or 0)
	pulso.sat = math.max(pulso.sat, s or 0)
	pulso.contra = math.max(pulso.contra, c or 0)
end
local function climaEm(t)
	if t <= CLIMA[1][1] then local k = CLIMA[1] return { k[2], k[3], k[4], k[5], k[6], k[7], k[8] } end
	if t >= CLIMA[#CLIMA][1] then local k = CLIMA[#CLIMA] return { k[2], k[3], k[4], k[5], k[6], k[7], k[8] } end
	local a, b = CLIMA[1], CLIMA[2]
	for i = 1, #CLIMA - 1 do
		if t >= CLIMA[i][1] and t <= CLIMA[i + 1][1] then a, b = CLIMA[i], CLIMA[i + 1] break end
	end
	local u = (t - a[1]) / math.max(b[1] - a[1], 1e-5)
	u = u * u * (3 - 2 * u)
	local r = {}
	for j = 2, 8 do r[j - 1] = a[j] + (b[j] - a[j]) * u end
	return r
end
local function aplicarClima(t, dt)
	if not lc then return end
	local k = climaEm(t)
	local dec = math.exp(-dt * 4.5)
	pulso.exp *= dec; pulso.bloom *= dec; pulso.sat *= dec; pulso.contra *= dec
	-- teto de seguranÃ§a: mesmo somando grade + pulso, nunca passa de +0.26 stops de exposiÃ§Ã£o / +0.26 de bloom
	local eDev = math.min(k[1] + pulso.exp, 0.26)
	local bDev = math.min(k[2] + pulso.bloom, 0.26)
	Lighting.ExposureCompensation = BASE.exp + eDev
	if lb then lb.Intensity = math.max(0, BASE.bloom + bDev) end
	lc.Brightness = BASE.brilho; lc.Saturation = BASE.sat + k[3] + pulso.sat; lc.Contrast = BASE.contra + k[4] + pulso.contra
	lc.TintColor = Color3.fromRGB(math.clamp(BASE.r + k[5], 0, 255), math.clamp(BASE.g + k[6], 0, 255), math.clamp(BASE.b + k[7], 0, 255))
end

-- ===== qualidade adaptativa (celular/PC fraco suaviza pÃ³s-processamento) =====
local qualidade = 10
pcall(function()
	local q = UserSettings:GetService("UserGameSettings").SavedQualityLevel
	qualidade = (typeof(q) == "EnumItem") and q.Value or tonumber(q) or 10
end)
if qualidade <= 4 then
	if lDof then lDof.Enabled = false end
	if lRaios then lRaios.Enabled = false end
	if lb then lb.Size = 20 end
	if lAtm then lAtm.Density = lAtm.Density * 0.75 end
end

-- nuvens dinÃ¢micas (mudanÃ§a bem lenta de cobertura)
local nuvens = nil
do
	local terr = WS:FindFirstChildOfClass("Terrain")
	nuvens = terr and terr:FindFirstChildOfClass("Clouds") or nil
	if nuvens then nuvens.Enabled = true end
end

local EASE = {
	lin = function(u) return u end,
	io = function(u) if u < 0.5 then return 4 * u * u * u end return 1 - ((-2 * u + 2) ^ 3) / 2 end,
	["in"] = function(u) return u * u * u end,
	out = function(u) return 1 - (1 - u) ^ 3 end,
	outq = function(u) return 1 - (1 - u) ^ 5 end,
	out4 = function(u) return 1 - (1 - u) ^ 4 end,
	inq = function(u) return u * u end,
	outb = function(u) local c1 = 1.70158 local c3 = c1 + 1 return 1 + c3 * (u - 1) ^ 3 + c1 * (u - 1) ^ 2 end,
	sm = function(u) return u * u * (3 - 2 * u) end,
	hold = function() return 0 end,
}

-- ===== cÃ¢mera: planos (CUTS) e quadros (CAM) =====
local CAMK, CUTS, WSC = DADOS.CAM, DADOS.CUTS, DADOS.WSC
local B0, B1 = {}, {}
for i = 1, #CUTS do
	for j = 1, #CAMK do
		if math.abs(CAMK[j][1] - CUTS[i]) < 1e-6 then
			if not B0[i] then B0[i] = j end
			B1[i] = j
		end
	end
end

local function poseCam(t)
	local p = 1
	for i = 1, #CUTS do if t >= CUTS[i] then p = i end end
	local a = B1[p] or 1
	local b = B0[p + 1] or #CAMK
	local ka = CAMK[a]
	if b <= a or t <= ka[1] then
		return ka[2], ka[3], ka[4], ka[5], ka[6], ka[7], ka[8]
	end
	for j = a, b - 1 do
		local c0, c1 = CAMK[j], CAMK[j + 1]
		if t <= c1[1] then
			local u = math.clamp((t - c0[1]) / math.max(c1[1] - c0[1], 1e-6), 0, 1)
			local e = (EASE[c1[9]] or EASE.io)(u)
			return c0[2] + (c1[2] - c0[2]) * e, c0[3] + (c1[3] - c0[3]) * e, c0[4] + (c1[4] - c0[4]) * e,
				c0[5] + (c1[5] - c0[5]) * e, c0[6] + (c1[6] - c0[6]) * e, c0[7] + (c1[7] - c0[7]) * e, c0[8] + (c1[8] - c0[8]) * e
		end
	end
	local kb = CAMK[b]
	return kb[2], kb[3], kb[4], kb[5], kb[6], kb[7], kb[8]
end

-- ===== estado =====
local pastaAtores = Instance.new("Folder")
pastaAtores.Name = "MagiaAtores"
pastaAtores.Parent = WS

local lutR, lutC
local estado = "parado"
local tAnim, tReal = 0, 0
local tempoParado, tempoFim = 0, 0
local evIdx, warpIdx = 1, 1
local warpAtual = nil
local orbes, pedra, feixe, orbV = {}, nil, nil, nil
local brilhoFim = 0

local function limparTudo()
	for _, c in ipairs(pastaAtores:GetChildren()) do c:Destroy() end
	lutR, lutC = nil, nil
	orbes, pedra, feixe, orbV = {}, nil, nil, nil
	warpAtual = nil
	FX.limpar()
end

local function criarAtores()
	lutR = Rig.criarRubra("Rubra")
	lutC = Rig.criarColosso("Colosso")
	lutR.model.Parent = pastaAtores
	lutC.model.Parent = pastaAtores
end

-- posiÃ§Ã£o dos alvos dos orbes no Colosso
local function alvoOrbe(id)
	local c = lutC.peitoPos
	if id == 0 then return c + V3(0, 2.35, 0.45)
	elseif id == 1 then return c + V3(1.05, 1.15, 0.7)
	else return c + V3(-0.1, 0.3, 0.95) end
end
local VIDA_ORBE = { 93, 86, 78 }

local function destruirPedra()
	if pedra then
		for _, q in ipairs(pedra.partes) do if q.p then q.p:Destroy() end end
		pedra = nil
	end
end

local function criarPedra()
	destruirPedra()
	local defs = {
		{ CFrame.new(0, 0, 0), V3(2.7, 2.1, 2.5), Color3.fromRGB(66, 58, 96), Enum.Material.Slate },
		{ CFrame.new(0.3, 1.0, 0.2) * CFrame.Angles(0.3, 0.5, 0.1), V3(1.4, 1.3, 1.3), Color3.fromRGB(88, 78, 120), Enum.Material.Slate },
		{ CFrame.new(-0.4, 0.2, -0.6) * CFrame.Angles(0.2, 0.9, -0.2), V3(1.3, 1.2, 1.1), Color3.fromRGB(54, 46, 82), Enum.Material.Slate },
		{ CFrame.new(0.2, 0.1, 0.7) * CFrame.Angles(-0.2, 0.3, 0.3), V3(0.9, 0.9, 0.9), COR.verdeEsc, Enum.Material.Neon },
	}
	local partes = {}
	for _, d in ipairs(defs) do
		partes[#partes + 1] = { p = FX.peca(d[2], d[3], CFrame.new(), d[4], 0), off = d[1] }
	end
	pedra = { partes = partes, base = CFrame.new(lutC.maoDir.X, 0.9, lutC.maoDir.Z), estado = "mao" }
end

local function disparar(ev)
	local nome, a1, a2 = ev[2], ev[3], ev[4]
	if nome == "orbe" then
		local ini = lutR.maoDir + V3(0, 0, -0.3)
		orbes[a1] = { o = FX.criarOrbe(ini, COR.car, 0.74 + a1 * 0.08), ini = ini, t0 = tAnim, dur = a2 - tAnim }
		FX.estalo(ini, COR.rosa, 0.55 + a1 * 0.1)
		FX.som(SFX.conjurar, 0.5 + a1 * 0.06, 1.1 + a1 * 0.12)
	elseif nome == "orbeHit" then
		local ob = orbes[a1]
		if ob then FX.destruirOrbe(ob.o); orbes[a1] = nil end
		local p = alvoOrbe(a1)
		FX.estalo(p, COR.car, 1.0 + a1 * 0.3, COR.rosa)
		FX.poeira(p, 0.8, Color3.fromRGB(160, 50, 90))
		FX.som(SFX.magiaImpacto, 0.55 + a1 * 0.08, 1.0 + a1 * 0.1)
		pulsoAdd(0.04, 0.05, 0.01, 0)
		UI.vida("colosso", VIDA_ORBE[a1 + 1])
	elseif nome == "escudo" then
		FX.escudo(lutR.peitoPos, 3.4, COR.car, 0.42)
		FX.som(SFX.sinoMagia, 0.5, 1.35)
	elseif nome == "rugido" then
		pulsoAdd(0.03, 0.04, 0.02, 0)
		local pe = lutC.peitoPos
		FX.som(SFX.rugido, 0.85, 1.0)
		FX.onda(V3(1.4, 0.25, -4.6), COR.verde, 1.5, 15, 0.55)
		FX.onda(pe, COR.verde, 1.5, 13, 0.5)
		FX.onda(pe + V3(0, 1.4, 0), COR.verde, 1.2, 10, 0.45)
		FX.poeira(V3(1.4, 0.4, -4.0), 2.0)
		FX.brilhos(lutC.maoDir, COR.verde, 26, 3)
	elseif nome == "escudoImpacto" then
		local p = (lutR.peitoPos + lutR.maoEsq) * 0.5 + V3(0.8, 0.4, -2.4)
		FX.estalo(p, COR.rosa, 1.6, COR.verde)
		FX.onda(p, COR.car, 2.0, 10, 0.4)
		FX.escudo(lutR.peitoPos, 3.4, COR.car, 0.34)
		pulsoAdd(0.03, 0.06, 0.02, 0.01)
		FX.som(SFX.impacto, 0.7, 1.1)
		FX.som(SFX.magiaImpacto, 0.45, 0.85)
	elseif nome == "escudoFim" then
		FX.som(SFX.clique, 0.35, 1.6)
	elseif nome == "fuga" then
		local p = lutR.peitoPos
		FX.estalo(p, COR.car, 1.5, COR.rosa)
		FX.onda(V3(p.X, 0.3, p.Z), COR.car, 1.0, 8.5, 0.4)
		FX.som(SFX.whooshMagia, 0.55, 1.7)
		FX.brilhos(p, COR.rosa, 26, 3)
	elseif nome == "fugaChega" then
		local p = lutR.peitoPos
		FX.estalo(p, COR.rosa, 1.3, COR.car)
		FX.onda(p, COR.car, 1.2, 7.5, 0.38)
		FX.som(SFX.conjurar, 0.45, 1.45)
	elseif nome == "salto1" then
		FX.poeira(V3(1.4, 0.4, -4.4), 1.6)
		FX.onda(V3(1.4, 0.2, -4.4), COR.verde, 1.0, 6.5, 0.35)
		FX.som(SFX.impacto, 0.55, 0.7)
	elseif nome == "esmagar" then
		local p = V3((lutC.maoDir.X + lutC.maoEsq.X) * 0.5, 0, (lutC.maoDir.Z + lutC.maoEsq.Z) * 0.5)
		FX.explosao(p + V3(0, 0.5, 0), 8.2, COR.verde, 1.05, { semRachadura = true })
		FX.onda(p + V3(0, 0.2, 0), COR.verde, 1.5, 24, 0.6)
		FX.onda(p + V3(0, 0.25, 0), COR.branco, 1.0, 14, 0.45)
		FX.estalo(p + V3(0, 0.6, 0), COR.verde, 2.2, COR.branco)
		FX.poeira(p, 3.4)
		FX.fumaca(p + V3(0, 1.4, 0), 2.2, 24)
		FX.estilhacar(p, 10.5, 1.15)
		FX.som(SFX.explosaoGrande, 0.95, 0.92)
		FX.som(SFX.impacto, 0.85, 0.55)
		FX.som(SFX.pedras, 0.8, 0.9, 0.06)
		FX.popup(p + V3(0, 9.5, 0), "ESMAGOU!", COR.verde, 230)
		pulsoAdd(0.12, 0.10, 0.04, 0.02)
		UI.vida("colosso", 78)
	elseif nome == "feixeIni" then
		pulsoAdd(0.06, 0.08, 0.02, 0.01)
		feixe = { prox = 0, n = 0, est = 0.12, m1 = false, m2 = false }
		FX.som(SFX.feixe, 0.95, 1.0)
		FX.som(SFX.explosao, 0.7, 1.25)
		FX.estalo(lutC.peitoPos + V3(0, 0, 0.8), COR.rosa, 2.0, COR.branco)
		UI.vida("colosso", 70)
	elseif nome == "feixeFim" then
		local p = lutC.peitoPos
		local chao = V3(p.X, 0, p.Z)
		FX.explosao(p + V3(0, 0, 0.5), 7.4, COR.car, 1.25)
		FX.estalo(p, COR.branco, 2.4, COR.rosa)
		FX.onda(chao + V3(0, 0.2, 0), COR.car, 1.5, 20, 0.55)
		FX.estilhacar(V3(1.4, 0, -6.4), 8.5, 0.95)
		FX.poeira(chao + V3(0, 0.5, 0), 2.2)
		FX.som(SFX.explosao, 0.95, 0.95)
		FX.som(SFX.estilhacar, 0.75, 0.9)
		feixe = nil
		pulsoAdd(0.14, 0.12, 0.04, 0.02)
		UI.vida("colosso", 46)
	elseif nome == "pedra" then
		criarPedra()
		local g = V3(lutC.maoDir.X, 0.5, lutC.maoDir.Z)
		FX.poeira(g, 1.1)
		FX.estalo(g, COR.verde, 0.9, COR.branco)
		FX.som(SFX.pedras, 0.7, 0.9)
	elseif nome == "arremesso" then
		if pedra then
			pedra.estado = "voo"
			pedra.voo = { t0 = tAnim, dur = math.max(a1 - tAnim, 0.05), ini = lutC.maoDir + V3(0, 0, 0.5), alvo = lutR.peitoPos + V3(0, 0.2, 0), arco = 1.3, giro = 9 }
			FX.estalo(pedra.voo.ini, COR.verde, 0.9, COR.branco)
			FX.som(SFX.whooshMagia, 0.55, 0.85)
		end
	elseif nome == "rebater" then
		if pedra then
			local p = pedra.base.Position
			pedra.estado = "voo"
			pedra.voo = { t0 = tAnim, dur = math.max(a1 - tAnim, 0.05), ini = p, alvo = V3(14.3, 8.6, 7.95), arco = 0.6, giro = 16 }
		end
		local p = lutR.maoDir + V3(0, 0.2, -0.8)
		FX.estalo(p, COR.rosa, 1.9, COR.branco)
		FX.onda(p, COR.car, 1.5, 10, 0.36)
		FX.estalo(lutR.maoDir, COR.branco, 1.2, COR.rosa)
		FX.som(SFX.magiaImpacto, 0.85, 1.3)
		FX.som(SFX.whooshMagia, 0.5, 2.0)
		FX.popup(lutR.maoDir + V3(0, 2.2, -1), "REBATEU!", COR.rosa, 200)
		pulsoAdd(0.07, 0.08, 0.03, 0.01)
	elseif nome == "pilar" then
		pulsoAdd(0.14, 0.12, 0.05, 0.02)
		destruirPedra()
		local p = V3(15.0, 8.6, 8.0)
		FX.explosao(p, 7.2, COR.car, 1.3, { fundo = COR.branco })
		FX.estalo(p, COR.rosa, 2.6, COR.branco)
		FX.onda(V3(16, 0.3, 8), COR.car, 1.5, 20, 0.55)
		FX.estilhacar(V3(14.6, 0, 7.6), 7.0, 1.1)
		FX.destruirPilares(V3(16, 0, 8), 4.5, 1.15, V3(-0.8, 0, 0.5))
		FX.poeira(V3(16, 1.2, 8), 2.8)
		FX.fumaca(V3(15, 4.5, 8), 2.0, 24)
		FX.som(SFX.explosaoGrande, 0.95, 1.05)
		FX.som(SFX.estilhacar, 0.85, 0.85)
		FX.som(SFX.pedras, 0.8, 0.8, 0.08)
		FX.popup(V3(15, 15, 8), "PILAR!", COR.rosa, 250)
	elseif nome == "rugido2" then
		local pe = lutC.peitoPos
		local ch = V3(pe.X, 0.3, pe.Z)
		FX.som(SFX.rugido, 0.8, 1.1)
		FX.som(SFX.rugidoLonge, 0.5, 1.0)
		FX.onda(ch, COR.verde, 1.5, 17, 0.55)
		FX.onda(pe, COR.verde, 1.2, 12, 0.45)
		FX.poeira(ch + V3(0, 0.3, 0), 2.4)
		FX.brilhos(pe, COR.verde, 40, 5)
	elseif nome == "salto2" then
		local p = V3(1.4, 0.3, -6.3)
		FX.poeira(p, 2.0)
		FX.onda(p, COR.verde, 1.2, 9, 0.4)
		FX.estilhacar(p, 2.6, 0.7)
		FX.som(SFX.impacto, 0.7, 0.65)
	elseif nome == "nova" then
		local maos = (lutR.maoDir + lutR.maoEsq) * 0.5
		local c = maos:Lerp(lutC.peitoPos, 0.38)
		local ch = V3(c.X, 0, c.Z + 0.5)
		FX.explosao(c, 11.5, COR.car, 1.6, { fundo = COR.branco })
		FX.explosao(c + V3(-2.5, -1.5, -1.5), 6.5, COR.rosa, 1.0, { semRachadura = true })
		FX.explosao(c + V3(2.4, 1.2, 1.6), 5.5, COR.roxo, 0.9, { semRachadura = true, semFumaca = true })
		FX.pilar(c, COR.rosa, 50, 3.0)
		FX.estalo(c, COR.branco, 3.2, COR.rosa)
		FX.estilhacar(ch, 11.5, 1.3)
		FX.onda(ch + V3(0, 0.2, 0), COR.car, 2.0, 38, 0.75)
		FX.onda(ch + V3(0, 0.3, 0), COR.rosa, 1.4, 22, 0.5)
		FX.poeira(ch + V3(0, 0.5, 0), 4.8)
		FX.fumaca(ch + V3(0, 2, 0), 2.8, 32)
		FX.brilhos(c, COR.rosa, 100, 10)
		FX.som(SFX.explosaoEnorme, 1.0, 1.0)
		FX.som(SFX.magiaImpacto, 0.85, 0.82)
		FX.som(SFX.estilhacar, 0.6, 1.0, 0.08)
		FX.popup(c + V3(0, 8.2, 0), "NOVA!", COR.rosa, 300)
		pulsoAdd(0.22, 0.20, 0.08, 0.04)
		UI.vida("colosso", 30)
	elseif nome == "queda" then
		local p = lutC.peitoPos
		local ch = V3(p.X, 0.2, p.Z + 0.3)
		FX.poeira(ch, 3.8)
		FX.fumaca(ch + V3(0, 0.8, 0), 2.4, 26)
		FX.onda(ch, COR.verde, 1.5, 24, 0.55)
		FX.onda(ch, COR.branco, 1.0, 14, 0.4)
		FX.estalo(ch + V3(0, 0.5, 0), COR.verde, 1.7, COR.branco)
		FX.estilhacar(V3(1.4, 0, -2.7), 9.0, 1.0)
		FX.som(SFX.explosaoGrande, 0.75, 0.82)
		FX.som(SFX.impacto, 0.9, 0.55)
		FX.som(SFX.pedras, 0.8, 0.72, 0.05)
		pulsoAdd(0.05, 0.05, 0.02, 0)
		UI.vida("colosso", 24)
	elseif nome == "relampago" then
		pulsoAdd(0.09, 0.10, 0.02, 0.01)
		local b = V3(lutC.peitoPos.X, 0.35, lutC.peitoPos.Z)
		local pos
		if a1 == 0 then pos = b + V3(-1.9, 0, 1.3)
		elseif a1 == 1 then pos = b + V3(1.3, 0, 0.5)
		else pos = b + V3(-0.5, 0, 3.2) end
		FX.relampago(pos, COR.roxo, 48)
		FX.estilhacar(pos, 2.8, 0.65)
		FX.som(SFX.trovao, 0.85, 0.95 + a1 * 0.07)
		FX.som(SFX.estilhacar, 0.55, 1.25, 0.04)
		UI.vida("colosso", ({ 21, 16, 12 })[a1 + 1])
	elseif nome == "julgamento" then
		local p = lutC.peitoPos
		local ch = V3(p.X, 0, p.Z)
		FX.pilar(ch, COR.car, 120, 5.0)
		FX.pilar(ch, COR.rosa, 88, 1.8)
		FX.pilar(ch, COR.rosa, 70, 9.0)
		FX.explosao(ch + V3(0, 1.2, 0), 14.0, COR.car, 1.7, { fundo = COR.rosa })
		FX.explosao(ch + V3(-3.5, 1.8, -2.5), 9.5, COR.rosa, 1.2)
		FX.explosao(ch + V3(4.0, 1.8, 2.6), 8.5, COR.roxo, 1.15)
		FX.estalo(ch + V3(0, 1.5, 0), COR.branco, 3.0, COR.rosa)
		FX.estilhacar(ch, 17, 1.7)
		FX.destruirPilares(V3(-6, 0, -4.5), 9.0, 1.05, V3(-0.9, 0, -0.4))
		FX.destruirExtras(V3(0, 0, -3), 24, 1.15)
		FX.poeira(ch, 6.0)
		FX.fumaca(ch + V3(0, 2.2, 0), 3.6, 38)
		FX.onda(ch + V3(0, 0.25, 0), COR.car, 2.5, 46, 0.85)
		FX.onda(ch + V3(0, 0.3, 0), COR.branco, 1.5, 30, 0.6)
		FX.onda(ch + V3(0, 0.35, 0), COR.rosa, 2.0, 38, 0.7)
		FX.brilhos(ch + V3(0, 3, 0), COR.rosa, 110, 12)
		FX.brilhos(ch + V3(0, 4, 0), COR.rosa, 50, 12)
		FX.som(SFX.explosaoEnorme, 1.0, 0.9)
		FX.som(SFX.trovao, 0.9, 0.85, 0.04)
		FX.som(SFX.estilhacar, 0.85, 0.8, 0.1)
		FX.som(SFX.sinoMagia, 0.55, 0.8)
		FX.popup(ch + V3(0, 11.5, 0), "JULGAMENTO!", COR.branco, 360)
		pulsoAdd(0.16, 0.12, 0.08, 0.04)
		UI.vida("colosso", 0)
	elseif nome == "torre" then
		pulsoAdd(0.05, 0.05, 0.02, 0)
		FX.desabarTorre(V3(-0.72, 0, 0.62), 0.95)
		FX.poeira(V3(0, 3, -18.5), 3.5)
		FX.fumaca(V3(0, 4, -18.5), 3.0, 30)
		FX.estilhacar(V3(-2, 0, -14), 9.0, 0.8)
		FX.som(SFX.creak, 0.7, 1.5)
		FX.som(SFX.tremor, 0.55, 1.0)
		FX.som(SFX.desabamento, 0.95, 0.95, 0.15)
		FX.som(SFX.pedras, 0.8, 0.72, 0.3)
	elseif nome == "poeiraTorre" then
		local dir = V3(-0.72, 0, 0.62)
		local T0 = V3(0, 0, -19)
		local ds = { 8, 13.5, 18.5, 23 }
		local hs = { 2.6, 3.6, 2.8, 1.8 }
		local p = T0 + dir * ds[a1 + 1]
		local q = V3(p.X, hs[a1 + 1], p.Z)
		FX.poeira(q, 3.4)
		FX.fumaca(q + V3(0, 1, 0), 2.6, 24)
		if a1 >= 1 then FX.estilhacar(V3(p.X, 0, p.Z), 7.0, 0.8) end
		FX.som(SFX.pedras, 0.7 + a1 * 0.05, 0.75 + a1 * 0.06)
		if a1 == 2 then FX.som(SFX.desabamento, 0.7, 1.1) end
		if a1 == 3 then
			FX.brilhos(q + V3(0, 2, 0), COR.roxo, 60, 8)
			FX.estalo(q + V3(0, 1, 0), COR.roxo, 1.8, COR.branco)
		end
	elseif nome == "card" then
		UI.cardFinalVis(true)
		pulsoAdd(0.04, 0.06, 0.03, 0)
		FX.som(SFX.sinoMagia, 0.6, 0.9)
	elseif nome == "orbeVitoria" then
		orbV = FX.criarOrbe(lutR.maoDir + V3(0, 0.6, 0), COR.car, 0.55)
		FX.som(SFX.conjurar, 0.45, 1.4)
	elseif nome == "brilhos" then
		if a1 == 0 then FX.brilhos(lutR.peitoPos, COR.rosa, 46, 6)
		elseif a1 == 1 then FX.brilhos(V3(5.5, 7, 7), COR.rosa, 44, 8)
		elseif a1 == 2 then FX.brilhos(V3(-10, 7, 2), COR.car, 52, 9)
		else FX.brilhos(V3(1.4, 4, -2.6), COR.rosa, 40, 7) end
		FX.som(SFX.sinoMagia, 0.3, 1.25 + a1 * 0.08)
	elseif nome == "fim" then
		estado = "fim"
		tempoFim = 0
	end
end
local function atualizarOrbes()
	for id, ob in pairs(orbes) do
		if ob.o then
			local u = math.clamp((tAnim - ob.t0) / ob.dur, 0, 1)
			local p = ob.ini:Lerp(alvoOrbe(id), u) + V3(0, math.sin(u * math.pi) * 1.15, 0)
			FX.moverOrbe(ob.o, p)
		end
	end
end

local function atualizarPedra()
	if not pedra then return end
	local base
	if pedra.estado == "mao" and lutC then
		base = CFrame.new(lutC.maoDir + V3(0, -0.1, 0.45)) * CFrame.Angles(math.sin(tAnim * 8) * 0.12, tAnim * 2.2, 0)
	elseif pedra.estado == "voo" then
		local v = pedra.voo
		local u = math.clamp((tAnim - v.t0) / v.dur, 0, 1)
		local p = v.ini:Lerp(v.alvo, u) + V3(0, math.sin(u * math.pi) * v.arco, 0)
		base = CFrame.new(p) * CFrame.Angles(tAnim * v.giro, tAnim * 2.6, tAnim * 1.7)
	else
		base = pedra.base
	end
	pedra.base = base
	for _, q in ipairs(pedra.partes) do q.p.CFrame = base * q.off end
end

local function atualizarFeixe(dt)
	if not feixe or not lutR or not lutC then return end
	if tAnim < 5.44 or tAnim > 6.03 then return end
	local b = lutC.peitoPos + V3(0, 0, 0.85)
	local a = (lutR.maoDir + lutR.maoEsq) * 0.5
	feixe.prox -= dt
	if feixe.prox <= 0 then
		feixe.prox = 0.05
		feixe.n += 1
		local pul = 0.5 + 0.5 * math.sin(tReal * 34)
		FX.feixe(a, b, COR.car, 1.65 + pul * 0.55, 0.15, COR.branco)
		if feixe.n % 2 == 0 then
			FX.feixe(lutR.maoDir, b, COR.rosa, 0.8, 0.12, COR.branco)
			FX.feixe(lutR.maoEsq, b, COR.rosa, 0.8, 0.12, COR.branco)
		end
	end
	feixe.est -= dt
	if feixe.est <= 0 then
		feixe.est = 0.14
		FX.estalo(b, COR.rosa, 0.85 + RND() * 0.35, COR.branco)
		if RND() < 0.45 then FX.som(SFX.impacto, 0.28, 1.5 + RND() * 0.3) end
	end
	if not feixe.m1 and tAnim >= 5.72 then feixe.m1 = true UI.vida("colosso", 62) end
	if not feixe.m2 and tAnim >= 5.9 then feixe.m2 = true UI.vida("colosso", 53) end
end

local function aplicarCam(posT, agora)
	local tx, ty, tz, az, el, dist, fov = poseCam(posT)
	if estado == "parado" then
		az += math.sin(agora * 0.24) * 9
		dist += math.sin(agora * 0.17) * 2.2
		tx += math.sin(agora * 0.13) * 1.4
		ty += math.cos(agora * 0.21) * 0.35
	elseif estado == "fim" then
		az += math.sin(agora * 0.3) * 3.0
		dist += math.sin(agora * 0.23) * 0.5
	end
	local azr, elr = math.rad(az), math.rad(el)
	local alvo = V3(tx, ty, tz)
	local pos = alvo + V3(math.sin(azr) * math.cos(elr), math.sin(elr), math.cos(azr) * math.cos(elr)) * dist
	local ox, oy, roll, punch = 0, 0, 0, 0
	if estado ~= "parado" then
		-- deriva orgÃ¢nica de cÃ¢mera (respiraÃ§Ã£o de operador de cÃ¢mera)
		if estado == "luta" then
			ox += math.sin(agora * 0.9) * 0.035
			oy += math.cos(agora * 0.63) * 0.025
			roll += math.sin(agora * 0.45) * 0.12
		end
		for i, w in ipairs(WSC) do
			local d = posT - w[1]
			if d >= 0 and d <= w[2] then
				local q = 1 - d / w[2]
				q *= q
				local f = agora * 46 + i * 2.1
				ox += w[3] * q * (math.sin(f * 1.13 + i) * 0.7 + math.sin(f * 2.71 + i * 0.5) * 0.3)
				oy += w[3] * q * (math.cos(f * 0.97 + i * 1.3) * 0.7 + math.sin(f * 3.1 + i * 0.9) * 0.3)
				roll += w[4] * q * (math.sin(f * 0.81 + i * 0.7) * 0.7 + math.sin(f * 2.2 + i) * 0.3)
				punch += w[5] * q
			end
		end
	end
	local base = CFrame.lookAt(pos, alvo)
	local off = base.RightVector * ox + base.UpVector * oy
	local c = WS.CurrentCamera
	if c then
		c.CameraType = Enum.CameraType.Scriptable
		c.CFrame = CFrame.lookAt(pos + off, alvo + off) * CFrame.Angles(0, 0, math.rad(roll))
		c.FieldOfView = math.clamp(fov + punch + math.sin(agora * 0.9) * 0.12, 20, 105)
	end
end

local function irParaParado()
	estado = "parado"
	tAnim, tempoParado, tempoFim = 0, 0, 0
	evIdx, warpIdx = 1, 1
	limparTudo()
	criarAtores()
	UI.reset(true)
	UI.letterbox(false)
end

local function iniciarLuta()
	estado = "luta"
	tAnim, tempoFim, brilhoFim = 0, 0, 0
	evIdx, warpIdx = 1, 1
	limparTudo()
	criarAtores()
	UI.reset(false)
	UI.letterbox(true)
end

local function quadro(dt)
	dt = math.min(dt, 1 / 20)
	tReal += dt
	if nuvens then
		nuvens.Cover = 0.55 + math.sin(tReal * 0.07) * 0.05
		nuvens.Density = 0.5 + math.sin(tReal * 0.045 + 1.3) * 0.06
	end
	if estado == "parado" then
		tempoParado += dt
		if lutR then
			Rig.aplicarRubra(lutR, DADOS.R, 0, DADOS.RUBRA_BASE, tReal, nil)
			Rig.aplicarColosso(lutC, DADOS.C, 0, DADOS.COLOSSO_BASE, tReal, nil)
		end
		FX.tick(dt)
		aplicarClima(0, dt)
		aplicarCam(0, tReal)
		if tempoParado > 2.4 then iniciarLuta() end
		return
	end
	if estado == "fim" then
		tempoFim += dt
		Rig.aplicarRubra(lutR, DADOS.R, DUR, DADOS.RUBRA_BASE, tReal, nil)
		Rig.aplicarColosso(lutC, DADOS.C, DUR, DADOS.COLOSSO_BASE, tReal, nil)
		if orbV then FX.moverOrbe(orbV, lutR.maoDir + V3(0, 0.62 + math.sin(tReal * 3.2) * 0.12, 0)) end
		brilhoFim -= dt
		if brilhoFim <= 0 then
			brilhoFim = 0.62
			FX.brilhos(lutR.peitoPos + V3((RND() - 0.5) * 6, (RND() - 0.5) * 4, (RND() - 0.5) * 6), COR.rosa, 16, 3)
		end
		FX.tick(dt)
		aplicarClima(DUR, dt)
		aplicarCam(DUR, tReal)
		if tempoFim > 3.4 then irParaParado() end
		return
	end
	-- ===== luta =====
	local vel = 1
	if warpAtual then
		if warpAtual.cong > 0 then
			warpAtual.cong -= dt
			vel = 0
		elseif warpAtual.slow > 0 then
			warpAtual.slow -= dt
			vel = warpAtual.vel
		else
			warpAtual = nil
		end
	end
	if not warpAtual and warpIdx <= #DADOS.WARPS then
		local w = DADOS.WARPS[warpIdx]
		if tAnim < w[1] and tAnim + dt >= w[1] then
			vel = (w[1] - tAnim) / dt
			warpAtual = { cong = w[2], slow = w[3], vel = w[4] }
			warpIdx += 1
		end
	end
	tAnim = math.min(DUR, tAnim + dt * vel)
	while evIdx <= #DADOS.EV and tAnim >= DADOS.EV[evIdx][1] do
		local ok, err = pcall(disparar, DADOS.EV[evIdx])
		if not ok then warn("[Magia] evento " .. tostring(DADOS.EV[evIdx][2]) .. ": " .. tostring(err)) end
		evIdx += 1
	end
	if lutR and lutC and estado == "luta" then
		Rig.aplicarRubra(lutR, DADOS.R, tAnim, DADOS.RUBRA_BASE, tAnim, nil)
		Rig.aplicarColosso(lutC, DADOS.C, tAnim, DADOS.COLOSSO_BASE, tAnim, nil)
	end
	atualizarOrbes()
	atualizarPedra()
	atualizarFeixe(dt)
	if orbV and lutR then FX.moverOrbe(orbV, lutR.maoDir + V3(0, 0.62 + math.sin(tReal * 3.2) * 0.12, 0)) end
	FX.tick(dt)
	aplicarClima(tAnim, dt)
	aplicarCam(tAnim, tReal)
end

-- ===== inicializaÃ§Ã£o =====
UI.aoClicar = function() iniciarLuta() end
LP.Chatted:Connect(function(msg)
	if string.find(string.lower(tostring(msg)), "magia", 1, true) then iniciarLuta() end
end)
FX.prepararCenario(arena)
UI.criar()
irParaParado()

local erros = 0
RS:BindToRenderStep("MagiaLuta", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local ok, err = pcall(quadro, dt)
	if not ok and erros < 4 then
		erros += 1
		warn("[Magia] erro no quadro: " .. tostring(err))
	end
	if UI.gui then
		UI.gui:SetAttribute("Estado", estado)
		UI.gui:SetAttribute("TAnim", math.floor(tAnim * 1000) / 1000)
		UI.gui:SetAttribute("VFX", #FX.pasta:GetChildren())
	end
end)
