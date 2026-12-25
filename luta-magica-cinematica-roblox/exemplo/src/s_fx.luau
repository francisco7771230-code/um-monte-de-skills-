-- ============================================================================
--  FX (Magia): sons validados, explosões, feixes, orbes, escudo, raios,
--  destroços com física simples (atualizados em FX.tick) e destruição do cenário.
-- ============================================================================
local FX = (function()
	local TweenService = game:GetService("TweenService")
	local SoundService = game:GetService("SoundService")
	local Workspace = game:GetService("Workspace")
	local V3 = Vector3.new
	local RND = math.random
	local SP = Enum.Material.SmoothPlastic
	local NE = Enum.Material.Neon

	local pasta = Instance.new("Folder")
	pasta.Name = "MagiaVFX"
	pasta.Parent = Workspace

	-- IDs públicos da Creator Store validados no playtest (IsLoaded=true)
	local SFX = {
		conjurar = 93989620006639, -- conjuração curta (1,46 s)
		conjurarLongo = 74295042381271, -- conjuração longa / carga (5,02 s)
		magiaImpacto = 118074575456339, -- impacto mágico (3,19 s)
		impacto = 107001835875685, -- impacto seco (1,44 s)
		explosao = 138533090376585, -- explosão (3,06 s)
		explosaoGrande = 122258480286280, -- explosão mágica grande (2,14 s)
		explosaoEnorme = 139810215781954, -- explosão enorme (2,78 s)
		feixe = 92324035688974, -- raio de energia (5,09 s)
		feixeCurto = 113363294416214, -- disparo de energia (3,02 s)
		rugido = 133651202885353, -- rugido de monstro (4,27 s)
		rugidoLonge = 110716346002611, -- rugido distante (3,32 s)
		tremor = 9112775181, -- tremor longo (48,9 s)
		desabamento = 102757491685632, -- desabamento / entulho (2,82 s)
		creak = 9120823488, -- rangido de estrutura (25,98 s)
		pedra = 8275560362, -- pedra quebrando (1,03 s)
		pedras = 9125869797, -- pedras (1,08 s)
		whooshMagia = 126941244422484, -- varredura mágica (4,54 s)
		trovao = 108914009221156, -- trovão (5,57 s)
		estilhacar = 80067573243829, -- estilhaçar (2,31 s)
		sinoMagia = 9116395089, -- sino cintilante (2,46 s)
		clique = 6042053626,
		hover = 6895079853,
	}

	local COR = {
		car = Color3.fromRGB(255, 70, 96),
		rosa = Color3.fromRGB(255, 176, 196),
		branco = Color3.fromRGB(255, 246, 240),
		carEsc = Color3.fromRGB(170, 20, 56),
		roxo = Color3.fromRGB(160, 90, 255),
		roxoEsc = Color3.fromRGB(92, 52, 190),
		verde = Color3.fromRGB(160, 255, 100),
		verdeEsc = Color3.fromRGB(70, 200, 110),
		fogo = Color3.fromRGB(255, 150, 70),
		pedra = Color3.fromRGB(62, 54, 90),
		pedraClara = Color3.fromRGB(86, 76, 116),
		escuro = Color3.fromRGB(22, 15, 36),
		fumaca = Color3.fromRGB(48, 42, 66),
	}

	local function som(id, volume, vel, atraso)
		local function toca()
			local s = Instance.new("Sound")
			s.SoundId = "rbxassetid://" .. tostring(id)
			s.Volume = volume or 0.6
			s.PlaybackSpeed = vel or 1
			s.Parent = SoundService
			s:Play()
			task.delay(7, function()
				if s then s:Destroy() end
			end)
		end
		if atraso and atraso > 0 then
			task.delay(atraso, toca)
		else
			toca()
		end
	end

	local function tw(obj, dur, props, estilo, dir)
		local t = TweenService:Create(obj, TweenInfo.new(dur, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
		t:Play()
		return t
	end

	local function peca(size, cor, cf, mat, trans, pai)
		local p = Instance.new("Part")
		p.Size = size
		p.Color = cor
		p.Material = mat or NE
		p.CFrame = cf or CFrame.new()
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if trans then p.Transparency = trans end
		p.Parent = pai or pasta
		return p
	end

	local function emissor(corA, corB, speed, lifetime, size, accel, spread, pai)
		local e = Instance.new("ParticleEmitter")
		e.Color = ColorSequence.new(corA, corB or corA)
		e.LightEmission = 1
		e.LightInfluence = 0
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		e.Speed = NumberRange.new(speed * 0.4, speed)
		e.Lifetime = NumberRange.new(lifetime * 0.5, lifetime)
		e.SpreadAngle = Vector2.new(spread or 180, spread or 180)
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-220, 220)
		e.Rate = 0
		e.Drag = 2
		if accel then e.Acceleration = accel end
		e.Parent = pai
		return e
	end

	local FX = { SFX = SFX, pasta = pasta, som = som, tw = tw, COR = COR, peca = peca }

	-- ===================== corpos com física simples =====================
	local corpos = {}
	local emCorpo = {}
	local originais = {}
	local function adicionarCorpo(part, vel, spin, vida, grav, quica, fixo)
		corpos[#corpos + 1] = { p = part, vel = vel, spin = spin or V3(0, 0, 0), vida = vida or 2, max = vida or 2, grav = grav or 46, quica = quica or 0, fixo = fixo, parado = false }
	end
	FX.adicionarCorpo = adicionarCorpo

	function FX.prepararCenario(arena)
		originais = {}
		for _, nome in ipairs({ "Pilares", "Lajotas", "Torre" }) do
			local g = arena:FindFirstChild(nome, true)
			if g then
				for _, c in ipairs(g:GetDescendants()) do
					if c:IsA("BasePart") then
						originais[c] = { cf = c.CFrame, trans = c.Transparency }
					end
				end
			end
		end
		local n = 0
		for _ in pairs(originais) do n += 1 end
		return n
	end

	function FX.restaurarCenario()
		for c, o in pairs(originais) do
			c.CFrame = o.cf
			c.Transparency = o.trans
		end
		emCorpo = {}
		corpos = {}
	end

	function FX.tick(dt)
		local i = 1
		while i <= #corpos do
			local b = corpos[i]
			local p = b.p
			if not p or not p.Parent then
				emCorpo[p] = nil
				table.remove(corpos, i)
			elseif b.parado then
				local tr = p.Transparency
				if not b.fixo then
					tr += dt * 0.5
					p.Transparency = math.min(1, tr)
					if tr >= 1 then emCorpo[p] = nil; p:Destroy() table.remove(corpos, i) else i += 1 end
				else
					i += 1
				end
			else
				local pos = p.Position
				local vel = b.vel
				vel = V3(vel.X, vel.Y - b.grav * dt, vel.Z)
				pos = pos + vel * dt
				local meia = math.min(p.Size.X, p.Size.Y, p.Size.Z) * 0.45
				if pos.Y - math.max(0.35, meia) < 0 then
					pos = V3(pos.X, math.max(0.35, meia), pos.Z)
					if b.quica > 0 and math.abs(vel.Y) > 7 then
						vel = V3(vel.X * 0.62, -vel.Y * b.quica, vel.Z * 0.62)
						b.spin = b.spin * 0.6
					else
						vel = V3(0, 0, 0)
						b.spin = V3(0, 0, 0)
						b.parado = true
						if b.vida > 0.9 then b.vida = 0.9 end
					end
				end
				b.vel = vel
				b.vida -= dt
				if b.vida <= 0 and not b.parado then
					b.parado = true
				end
				local rot = p.CFrame - p.CFrame.Position
				if b.spin.X ~= 0 or b.spin.Y ~= 0 or b.spin.Z ~= 0 then
					rot = rot * CFrame.Angles(b.spin.X * dt, b.spin.Y * dt, b.spin.Z * dt)
				end
				p.CFrame = CFrame.new(pos) * rot
				i += 1
			end
		end
	end

	function FX.limpar()
		for _, c in ipairs(pasta:GetChildren()) do c:Destroy() end
		for p, o in pairs(originais) do
			p.CFrame = o.cf
			p.Transparency = o.trans
		end
		corpos = {}
		emCorpo = {}
	end

	-- ===================== primitivas visuais =====================
	function FX.som(id, volume, vel, atraso)
		som(id, volume, vel, atraso)
	end

	-- estalo de impacto (esfera + anel + faíscas + luz)
	function FX.estalo(pos, cor, forca, corTracos)
		forca = forca or 1
		local branco = corTracos or COR.branco
		local luzHost = peca(V3(0.2, 0.2, 0.2), cor, CFrame.new(pos), NE, 1)
		local luz = Instance.new("PointLight")
		-- luz de flash contida (pedra clara reflete muito; 7*forca estourava a arena inteira em rosa)
		luz.Color = cor; luz.Brightness = 3.2 * forca; luz.Range = 11 * forca; luz.Parent = luzHost
		tw(luz, 0.32, { Brightness = 0 })
		task.delay(0.5, function() luzHost:Destroy() end)
		local esfera = peca(V3(0.7, 0.7, 0.7) * forca, cor, CFrame.new(pos), NE, 0.05)
		esfera.Shape = Enum.PartType.Ball
		tw(esfera, 0.24, { Size = V3(3.8, 3.8, 3.8) * forca, Transparency = 1 }, Enum.EasingStyle.Quint)
		task.delay(0.3, function() esfera:Destroy() end)
		local anel = peca(V3(0.08, 1.1, 1.1) * forca, branco, CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2), NE, 0.12)
		tw(anel, 0.3, { Size = V3(0.04, 4.6, 4.6) * forca, Transparency = 1 }, Enum.EasingStyle.Quint)
		task.delay(0.36, function() anel:Destroy() end)
		local fHost = peca(V3(0.2, 0.2, 0.2), cor, CFrame.new(pos), NE, 1)
		local em = emissor(branco, cor, 24 * forca, 0.5, 0.42 * forca, V3(0, -22, 0), 180, fHost)
		em:Emit(math.floor(16 * forca + 8))
		task.delay(1.0, function() fHost:Destroy() end)
	end

	-- anel de choque no chão
	function FX.onda(pos, cor, r0, r1, dur, trans)
		dur = dur or 0.45
		local anel = peca(V3(0.1, r0 * 2, r0 * 2), cor, CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2), NE, trans or 0.05)
		anel.Shape = Enum.PartType.Cylinder
		tw(anel, dur, { Size = V3(0.04, r1 * 2, r1 * 2), Transparency = 1 }, Enum.EasingStyle.Quint)
		task.delay(dur + 0.06, function() anel:Destroy() end)
		return anel
	end

	-- pilar vertical de luz
	function FX.pilar(pos, cor, altura, raio)
		altura = altura or 26
		raio = raio or 1.2
		local p = peca(V3(raio * 2, altura, raio * 2), cor, CFrame.new(pos + V3(0, altura / 2, 0)), NE, 0.32)
		tw(p, 0.16, { Size = V3(raio * 2.6, altura, raio * 2.6), Transparency = 0.08 }, Enum.EasingStyle.Back)
		tw(p, 0.55, { Transparency = 1, Size = V3(raio * 0.4, altura, raio * 0.4) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		task.delay(0.9, function() p:Destroy() end)
	end

	-- poeira
	function FX.poeira(pos, raio, cor)
		raio = raio or 1
		cor = cor or Color3.fromRGB(120, 108, 150)
		local host = peca(V3(0.2, 0.2, 0.2), cor, CFrame.new(pos), NE, 1)
		local em = emissor(cor, Color3.fromRGB(70, 62, 96), 15 * raio, 1.0, 1.6 * raio, V3(0, -5, 0), 120, host)
		em.LightEmission = 0.15
		em.Drag = 3
		em.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.6, 0.7), NumberSequenceKeypoint.new(1, 1) })
		em:Emit(math.floor(18 * raio + 8))
		task.delay(1.6, function() host:Destroy() end)
	end

	-- nuvem de fumaça escura subindo
	function FX.fumaca(pos, raio, qtd)
		raio = raio or 1
		local host = peca(V3(0.2, 0.2, 0.2), COR.fumaca, CFrame.new(pos), NE, 1)
		local em = Instance.new("ParticleEmitter")
		em.Color = ColorSequence.new(Color3.fromRGB(58, 50, 80), Color3.fromRGB(24, 18, 40))
		em.LightEmission = 0.05
		em.LightInfluence = 0.2
		em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2 * raio), NumberSequenceKeypoint.new(0.5, 2.6 * raio), NumberSequenceKeypoint.new(1, 3.8 * raio) })
		em.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.65, 0.6), NumberSequenceKeypoint.new(1, 1) })
		em.Speed = NumberRange.new(2.5, 6)
		em.Lifetime = NumberRange.new(1.4, 2.6)
		em.SpreadAngle = Vector2.new(70, 70)
		em.Acceleration = V3(0, 2.5, 0)
		em.Drag = 1.5
		em.Rotation = NumberRange.new(0, 360)
		em.RotSpeed = NumberRange.new(-40, 40)
		em.Rate = 0
		em.EmissionDirection = Enum.NormalId.Top
		em.Parent = host
		em:Emit(qtd or math.floor(14 * raio + 6))
		task.delay(3.2, function() host:Destroy() end)
	end

	-- brilhos/brasas cintilando (vitória / aura)
	function FX.brilhos(pos, cor, qtd, raio)
		local host = peca(V3(0.2, 0.2, 0.2), cor or COR.car, CFrame.new(pos), NE, 1)
		local em = Instance.new("ParticleEmitter")
		em.Color = ColorSequence.new(cor or COR.car, COR.rosa)
		em.LightEmission = 1
		em.LightInfluence = 0
		em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.42), NumberSequenceKeypoint.new(0.3, 0.55), NumberSequenceKeypoint.new(1, 0) })
		em.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.3), NumberSequenceKeypoint.new(1, 1) })
		em.Speed = NumberRange.new(2, 7)
		em.Lifetime = NumberRange.new(1.4, 3.0)
		em.SpreadAngle = Vector2.new(180, 180)
		em.Acceleration = V3(0, 3, 0)
		em.Drag = 1.2
		em.Rotation = NumberRange.new(0, 360)
		em.RotSpeed = NumberRange.new(-160, 160)
		em.Shape = Enum.ParticleEmitterShape.Sphere
		em.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		em.Rate = 0
		em.Parent = host
		em:Emit(qtd or 60)
		task.delay(4.0, function() host:Destroy() end)
	end

	-- rachaduras no chão (persistem até limpar)
	function FX.rachaduras(pos, cor, n, comp)
		n = n or 7
		for i = 1, n do
			local ang = (i / n) * math.pi * 2 + RND() * 0.5
			local c = (comp or 7) * (0.6 + RND() * 0.7)
			local host = peca(V3(0.42, 0.08, c), cor or COR.escuro, CFrame.new(pos.X + math.cos(ang) * c * 0.42, 0.085, pos.Z + math.sin(ang) * c * 0.42) * CFrame.Angles(0, -ang + math.pi / 2, 0), SP, 0)
			host.CastShadow = false
			-- brilho interno
			local brilho = peca(V3(0.14, 0.09, c * 0.8), COR.car, host.CFrame, NE, 0.25)
			task.delay(1.2, function()
				if brilho then tw(brilho, 2.2, { Transparency = 0.85 }) end
			end)
		end
	end

	-- texto flutuante
	function FX.popup(pos, texto, cor, tamanho)
		local host = peca(V3(0.1, 0.1, 0.1), cor, CFrame.new(pos), NE, 1)
		local bb = Instance.new("BillboardGui")
		bb.AlwaysOnTop = true
		bb.Size = UDim2.fromOffset(tamanho or 190, 52)
		bb.Adornee = host
		bb.Parent = host
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.fromScale(1, 1)
		local okF, f = pcall(function() return Enum.Font.Bangers end)
		lbl.Font = okF and f or Enum.Font.GothamBlack
		lbl.Text = texto
		lbl.TextScaled = true
		lbl.TextColor3 = cor
		lbl.TextStrokeColor3 = Color3.fromRGB(18, 8, 24)
		lbl.TextStrokeTransparency = 0.1
		lbl.Parent = bb
		bb.StudsOffset = V3(0, -0.4, 0)
		tw(bb, 0.8, { StudsOffset = V3(0, 2.8, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		tw(lbl, 0.8, { TextTransparency = 1, TextStrokeTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.9, function() host:Destroy() end)
	end
	-- ===================== feitiços (orbe, feixe, escudo, relâmpago) =====================
	function FX.criarOrbe(pos, cor, raio)
		raio = raio or 0.8
		cor = cor or COR.car
		local host = peca(V3(raio * 2.2, raio * 2.2, raio * 2.2), cor, CFrame.new(pos), NE, 0.04)
		host.Shape = Enum.PartType.Ball
		local nucleo = peca(V3(raio * 1.15, raio * 1.15, raio * 1.15), COR.branco, CFrame.new(pos), NE, 0)
		nucleo.Shape = Enum.PartType.Ball
		local halo = Instance.new("PointLight")
		halo.Color = cor; halo.Brightness = 3.5; halo.Range = 12; halo.Parent = host
		local faisca = emissor(COR.branco, cor, 9, 0.5, raio * 0.5, V3(0, 2, 0), 180, host)
		faisca.Rate = 42
		faisca.Drag = 1
		local o = { host = host, nucleo = nucleo, luz = halo, raio = raio, cor = cor }
		FX.moverOrbe(o, pos)
		return o
	end

	function FX.moverOrbe(o, pos, giro)
		if not o.host then return end
		local cf = CFrame.new(pos)
		o.host.CFrame = cf * CFrame.Angles(0, 0, giro or os.clock() * 6)
		o.nucleo.CFrame = cf
	end

	function FX.destruirOrbe(o)
		if o.host then o.host:Destroy() o.host = nil end
	end

	-- feixe reto entre dois pontos (bloco luminoso que cresce e some)
	function FX.feixe(a, b, cor, largura, dur, corCentro)
		local d = b - a
		local len = d.Magnitude
		if len < 0.05 then return end
		local mid = a + d * 0.5
		local cf = CFrame.lookAt(mid, b)
		dur = dur or 0.3
		largura = largura or 1.2
		local p = peca(V3(largura, largura, len), cor, cf, NE, 0.08)
		local pc2 = peca(V3(largura * 0.45, largura * 0.45, len), corCentro or COR.branco, cf, NE, 0)
		local onda = peca(V3(largura * 1.8, largura * 1.8, len * 0.9), cor, cf, NE, 0.55)
		local lh = peca(V3(0.2, 0.2, 0.2), cor, CFrame.new(mid), NE, 1)
		local l = Instance.new("PointLight")
		l.Color = cor; l.Brightness = 4; l.Range = math.min(30, 10 + largura * 3.5); l.Parent = lh
		for _, obj in ipairs({ p, pc2, onda }) do
			tw(obj, dur * 0.25, { Transparency = 0 }, Enum.EasingStyle.Quad)
		end
		tw(p, dur, { Transparency = 1, Size = V3(largura * 0.2, largura * 0.2, len) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		tw(pc2, dur, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		tw(onda, dur, { Transparency = 1, Size = V3(largura * 3.4, largura * 3.4, len * 1.05) }, Enum.EasingStyle.Quad)
		tw(l, dur, { Brightness = 0 })
		task.delay(dur + 0.35, function()
			p:Destroy(); pc2:Destroy(); onda:Destroy(); lh:Destroy()
		end)
		-- faíscas ao longo do feixe
		local host = peca(V3(0.2, 0.2, 0.2), cor, cf, NE, 1)
		local em = emissor(COR.branco, cor, 6, 0.7, largura * 1.4, V3(0, 0, 0), 180, host)
		em.Shape = Enum.ParticleEmitterShape.Cylinder
		em.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		em.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
		em:Emit(math.clamp(math.floor(len * 2.2), 12, 90))
		task.delay(1.2, function() host:Destroy() end)
	end

	-- domo de energia translúcido
	function FX.escudo(pos, raio, cor, dur, anexar)
		raio = raio or 6
		cor = cor or COR.verde
		dur = dur or 0.8
		local dome = peca(V3(raio * 2, raio * 2, raio * 2), cor, CFrame.new(pos), NE, 0.55)
		dome.Shape = Enum.PartType.Ball
		local nucleo = peca(V3(raio * 1.86, raio * 1.86, raio * 1.86), COR.branco, CFrame.new(pos), Enum.Material.ForceField, 0.72)
		nucleo.Shape = Enum.PartType.Ball
		local l = Instance.new("PointLight")
		l.Color = cor; l.Brightness = 2.6; l.Range = raio * 2.4; l.Parent = dome
		local function animar(exp, fade)
			tw(dome, exp, { Size = V3(raio * 2 * fade, raio * 2 * fade, raio * 2 * fade), Transparency = 0.55 + (1 - fade) * 0.2 }, Enum.EasingStyle.Back)
			tw(nucleo, exp, { Size = V3(raio * 1.86 * fade, raio * 1.86 * fade, raio * 1.86 * fade) }, Enum.EasingStyle.Back)
		end
		animar(0.12, 0.45)
		task.delay(0.14, function()
			if not dome.Parent then return end
			tw(dome, 0.16, { Size = V3(raio * 2, raio * 2, raio * 2), Transparency = 0.5 }, Enum.EasingStyle.Quad)
			tw(nucleo, 0.16, { Size = V3(raio * 1.86, raio * 1.86, raio * 1.86) }, Enum.EasingStyle.Quad)
		end)
		task.delay(dur, function()
			tw(dome, 0.3, { Transparency = 1 }, Enum.EasingStyle.Quad)
			tw(nucleo, 0.3, { Transparency = 1 }, Enum.EasingStyle.Quad)
			tw(l, 0.3, { Brightness = 0 })
			task.delay(0.4, function() dome:Destroy() nucleo:Destroy() end)
		end)
		return dome
	end

	-- raio caindo do céu até pos (blocos em ziguezague + clarão)
	function FX.relampago(pos, cor, alt)
		cor = cor or COR.roxo
		alt = alt or 44
		local pontos = { V3(pos.X + (RND() - 0.5) * 7, alt, pos.Z + RND() * 6 - 3) }
		local n = 7
		for i = 1, n do
			local k = i / n
			local p = V3(pos.X + (RND() - 0.5) * 2.4 * (1 - k), alt * (1 - k) + 0.3, pos.Z + (RND() - 0.5) * 2.4 * (1 - k))
			pontos[#pontos + 1] = p
		end
		local hosts = {}
		for i = 1, #pontos - 1 do
			local a, b = pontos[i], pontos[i + 1]
			local len = (b - a).Magnitude
			local mid = a + (b - a) * 0.5
			local cf = CFrame.lookAt(mid, b)
			local p = peca(V3(0.34, 0.34, len), cor, cf, NE, 0.08)
			local c = peca(V3(0.12, 0.12, len), COR.branco, cf, NE, 0)
			hosts[#hosts + 1] = p
			hosts[#hosts + 1] = c
		end
		local lh = peca(V3(0.2, 0.2, 0.2), cor, CFrame.new(pos), NE, 1)
		local l = Instance.new("PointLight")
		l.Color = cor; l.Brightness = 6.5; l.Range = 28; l.Parent = lh
		tw(l, 0.42, { Brightness = 0 })
		tw(lh, 0.42, { Transparency = 1 })
		for _, h in ipairs(hosts) do
			task.delay(0.1 + RND() * 0.08, function()
				h.Transparency = 0.75
				h.Color = COR.branco
			end)
			task.delay(0.2 + RND() * 0.06, function()
				h.Transparency = 0.1
				h.Color = cor
			end)
			tw(h, 0.2, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.85, function() if h then h:Destroy() end end)
		end
		task.delay(0.5, function() if lh then lh:Destroy() end end)
		FX.estalo(pos, cor, 1.3)
		FX.onda(pos, cor, 1, 11, 0.42)
	end

	-- ===================== explosão cinematográfica =====================
	function FX.explosao(pos, raio, cor, forca, opcoes)
		raio = raio or 8
		cor = cor or COR.car
		forca = forca or 1
		opcoes = opcoes or {}
		local fundo = opcoes.fundo or COR.branco
		local semRachadura = opcoes.semRachadura
		local semFumaca = opcoes.semFumaca
		-- clarão
		local lh = peca(V3(0.2, 0.2, 0.2), cor, CFrame.new(pos), NE, 1)
		local l = Instance.new("PointLight")
		-- clarão contido: 6*forca e raio máx 46 (antes 14*forca / 70 lavava a arena inteira de rosa)
		l.Color = cor; l.Brightness = 6 * forca; l.Range = math.min(46, raio * 3.4); l.Parent = lh
		tw(l, 0.6, { Brightness = 0 }, Enum.EasingStyle.Quad)
		task.delay(0.8, function() if lh then lh:Destroy() end end)
		-- bola de fogo (núcleo branco + casca colorida)
		local e1 = peca(V3(1, 1, 1), fundo, CFrame.new(pos), NE, 0.02)
		e1.Shape = Enum.PartType.Ball
		tw(e1, 0.2, { Size = V3(1, 1, 1) * raio * 0.82, Transparency = 0.15 }, Enum.EasingStyle.Quint)
		tw(e1, 0.42, { Size = V3(1, 1, 1) * raio * 1.25, Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		task.delay(0.5, function() if e1 then e1:Destroy() end end)
		local e2 = peca(V3(1, 1, 1), cor, CFrame.new(pos), NE, 0.12)
		e2.Shape = Enum.PartType.Ball
		tw(e2, 0.24, { Size = V3(1, 1, 1) * raio * 1.05, Transparency = 0.3 }, Enum.EasingStyle.Quint)
		tw(e2, 0.62, { Size = V3(1, 1, 1) * raio * 1.7, Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		task.delay(0.75, function() if e2 then e2:Destroy() end end)
		-- ondas de choque no chão e anel vertical
		FX.onda(pos, cor, 0.6, raio * 2.6, 0.5)
		FX.onda(pos, fundo, 0.4, raio * 1.5, 0.36)
		local anelV = peca(V3(raio * 0.25, raio * 0.25, 0.42), fundo, CFrame.new(pos) * CFrame.Angles(0, opcoes.yaw or 0, 0), NE, 0.06)
		anelV.Shape = Enum.PartType.Cylinder
		tw(anelV, 0.34, { Size = V3(raio * 2.9, raio * 2.9, 0.12), Transparency = 1 }, Enum.EasingStyle.Quint)
		task.delay(0.42, function() if anelV then anelV:Destroy() end end)
		-- coluna de luz
		FX.pilar(pos, cor, raio * 2.6 * forca, raio * 0.2)
		-- faíscas
		local host = peca(V3(0.2, 0.2, 0.2), cor, CFrame.new(pos), NE, 1)
		local em = emissor(fundo, cor, 40 * forca, 0.9, raio * 0.26, V3(0, -26, 0), 180, host)
		em.Drag = 1.6
		em:Emit(math.floor(42 + raio * 5))
		task.delay(1.3, function() host:Destroy() end)
		-- destroços pequenos (pedra voando)
		local qtdPedras = math.clamp(math.floor(raio * 1.4 + 4), 4, 16)
		for i = 1, qtdPedras do
			local ang = RND() * math.pi * 2
			local forc = (0.45 + RND() * 0.75) * raio
			local tam = 0.5 + RND() * 1.3
			local corP = (RND() < 0.6) and COR.pedra or COR.pedraClara
			local pedra = peca(V3(tam * (0.7 + RND() * 0.6), tam * (0.6 + RND() * 0.5), tam), corP, CFrame.new(pos + V3(math.cos(ang) * 1.2, 0.4, math.sin(ang) * 1.2)) * CFrame.Angles(RND() * 3, RND() * 3, RND() * 3), SP, 0)
			adicionarCorpo(pedra, V3(math.cos(ang) * forc * 0.55, forc * 0.85 + 5, math.sin(ang) * forc * 0.55), V3((RND() - 0.5) * 12, (RND() - 0.5) * 12, (RND() - 0.5) * 12), 5, 46, 0.32)
		end
		-- fumaça, poeira e rachaduras
		if not semFumaca then
			FX.fumaca(pos + V3(0, 1.2, 0), raio * 0.32, math.floor(12 + raio * 2))
		end
		FX.poeira(pos, raio * 0.4)
		if not semRachadura then
			FX.rachaduras(pos, cor, math.floor(5 + raio * 0.5), raio * 0.85)
		end
	end

	-- ===================== destruição do cenário =====================
	local function corpoOriginal(p, vel, spin, vida, grav, quica)
		if emCorpo[p] then return end
		emCorpo[p] = true
		adicionarCorpo(p, vel, spin or V3(0, 0, 0), vida or 6, grav or 44, quica or 0.22, true)
	end
	FX.corpoOriginal = corpoOriginal

	local function centroModelo(m)
		local s, n = V3(0, 0, 0), 0
		for _, c in ipairs(m:GetDescendants()) do
			if c:IsA("BasePart") then s += c.Position n += 1 end
		end
		return n > 0 and s / n or V3(0, 0, 0)
	end

	-- estilhaça as lajotas do piso em volta de um ponto
	function FX.estilhacar(centro, raio, forca)
		forca = forca or 1
		local arena = Workspace:FindFirstChild("ArenaMagia")
		local f = arena and arena:FindFirstChild("Lajotas")
		if not f then return 0 end
		local n = 0
		for _, p in ipairs(f:GetChildren()) do
			if p:IsA("BasePart") and not emCorpo[p] then
				local dx, dz = p.Position.X - centro.X, p.Position.Z - centro.Z
				local dist = math.sqrt(dx * dx + dz * dz)
				if dist <= raio then
					local k = 1 - dist / raio
					local ux, uz = dx / math.max(dist, 0.01), dz / math.max(dist, 0.01)
					local h = 5 + 13 * k
					local v = V3(ux * (5 + 12 * k) * forca, h * (0.8 + RND() * 0.5), uz * (5 + 12 * k) * forca)
					corpoOriginal(p, v, V3((RND() - 0.5) * 9, (RND() - 0.5) * 6, (RND() - 0.5) * 9), 8, 46, 0.12)
					n += 1
				end
			end
		end
		return n
	end

	-- derruba pilares inteiros (pedaços viram escombros)
	function FX.destruirPilares(centro, raio, forca, dirPreferida)
		forca = forca or 1
		local arena = Workspace:FindFirstChild("ArenaMagia")
		local f = arena and arena:FindFirstChild("Pilares")
		if not f then return 0 end
		local n = 0
		for _, m in ipairs(f:GetChildren()) do
			if m:IsA("Model") then
				local cp = centroModelo(m)
				local dx, dz = cp.X - centro.X, cp.Z - centro.Z
				local dist = math.sqrt(dx * dx + dz * dz)
				if dist <= raio then
					local k = 1 - dist / math.max(raio, 1)
					local ux, uz = dx / math.max(dist, 0.01), dz / math.max(dist, 0.01)
					local dir = V3(ux * 0.8 + (RND() - 0.5) * 0.5, 0, uz * 0.8 + (RND() - 0.5) * 0.5)
					if dirPreferida then dir = V3(dirPreferida.X * 0.85 + ux * 0.35, 0, dirPreferida.Z * 0.85 + uz * 0.35) end
					if dir.Magnitude < 0.01 then dir = V3(1, 0, 0) end
					dir = dir.Unit
					for _, p in ipairs(m:GetDescendants()) do
						if p:IsA("BasePart") and not emCorpo[p] then
							local alt = p.Position.Y
							local vel = V3(dir.X * (4 + 10 * k + alt * 0.35) * forca, (3 + RND() * 5 + alt * 0.22) * forca, dir.Z * (4 + 10 * k + alt * 0.35) * forca)
							local spin = V3((RND() - 0.5) * 7, (RND() - 0.5) * 5, (RND() - 0.5) * 7)
							corpoOriginal(p, vel, spin, 10, 42, 0.18)
							n += 1
						end
					end
				end
			end
		end
		return n
	end

	-- desaba a torre central na direção dir (vetor unitário horizontal)
	function FX.desabarTorre(dir, forca)
		forca = forca or 1
		local arena = Workspace:FindFirstChild("ArenaMagia")
		local f = arena and arena:FindFirstChild("Torre")
		local tm = f and f:FindFirstChild("TorreCentral")
		if not tm then return 0 end
		dir = dir or V3(-1, 0, 0.25)
		dir = V3(dir.X, 0, dir.Z).Unit
		local base = centroModelo(tm)
		local eixo = V3(0, 1, 0):Cross(dir)
		local n = 0
		for _, p in ipairs(tm:GetDescendants()) do
			if p:IsA("BasePart") and not emCorpo[p] then
				local r = p.Position - V3(base.X, 0, base.Z)
				local h = math.max(0, r.Y)
				local k = 0.35 + h / 20
				local vel = V3(dir.X * (2 + 15 * k) * forca, (1.2 + RND() * 2.4) + h * 0.06, dir.Z * (2 + 15 * k) * forca)
				vel += V3((RND() - 0.5) * 3, 0, (RND() - 0.5) * 3)
				local spin = eixo * (0.5 + h * 0.1) + V3((RND() - 0.5) * 2.4, (RND() - 0.5) * 2.0, (RND() - 0.5) * 2.4)
				corpoOriginal(p, vel, spin, 12, 38, 0.16)
				n += 1
			end
		end
		return n
	end

	-- arranca cristais e braseiros em volta
	function FX.destruirExtras(centro, raio, forca)
		forca = forca or 1
		local arena = Workspace:FindFirstChild("ArenaMagia")
		local f = arena and arena:FindFirstChild("Cristais")
		if not f then return 0 end
		local n = 0
		for _, m in ipairs(f:GetChildren()) do
			if m:IsA("Model") then
				local cp = centroModelo(m)
				local dx, dz = cp.X - centro.X, cp.Z - centro.Z
				local dist = math.sqrt(dx * dx + dz * dz)
				if dist <= raio then
					local ux, uz = dx / math.max(dist, 0.01), dz / math.max(dist, 0.01)
					for _, p in ipairs(m:GetDescendants()) do
						if p:IsA("BasePart") and not emCorpo[p] then
							local vel = V3(ux * (7 + RND() * 7) * forca, (9 + RND() * 9) * forca, uz * (7 + RND() * 7) * forca)
							corpoOriginal(p, vel, V3((RND() - 0.5) * 12, (RND() - 0.5) * 8, (RND() - 0.5) * 12), 8, 44, 0.25)
							n += 1
						end
					end
				end
			end
		end
		return n
	end

	return FX
end)()
return FX
