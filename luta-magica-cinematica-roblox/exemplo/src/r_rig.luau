-- ============================================================================
--  RIG (Magia): Rubra (feiticeira flutuante) e Colosso (bruto colossal)
--  Animação por CFrame puro; canais em graus/studs; escala S por personagem.
-- ============================================================================
local Rig = (function()
	local RAD = math.rad
	local V3 = Vector3.new

	local function orientar(p, y, r)
		return CFrame.Angles(RAD(p or 0), RAD(y or 0), RAD(r or 0))
	end

	local function pares(flat)
		local ps = table.create(#flat // 2)
		for i = 1, #flat, 2 do
			ps[#ps + 1] = { flat[i], flat[i + 1] }
		end
		return ps
	end

	local function preparar(tab)
		local out = {}
		for k, flat in pairs(tab) do
			out[k] = pares(flat)
		end
		return out
	end

	local function amostrar(ps, t)
		local n = #ps
		if t <= ps[1][1] then return ps[1][2] end
		if t >= ps[n][1] then return ps[n][2] end
		local lo, hi = 1, n
		while lo < hi do
			local mid = (lo + hi + 1) // 2
			if ps[mid][1] <= t then
				lo = mid
			else
				hi = mid - 1
			end
		end
		local a, b = ps[lo], ps[lo + 1]
		local dur = b[1] - a[1]
		if dur <= 0 then return b[2] end
		return a[2] + (b[2] - a[2]) * ((t - a[1]) / dur)
	end

	-- tamanhos unitários (multiplicados por S em esqueleto)
	local D = {
		ombroX = 1.34, ombroY = 0.86, braco = 0.85, antebraco = 0.95,
		cabPivY = 1.02, cabY = 0.82,
		quadrilX = 0.5, coxa = 0.9, canela = 0.85, solaY = -1.26, solaZ = -0.26,
	}

	-- esqueleto: devolve CFrames das juntas (já escalados por S) + parâmetros
	local function esqueleto(tab, t, base, yawBase, respiro, S, mistura)
		local function g(c)
			local v = tab[c]
			local a
			if type(v) == "number" then
				a = v
			elseif v then
				a = amostrar(v, t)
			else
				a = 0
			end
			if mistura then
				local mv = mistura.tab[c]
				local b = 0
				if type(mv) == "number" then
					b = mv
				elseif mv then
					b = amostrar(mv, mistura.t)
				end
				a = b + (a - b) * mistura.k
			end
			return a
		end
		local amp = g("lifeAmp")
		local b1 = respiro and math.sin(respiro * 2.1) or 0
		local b2 = respiro and math.sin(respiro * 2.1 + 0.9) or 0

		local rotBase = CFrame.Angles(0, RAD(yawBase), 0)
		local RR = rotBase * orientar(g("rootPitch"), g("rootYaw"), g("rootRoll"))

		local function perna(side, sw, ra, kn)
			local quadril = CFrame.new(side * D.quadrilX, -1, 0) * orientar(sw, 0, side * ra)
			local joelho = quadril * CFrame.new(0, -D.coxa, 0) * CFrame.Angles(-RAD(kn), 0, 0)
			local sola = (joelho * CFrame.new(0, D.solaY, D.solaZ)).Position
			return quadril, joelho, sola
		end
		local qD, jD, sD = perna(1, g("legRSwing"), g("legRRaise"), g("kneeR"))
		local qE, jE, sE = perna(-1, g("legLSwing"), g("legLRaise"), g("kneeL"))
		local solaMin = (sD.Y < sE.Y) and sD or sE
		local lowW = (RR * (solaMin * S)).Y
		local autoUp = -(3 * S + lowW)
		local ge = math.clamp(g("groundEnv"), 0, 1)
		local up = g("rootUp") * (1 - ge) + autoUp * ge

		local desloc = rotBase * V3(g("rootSide"), up, -g("rootFwd"))
		local F = CFrame.new(base + V3(0, 3 * S, 0) + desloc) * RR

		local torso = F * orientar(g("torsoPitch") + b2 * 1.5 * amp, g("torsoYaw") + b1 * 2.2 * amp, g("torsoRoll"))
		local cabPiv = torso * CFrame.new(0, D.cabPivY * S, 0) * orientar(g("headPitch") + b1 * 1.4 * amp, g("headYaw") - b2 * 1.8 * amp, g("headRoll"))
		local cab = cabPiv * CFrame.new(0, D.cabY * S, 0)

		local ombroD = torso * CFrame.new(D.ombroX * S, D.ombroY * S, 0) * orientar(g("armRSwing") + b2 * 4 * amp, g("armRYaw"), g("armRRaise") + b1 * 2.4 * amp)
		local cotD = ombroD * CFrame.new(0, -D.braco * S, 0) * orientar(g("elbowR"), 0, 0)
		local ombroE = torso * CFrame.new(-D.ombroX * S, D.ombroY * S, 0) * orientar(g("armLSwing") - b2 * 4 * amp, -g("armLYaw"), -g("armLRaise") + b1 * 2.4 * amp)
		local cotE = ombroE * CFrame.new(0, -D.braco * S, 0) * orientar(g("elbowL"), 0, 0)

		local quadrilD = F * CFrame.new(D.quadrilX * S, -S, 0) * orientar(g("legRSwing"), 0, g("legRRaise"))
		local joelhoD = quadrilD * CFrame.new(0, -D.coxa * S, 0) * orientar(-g("kneeR"), 0, 0)
		local quadrilE = F * CFrame.new(-D.quadrilX * S, -S, 0) * orientar(g("legLSwing"), 0, -g("legLRaise"))
		local joelhoE = quadrilE * CFrame.new(0, -D.coxa * S, 0) * orientar(-g("kneeL"), 0, 0)

		return {
			F = F, torso = torso, cabPiv = cabPiv, cab = cab, S = S,
			ombroD = ombroD, cotD = cotD, ombroE = ombroE, cotE = cotE,
			quadrilD = quadrilD, joelhoD = joelhoD, quadrilE = quadrilE, joelhoE = joelhoE,
			g = g, amp = amp, b1 = b1, b2 = b2, magia = g("magia"), respiro = respiro or 0, t = t,
		}
	end

	local function novaPeca(model, nome, size, cor, mat, trans, refl)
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
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Color = cor
		p.Transparency = trans or 0
		if refl then p.Reflectance = refl end
		p.Parent = model
		return p
	end

	-- ========================================================================
	--  RUBRA — feiticeira do caos (flutua; capa, cabelo e aura)
	-- ========================================================================
	local function criarRubra(nome)
		local S = 0.95
		local model = Instance.new("Model")
		model.Name = nome
		local C = {
			pele = Color3.fromRGB(246, 216, 222), peleEsc = Color3.fromRGB(214, 178, 192),
			corset = Color3.fromRGB(50, 12, 32), vinho = Color3.fromRGB(108, 12, 38),
			vermelho = Color3.fromRGB(200, 28, 58), carmim = Color3.fromRGB(150, 16, 44),
			brilho = Color3.fromRGB(255, 72, 98), cabelo = Color3.fromRGB(78, 12, 28),
			escuro = Color3.fromRGB(28, 10, 24), boca = Color3.fromRGB(128, 22, 46),
		}
		local SP = Enum.Material.SmoothPlastic
		local NE = Enum.Material.Neon
		local function pc(n, x, y, z, cor, mat, trans)
			return novaPeca(model, n, V3(x * S, y * S, z * S), cor, mat, trans)
		end
		local lut = { model = model, tipo = "rubra", S = S }
		lut.torso = pc("Torso", 1.25, 1.75, 0.78, C.corset, SP)
		lut.peito = pc("Peito", 0.95, 0.62, 0.12, C.vermelho, SP)
		lut.emblema = pc("Emblema", 0.3, 0.3, 0.1, C.brilho, NE)
		lut.colar = pc("Colar", 0.86, 0.2, 0.84, C.escuro, SP)
		lut.cintura = pc("Cintura", 0.92, 0.32, 0.66, C.escuro, SP)
		lut.fivela = pc("Fivela", 0.28, 0.24, 0.1, C.brilho, NE)
		lut.saiaF = pc("SaiaFrente", 1.28, 1.5, 0.14, C.vinho, SP)
		lut.saiaT = pc("SaiaTras", 1.42, 1.65, 0.14, C.vinho, SP)
		lut.saiaE = pc("SaiaEsq", 0.14, 1.55, 0.98, C.carmim, SP)
		lut.saiaD = pc("SaiaDir", 0.14, 1.55, 0.98, C.carmim, SP)
		lut.capaA = pc("CapaAlta", 1.75, 2.3, 0.13, C.carmim, SP)
		lut.capaB = pc("CapaBaixa", 2.1, 1.35, 0.12, C.vinho, SP)
		lut.ombroCapeE = pc("OmbroCapaEsq", 0.55, 0.36, 0.72, C.carmim, SP)
		lut.ombroCapeD = pc("OmbroCapaDir", 0.55, 0.36, 0.72, C.carmim, SP)
		lut.cabeca = pc("Cabeca", 0.9, 1.0, 0.88, C.pele, SP)
		lut.queixo = pc("Queixo", 0.58, 0.22, 0.56, C.pele, SP)
		lut.olhoD = pc("OlhoDir", 0.25, 0.13, 0.08, C.brilho, NE)
		lut.olhoE = pc("OlhoEsq", 0.25, 0.13, 0.08, C.brilho, NE)
		lut.sobrancelhaD = pc("SobrancelhaDir", 0.3, 0.065, 0.08, C.cabelo, SP)
		lut.sobrancelhaE = pc("SobrancelhaEsq", 0.3, 0.065, 0.08, C.cabelo, SP)
		lut.boca = pc("Boca", 0.28, 0.075, 0.07, C.boca, SP)
		lut.cabeloTopo = pc("CabeloTopo", 1.02, 0.46, 0.98, C.cabelo, SP)
		lut.cabeloFranja = pc("CabeloFranja", 0.86, 0.3, 0.2, C.cabelo, SP)
		lut.cabeloTras = pc("CabeloTras", 0.96, 1.55, 0.28, C.cabelo, SP)
		lut.cabeloLadoE = pc("CabeloLadoEsq", 0.22, 1.25, 0.46, C.cabelo, SP)
		lut.cabeloLadoD = pc("CabeloLadoDir", 0.22, 1.25, 0.46, C.cabelo, SP)
		lut.mecaE = pc("MecaEsq", 0.1, 1.05, 0.15, C.brilho, NE, 0.1)
		lut.mecaD = pc("MecaDir", 0.1, 1.05, 0.15, C.brilho, NE, 0.1)
		lut.tiara = pc("Tiara", 1.02, 0.13, 1.02, C.brilho, NE)
		lut.chifreE = pc("ChifreEsq", 0.15, 0.5, 0.13, C.brilho, NE)
		lut.chifreD = pc("ChifreDir", 0.15, 0.5, 0.13, C.brilho, NE)
		lut.ombroD = pc("OmbroDir", 0.54, 0.5, 0.54, C.corset, SP)
		lut.ombroE = pc("OmbroEsq", 0.54, 0.5, 0.54, C.corset, SP)
		lut.bracoD = pc("BracoDir", 0.4, 0.82, 0.4, C.vermelho, SP)
		lut.bracoE = pc("BracoEsq", 0.4, 0.82, 0.4, C.vermelho, SP)
		lut.luvaD = pc("LuvaDir", 0.44, 0.58, 0.44, C.vinho, SP)
		lut.luvaE = pc("LuvaEsq", 0.44, 0.58, 0.44, C.vinho, SP)
		lut.punhoD = pc("PunhoDir", 0.5, 0.15, 0.5, C.brilho, NE)
		lut.punhoE = pc("PunhoEsq", 0.5, 0.15, 0.5, C.brilho, NE)
		lut.maoD = pc("MaoDir", 0.44, 0.4, 0.44, C.brilho, NE)
		lut.maoE = pc("MaoEsq", 0.44, 0.4, 0.44, C.brilho, NE)
		lut.coxaD = pc("CoxaDir", 0.48, 0.85, 0.52, C.escuro, SP)
		lut.coxaE = pc("CoxaEsq", 0.48, 0.85, 0.52, C.escuro, SP)
		lut.canelaD = pc("CanelaDir", 0.4, 0.85, 0.4, C.escuro, SP)
		lut.canelaE = pc("CanelaEsq", 0.4, 0.85, 0.4, C.escuro, SP)
		lut.botaD = pc("BotaDir", 0.48, 0.4, 0.9, C.escuro, SP)
		lut.botaE = pc("BotaEsq", 0.48, 0.4, 0.9, C.escuro, SP)
		model.PrimaryPart = lut.torso

		local luz = Instance.new("PointLight")
		luz.Color = C.brilho; luz.Brightness = 0.9; luz.Range = 13; luz.Parent = lut.torso
		lut.luz = luz
		for _, p in ipairs({ lut.maoD, lut.maoE }) do
			local l = Instance.new("PointLight")
			l.Color = C.brilho; l.Brightness = 1.5; l.Range = 9; l.Parent = p
			if p == lut.maoD then lut.luzMaoD = l else lut.luzMaoE = l end
		end
		local aura = Instance.new("ParticleEmitter")
		aura.Color = ColorSequence.new(C.brilho, Color3.fromRGB(255, 190, 210))
		aura.LightEmission = 1
		aura.LightInfluence = 0
		aura.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0) })
		aura.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
		aura.Speed = NumberRange.new(2, 4.5)
		aura.Lifetime = NumberRange.new(0.6, 1.2)
		aura.Rate = 6
		aura.SpreadAngle = Vector2.new(180, 180)
		aura.Acceleration = Vector3.new(0, 5, 0)
		aura.Rotation = NumberRange.new(0, 360)
		aura.RotSpeed = NumberRange.new(-90, 90)
		aura.Parent = lut.torso
		lut.aura = aura
		pcall(function()
			local h = Instance.new("Highlight")
			h.Adornee = model; h.FillTransparency = 1; h.OutlineTransparency = 0.4
			h.OutlineColor = C.brilho; h.DepthMode = Enum.HighlightDepthMode.Occluded
			h.Parent = model; lut.highlight = h
		end)
		return lut
	end

	local function aplicarRubra(lut, tab, t, basePos, respiro, mistura)
		local E = esqueleto(tab, t, basePos, 0, respiro, lut.S, mistura)
		local S, torso, cab = lut.S, E.torso, E.cab
		local C = CFrame.new
		lut.torso.CFrame = torso
		lut.peito.CFrame = torso * C(0, 0.32 * S, -0.40 * S)
		lut.emblema.CFrame = torso * C(0, 0.36 * S, -0.47 * S) * orientar(0, 0, 45)
		lut.colar.CFrame = torso * C(0, 0.96 * S, 0.02 * S)
		lut.cintura.CFrame = torso * C(0, -0.64 * S, 0)
		lut.fivela.CFrame = torso * C(0, -0.6 * S, -0.34 * S)
		local vento = math.sin((respiro or 0) * 2.1) * 0.06 + math.sin((respiro or 0) * 3.3 + 1) * 0.025
		lut.saiaF.CFrame = torso * C(0, -1.42 * S, -0.24 * S) * orientar(-12 + vento * 160, 0, 0)
		lut.saiaT.CFrame = torso * C(0, -1.48 * S, 0.32 * S) * orientar(16 + vento * 220, 0, 0)
		lut.saiaE.CFrame = torso * C(-0.68 * S, -1.42 * S, 0) * orientar(0, 0, 14 + vento * 160)
		lut.saiaD.CFrame = torso * C(0.68 * S, -1.42 * S, 0) * orientar(0, 0, -14 - vento * 160)
		lut.capaA.CFrame = torso * C(0, -0.35 * S, 0.58 * S) * orientar(9 - vento * 320, 0, vento * 200)
		lut.capaB.CFrame = torso * C(0, -1.72 * S, 0.9 * S) * orientar(20 - vento * 420, 0, vento * 280)
		lut.ombroCapeE.CFrame = torso * C(-0.9 * S, 0.92 * S, 0.08 * S) * orientar(0, 0, 12)
		lut.ombroCapeD.CFrame = torso * C(0.9 * S, 0.92 * S, 0.08 * S) * orientar(0, 0, -12)
		lut.cabeca.CFrame = cab
		lut.queixo.CFrame = cab * C(0, -0.46 * S, -0.1 * S)
		lut.olhoD.CFrame = cab * C(0.21 * S, 0.08 * S, -0.44 * S)
		lut.olhoE.CFrame = cab * C(-0.21 * S, 0.08 * S, -0.44 * S)
		lut.sobrancelhaD.CFrame = cab * C(0.23 * S, 0.25 * S, -0.43 * S) * orientar(0, 0, -14)
		lut.sobrancelhaE.CFrame = cab * C(-0.23 * S, 0.25 * S, -0.43 * S) * orientar(0, 0, 14)
		lut.boca.CFrame = cab * C(0, -0.28 * S, -0.45 * S)
		local hf = math.sin((respiro or 0) * 1.7) * 0.05 + vento
		lut.cabeloTopo.CFrame = cab * C(0, 0.58 * S, 0.03 * S)
		lut.cabeloFranja.CFrame = cab * C(0, 0.45 * S, -0.4 * S) * orientar(-16, 0, 0)
		lut.cabeloTras.CFrame = cab * C(0, 0.02 * S, 0.5 * S) * orientar(8 + hf * 120, 0, hf * 80)
		lut.cabeloLadoE.CFrame = cab * C(-0.5 * S, -0.05 * S, 0.1 * S) * orientar(hf * 80, 0, 4 + hf * 100)
		lut.cabeloLadoD.CFrame = cab * C(0.5 * S, -0.05 * S, 0.1 * S) * orientar(hf * 80, 0, -4 - hf * 100)
		lut.mecaE.CFrame = cab * C(-0.575 * S, -0.12 * S, 0.05 * S) * orientar(hf * 80, 0, 4 + hf * 100)
		lut.mecaD.CFrame = cab * C(0.575 * S, -0.12 * S, 0.05 * S) * orientar(hf * 80, 0, -4 - hf * 100)
		lut.tiara.CFrame = cab * C(0, 0.36 * S, 0)
		lut.chifreE.CFrame = cab * C(-0.5 * S, 0.62 * S, -0.06 * S) * orientar(-10, 0, 30)
		lut.chifreD.CFrame = cab * C(0.5 * S, 0.62 * S, -0.06 * S) * orientar(-10, 0, -30)
		lut.ombroD.CFrame = E.ombroD
		lut.bracoD.CFrame = E.ombroD * C(0, -0.42 * S, 0)
		lut.luvaD.CFrame = E.cotD * C(0, -0.34 * S, 0)
		lut.punhoD.CFrame = E.cotD * C(0, -0.66 * S, 0)
		lut.maoD.CFrame = E.cotD * C(0, -0.95 * S, 0)
		lut.ombroE.CFrame = E.ombroE
		lut.bracoE.CFrame = E.ombroE * C(0, -0.42 * S, 0)
		lut.luvaE.CFrame = E.cotE * C(0, -0.34 * S, 0)
		lut.punhoE.CFrame = E.cotE * C(0, -0.66 * S, 0)
		lut.maoE.CFrame = E.cotE * C(0, -0.95 * S, 0)
		lut.coxaD.CFrame = E.quadrilD * C(0, -0.42 * S, 0)
		lut.canelaD.CFrame = E.joelhoD * C(0, -0.42 * S, 0)
		lut.botaD.CFrame = E.joelhoD * C(0, -1.0 * S, -0.16 * S)
		lut.coxaE.CFrame = E.quadrilE * C(0, -0.42 * S, 0)
		lut.canelaE.CFrame = E.joelhoE * C(0, -0.42 * S, 0)
		lut.botaE.CFrame = E.joelhoE * C(0, -1.0 * S, -0.16 * S)
		local mg = E.magia
		lut.luz.Brightness = 0.5 + mg * 2.6
		lut.luzMaoD.Brightness = mg * 3.4
		lut.luzMaoE.Brightness = mg * 3.4
		lut.aura.Rate = mg * 24
		lut.aura.Speed = NumberRange.new(2 + mg * 3, 4.5 + mg * 6)
		if lut.highlight then lut.highlight.OutlineTransparency = 0.6 - mg * 0.5 end
		lut.maoDir = (E.cotD * C(0, -0.95 * S, 0)).Position
		lut.maoEsq = (E.cotE * C(0, -0.95 * S, 0)).Position
		lut.peitoPos = (torso * C(0, 0.4 * S, 0)).Position
		return E
	end
	-- ========================================================================
	--  COLOSSO — bruto colossal (pedra viva, ossos, olhos verdes)
	-- ========================================================================
	local function criarColosso(nome)
		local S = 1.8
		local model = Instance.new("Model")
		model.Name = nome
		local C = {
			pele = Color3.fromRGB(126, 124, 138), peleEsc = Color3.fromRGB(84, 82, 98),
			osso = Color3.fromRGB(236, 228, 204), calca = Color3.fromRGB(92, 48, 128),
			couro = Color3.fromRGB(46, 32, 62), armadura = Color3.fromRGB(58, 46, 86),
			olhos = Color3.fromRGB(150, 255, 96), brilho = Color3.fromRGB(150, 255, 96),
		}
		local SP, NE = Enum.Material.SmoothPlastic, Enum.Material.Neon
		local ME, FA = Enum.Material.Metal, Enum.Material.Fabric
		local function pc(n, x, y, z, cor, mat, trans)
			return novaPeca(model, n, V3(x * S, y * S, z * S), cor, mat, trans)
		end
		local lut = { model = model, tipo = "colosso", S = S }
		lut.torso = pc("Torso", 2.2, 2.1, 1.35, C.pele, SP)
		lut.peitoral = pc("Peitoral", 2.05, 0.95, 0.16, C.armadura, ME)
		lut.runa = pc("RunaPeito", 0.5, 0.5, 0.1, C.olhos, NE)
		lut.abd1 = pc("AbdomenAlto", 1.45, 0.3, 0.12, C.peleEsc, SP)
		lut.abd2 = pc("AbdomenBaixo", 1.3, 0.3, 0.12, C.peleEsc, SP)
		lut.quadril = pc("Quadril", 2.15, 0.7, 1.42, C.calca, FA)
		lut.fivela = pc("Fivela", 0.55, 0.42, 0.14, C.osso, SP)
		lut.espinha1 = pc("Espinha1", 0.34, 0.85, 0.34, C.osso, SP)
		lut.espinha2 = pc("Espinha2", 0.3, 0.75, 0.3, C.osso, SP)
		lut.pescoco = pc("Pescoco", 0.7, 0.35, 0.7, C.peleEsc, SP)
		lut.cabeca = pc("Cabeca", 0.95, 0.88, 0.98, C.pele, SP)
		lut.queixo = pc("Queixo", 1.0, 0.42, 0.92, C.pele, SP)
		lut.sobrancelha = pc("Sobrancelha", 1.02, 0.22, 0.26, C.peleEsc, SP)
		lut.olhoD = pc("OlhoDir", 0.24, 0.12, 0.08, C.olhos, NE)
		lut.olhoE = pc("OlhoEsq", 0.24, 0.12, 0.08, C.olhos, NE)
		lut.dentes = {}
		for i = 1, 4 do
			lut.dentes[i] = pc("Dente" .. i, 0.13, 0.22, 0.13, C.osso, SP)
		end
		lut.nariz = pc("Nariz", 0.3, 0.15, 0.16, C.peleEsc, SP)
		lut.crista = pc("Crista", 0.3, 0.78, 1.15, C.osso, SP)
		lut.chifreD = pc("ChifreDir", 0.26, 0.78, 0.26, C.osso, SP)
		lut.chifreE = pc("ChifreEsq", 0.26, 0.78, 0.26, C.osso, SP)
		-- braços (peças presas aos quadros de ombro/cotovelo)
		for _, lado in ipairs({ { "D", 1 }, { "E", -1 } }) do
			local s, n = lado[2], lado[1]
			lut["ombro" .. n] = pc("Ombro" .. n, 1.22, 0.95, 1.28, C.peleEsc, SP)
			lut["espOmbro" .. n .. "1"] = pc("EspOmbro" .. n .. "1", 0.34, 0.85, 0.34, C.osso, SP)
			lut["espOmbro" .. n .. "2"] = pc("EspOmbro" .. n .. "2", 0.28, 0.7, 0.28, C.osso, SP)
			lut["braco" .. n] = pc("Braco" .. n, 0.86, 0.95, 0.86, C.pele, SP)
			lut["cotovelo" .. n] = pc("Cotovelo" .. n, 0.92, 0.92, 0.92, C.peleEsc, SP)
			lut["espCotovelo" .. n] = pc("EspCotovelo" .. n, 0.28, 0.72, 0.28, C.osso, SP)
			lut["antebraco" .. n] = pc("Antebraco" .. n, 0.96, 0.95, 0.96, C.pele, SP)
			lut["bracelete" .. n] = pc("Bracelete" .. n, 1.1, 0.3, 1.1, C.armadura, ME)
			lut["mao" .. n] = pc("Mao" .. n, 1.32, 1.18, 1.4, C.peleEsc, SP)
			lut["placa" .. n] = pc("PlacaMao" .. n, 1.3, 0.5, 0.46, C.osso, SP)
			lut["coxa" .. n] = pc("Coxa" .. n, 0.92, 0.95, 0.98, C.calca, FA)
			lut["joelho" .. n] = pc("Joelho" .. n, 0.86, 0.86, 0.86, C.peleEsc, SP)
			lut["canela" .. n] = pc("Canela" .. n, 0.84, 0.9, 0.84, C.pele, SP)
			lut["caneleira" .. n] = pc("Caneleira" .. n, 0.94, 0.3, 0.94, C.armadura, ME)
			lut["pe" .. n] = pc("Pe" .. n, 1.0, 0.42, 1.55, C.peleEsc, SP)
			lut["_lado" .. n] = s
		end
		model.PrimaryPart = lut.torso

		local luz = Instance.new("PointLight")
		luz.Color = C.olhos; luz.Brightness = 1.0; luz.Range = 13; luz.Parent = lut.torso
		lut.luz = luz
		local aura = Instance.new("ParticleEmitter")
		aura.Color = ColorSequence.new(C.brilho, Color3.fromRGB(70, 220, 120))
		aura.LightEmission = 1
		aura.LightInfluence = 0
		aura.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.1), NumberSequenceKeypoint.new(1, 0) })
		aura.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) })
		aura.Speed = NumberRange.new(3, 7)
		aura.Lifetime = NumberRange.new(0.5, 1.0)
		aura.Rate = 0
		aura.SpreadAngle = Vector2.new(180, 180)
		aura.Acceleration = Vector3.new(0, 6, 0)
		aura.Rotation = NumberRange.new(0, 360)
		aura.RotSpeed = NumberRange.new(-120, 120)
		aura.Parent = lut.torso
		lut.aura = aura
		pcall(function()
			local h = Instance.new("Highlight")
			h.Adornee = model; h.FillTransparency = 1; h.OutlineTransparency = 0.55
			h.OutlineColor = C.brilho; h.DepthMode = Enum.HighlightDepthMode.Occluded
			h.Parent = model; lut.highlight = h
		end)
		pcall(function()
			local t = Instance.new("Trail")
			local a0 = Instance.new("Attachment"); a0.Position = V3(0, 1.6 * S, 0); a0.Parent = lut.torso
			local a1 = Instance.new("Attachment"); a1.Position = V3(0, -1.6 * S, 0); a1.Parent = lut.torso
			t.Attachment0 = a0; t.Attachment1 = a1
			t.Color = ColorSequence.new(C.brilho)
			t.Lifetime = 0.32; t.MinLength = 0
			t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
			t.Enabled = false
			t.Parent = lut.torso
			lut.trail = t
		end)
		return lut
	end
	local function aplicarColosso(lut, tab, t, basePos, respiro, mistura)
		local E = esqueleto(tab, t, basePos, 180, respiro, lut.S, mistura)
		local S, torso, cab = lut.S, E.torso, E.cab
		local C = CFrame.new
		lut.torso.CFrame = torso
		lut.peitoral.CFrame = torso * C(0, 0.42 * S, -0.72 * S)
		lut.runa.CFrame = torso * C(0, 0.45 * S, -0.82 * S) * orientar(0, 0, 45)
		lut.abd1.CFrame = torso * C(0, -0.22 * S, -0.70 * S)
		lut.abd2.CFrame = torso * C(0, -0.56 * S, -0.70 * S)
		lut.quadril.CFrame = torso * C(0, -0.98 * S, 0)
		lut.fivela.CFrame = torso * C(0, -0.96 * S, -0.74 * S)
		lut.espinha1.CFrame = torso * C(0, 0.55 * S, 0.78 * S) * orientar(35, 0, 0)
		lut.espinha2.CFrame = torso * C(0, 0.0 * S, 0.82 * S) * orientar(40, 0, 0)
		lut.pescoco.CFrame = torso * C(0, 1.12 * S, 0.02 * S)
		lut.cabeca.CFrame = cab
		lut.queixo.CFrame = cab * C(0, -0.42 * S, -0.14 * S)
		lut.sobrancelha.CFrame = cab * C(0, 0.2 * S, -0.42 * S) * orientar(-10, 0, 0)
		lut.olhoD.CFrame = cab * C(0.24 * S, 0.06 * S, -0.52 * S)
		lut.olhoE.CFrame = cab * C(-0.24 * S, 0.06 * S, -0.52 * S)
		local dxs = { -0.3, -0.1, 0.1, 0.3 }
		for i = 1, 4 do
			lut.dentes[i].CFrame = cab * C(dxs[i] * S, -0.27 * S, -0.58 * S) * orientar(0, 0, (i % 2 == 0) and 9 or -9)
		end
		lut.nariz.CFrame = cab * C(0, -0.12 * S, -0.52 * S)
		lut.crista.CFrame = cab * C(0, 0.66 * S, 0.06 * S) * orientar(-12, 0, 0)
		lut.chifreD.CFrame = cab * C(0.52 * S, 0.5 * S, -0.08 * S) * orientar(-8, 0, -40)
		lut.chifreE.CFrame = cab * C(-0.52 * S, 0.5 * S, -0.08 * S) * orientar(-8, 0, 40)
		for _, n in ipairs({ "D", "E" }) do
			local s = lut["_lado" .. n]
			local om, ct = E["ombro" .. n], E["cot" .. n]
			local qd, jl = E["quadril" .. n], E["joelho" .. n]
			lut["ombro" .. n].CFrame = om * C(0.05 * s * S, -0.02 * S, 0)
			lut["espOmbro" .. n .. "1"].CFrame = om * C(0.34 * s * S, 0.5 * S, 0.08 * S) * orientar(0, 0, -30 * s)
			lut["espOmbro" .. n .. "2"].CFrame = om * C(-0.08 * s * S, 0.42 * S, 0.42 * S) * orientar(-32, 0, 0)
			lut["braco" .. n].CFrame = om * C(0, -0.48 * S, 0)
			lut["cotovelo" .. n].CFrame = ct
			lut["espCotovelo" .. n].CFrame = ct * C(0, 0.16 * S, 0.4 * S) * orientar(42, 0, 0)
			lut["antebraco" .. n].CFrame = ct * C(0, -0.4 * S, 0)
			lut["bracelete" .. n].CFrame = ct * C(0, -0.66 * S, 0)
			lut["mao" .. n].CFrame = ct * C(0, -1.0 * S, -0.05 * S)
			lut["placa" .. n].CFrame = ct * C(0, -0.88 * S, -0.62 * S)
			lut["coxa" .. n].CFrame = qd * C(0, -0.45 * S, 0)
			lut["joelho" .. n].CFrame = jl
			lut["canela" .. n].CFrame = jl * C(0, -0.42 * S, 0)
			lut["caneleira" .. n].CFrame = jl * C(0, -0.7 * S, 0)
			lut["pe" .. n].CFrame = jl * C(0, -1.04 * S, -0.24 * S)
		end
		local mg = E.magia
		lut.luz.Brightness = 0.8 + mg * 2.6
		lut.aura.Rate = mg * 18
		if lut.highlight then lut.highlight.OutlineTransparency = 0.6 - mg * 0.4 end
		lut.maoDir = (E.cotD * C(0, -1.0 * S, 0)).Position
		lut.maoEsq = (E.cotE * C(0, -1.0 * S, 0)).Position
		lut.peitoPos = (torso * C(0, 0.4 * S, 0)).Position
		return E
	end
	return { criarRubra = criarRubra, aplicarRubra = aplicarRubra, criarColosso = criarColosso, aplicarColosso = aplicarColosso, preparar = preparar, amostrar = amostrar }
end)()
return Rig
