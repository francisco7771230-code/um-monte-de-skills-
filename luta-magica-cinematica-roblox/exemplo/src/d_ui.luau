-- ============================================================================
--  UI (Magia v2): letreiro cinematográfico, cards com faixa em gradiente,
--  barras de vida com "fantasma" de dano e botão MAGIA! com fundo separado.
-- ============================================================================
local UI = (function()
	local TweenService = game:GetService("TweenService")
	local Players = game:GetService("Players")
	local C = Color3.fromRGB
	local COR = {
		car = C(255, 70, 96), rosa = C(255, 176, 196), vinho = C(96, 12, 40),
		verde = C(160, 255, 100), verde2 = C(80, 220, 190), tinta = C(12, 8, 22),
		roxo = C(150, 90, 255), branco = C(255, 246, 240), ouro = C(255, 200, 110),
	}
	local okF, FONTE_TITULO = pcall(function() return Enum.Font.Bangers end)
	if not okF then FONTE_TITULO = Enum.Font.GothamBlack end
	local FONTE_TXT = Enum.Font.GothamBold

	local function novo(classe, props)
		local o = Instance.new(classe)
		for k, v in pairs(props) do o[k] = v end
		return o
	end
	local function grad(o, a, b, rot)
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(a, b)
		g.Rotation = rot or 0
		g.Parent = o
		return g
	end
	local function gradAlfa(o, pontos, rot)
		local g = Instance.new("UIGradient")
		local ks = {}
		for _, p in ipairs(pontos) do ks[#ks + 1] = NumberSequenceKeypoint.new(p[1], p[2]) end
		g.Transparency = NumberSequence.new(ks)
		g.Rotation = rot or 0
		g.Parent = o
		return g
	end
	local function borda(o, cor, esp, trans)
		local s = Instance.new("UIStroke")
		s.Color = cor; s.Thickness = esp or 2; s.Transparency = trans or 0.15
		s.Parent = o
		return s
	end
	local function canto(o, raio)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(raio or 1, 0)
		c.Parent = o
		return c
	end
	local function tw(o, dur, props, estilo, dir, delay)
		local info = TweenInfo.new(dur, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out, 0, false, delay or 0)
		local t = TweenService:Create(o, info, props)
		t:Play()
		return t
	end

	local UI = { COR = COR }

	function UI.criar()
		local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
		local velho = pg:FindFirstChild("MagiaUI")
		if velho then velho:Destroy() end
		local gui = Instance.new("ScreenGui")
		gui.Name = "MagiaUI"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 30
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.Parent = pg
		UI.gui = gui

		-- ===== letreiro (barras pretas) =====
		UI.barraT = novo("Frame", { Name = "BarraTopo", Parent = gui, BackgroundColor3 = COR.tinta, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), Position = UDim2.new(0, 0, 0, 0), ZIndex = 5 })
		UI.barraB = novo("Frame", { Name = "BarraBaixo", Parent = gui, BackgroundColor3 = COR.tinta, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), Position = UDim2.new(0, 0, 1, 0), AnchorPoint = Vector2.new(0, 1), ZIndex = 5 })

		-- ===== barras de vida =====
		local function criarBarra(nome, lado, corA, corB)
			local esq = (lado == "rubra")
			local cont = novo("Frame", {
				Name = "Barra" .. nome, Parent = gui, BackgroundTransparency = 1,
				Size = UDim2.new(0.33, 0, 0.06, 0),
				Position = UDim2.new(esq and 0.03 or 0.97, 0, 0.10, 0),
				AnchorPoint = Vector2.new(esq and 0 or 1, 0), ZIndex = 12,
			})
			local lbl = novo("TextLabel", {
				Name = "Nome", Parent = cont, BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0.46, 0), Position = UDim2.new(0, 0, 0, 0),
				Font = FONTE_TITULO, Text = nome, TextColor3 = corA, TextScaled = true,
				TextXAlignment = esq and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right,
				ZIndex = 13,
			})
			borda(lbl, COR.tinta, 2, 0.15)
			local fundo = novo("Frame", {
				Name = "Fundo", Parent = cont, BackgroundColor3 = COR.tinta, BackgroundTransparency = 0.28,
				BorderSizePixel = 0, Size = UDim2.new(1, 0, 0.5, 0), Position = UDim2.new(0, 0, 0.5, 0), ZIndex = 12,
			})
			borda(fundo, corA, 1.5, 0.35)
			-- fantasma: fica no valor anterior e desce devagar (sensação de dano)
			local fantasma = novo("Frame", {
				Name = "Fantasma", Parent = fundo, BackgroundColor3 = COR.branco, BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(esq and 0 or 1, 0),
				AnchorPoint = Vector2.new(esq and 0 or 1, 0), ZIndex = 12, BackgroundTransparency = 0.35,
			})
			local fill = novo("Frame", {
				Name = "Preenchimento", Parent = fundo, BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(esq and 0 or 1, 0),
				AnchorPoint = Vector2.new(esq and 0 or 1, 0), ZIndex = 13,
			})
			grad(fill, corA, corB, esq and 0 or 180)
			cont:SetAttribute("Valor", 100)
			return cont, fill, fundo, fantasma
		end
		local br, fr, frF, brG = criarBarra("Rubra", "rubra", COR.car, COR.rosa)
		local bc, fc, fcF, bcG = criarBarra("Colosso", "colosso", COR.verde, COR.verde2)
		UI.barras = {
			rubra = { cont = br, fill = fr, fundo = frF, fantasma = brG },
			colosso = { cont = bc, fill = fc, fundo = fcF, fantasma = bcG },
		}

		-- ===== card inicial =====
		local card = novo("Frame", { Name = "CardInicial", Parent = gui, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 10 })
		UI.cardInicial = card
		UI.faixaInicial = novo("Frame", { Name = "Faixa", Parent = card, BackgroundColor3 = COR.tinta, BackgroundTransparency = 0, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0.44, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 10 })
		gradAlfa(UI.faixaInicial, { { 0, 1 }, { 0.3, 0.1 }, { 0.7, 0.1 }, { 1, 1 } }, 90)
		local sub = novo("TextLabel", { Name = "Subtitulo", Parent = card, BackgroundTransparency = 1, Size = UDim2.new(0.4, 0, 0.032, 0), Position = UDim2.fromScale(0.5, 0.335), AnchorPoint = Vector2.new(0.5, 0.5), Font = FONTE_TXT, Text = "U M A   L U T A   M Á G I C A", TextColor3 = COR.ouro, TextScaled = true, ZIndex = 11 })
		borda(sub, COR.tinta, 1.5, 0.2)
		local lr = novo("TextLabel", { Name = "TituloRubra", Parent = card, BackgroundTransparency = 1, Size = UDim2.new(0.52, 0, 0.13, 0), Position = UDim2.fromScale(0.5, 0.425), AnchorPoint = Vector2.new(0.5, 0.5), Font = FONTE_TITULO, Text = "RUBRA", TextColor3 = Color3.new(1, 1, 1), TextScaled = true, ZIndex = 11 })
		grad(lr, COR.rosa, COR.car, 0); borda(lr, COR.vinho, 2.5, 0.05)
		local lvs = novo("TextLabel", { Name = "Versus", Parent = card, BackgroundTransparency = 1, Size = UDim2.new(0.2, 0, 0.032, 0), Position = UDim2.fromScale(0.5, 0.507), AnchorPoint = Vector2.new(0.5, 0.5), Font = FONTE_TXT, Text = "V E R S U S", TextColor3 = COR.roxo, TextScaled = true, ZIndex = 11 })
		borda(lvs, COR.tinta, 1.5, 0.15)
		local lc = novo("TextLabel", { Name = "TituloColosso", Parent = card, BackgroundTransparency = 1, Size = UDim2.new(0.6, 0, 0.12, 0), Position = UDim2.fromScale(0.5, 0.59), AnchorPoint = Vector2.new(0.5, 0.5), Font = FONTE_TITULO, Text = "COLOSSO", TextColor3 = Color3.new(1, 1, 1), TextScaled = true, ZIndex = 11 })
		grad(lc, COR.verde, C(70, 200, 190), 0); borda(lc, C(14, 52, 30), 2.5, 0.05)
		local ldica = novo("TextLabel", { Name = "Dica", Parent = card, BackgroundTransparency = 1, Size = UDim2.new(0.42, 0, 0.03, 0), Position = UDim2.fromScale(0.5, 0.685), AnchorPoint = Vector2.new(0.5, 0.5), Font = FONTE_TXT, Text = "Diga  “magia”  no chat ou toque em  MAGIA!", TextColor3 = COR.branco, TextScaled = true, ZIndex = 11 })
		borda(ldica, COR.tinta, 1.5, 0.3)
		UI.labelsInicial = { sub, lr, lvs, lc, ldica }
		for _, l in ipairs(UI.labelsInicial) do l:SetAttribute("Y", l.Position.Y.Scale) end

		-- ===== card final =====
		local cardF = novo("Frame", { Name = "CardFinal", Parent = gui, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 14 })
		UI.cardFinal = cardF
		UI.faixaFinal = novo("Frame", { Name = "Faixa", Parent = cardF, BackgroundColor3 = COR.tinta, BackgroundTransparency = 0, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0.34, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 14 })
		gradAlfa(UI.faixaFinal, { { 0, 1 }, { 0.28, 0.08 }, { 0.72, 0.08 }, { 1, 1 } }, 90)
		UI.tituloFinal = novo("TextLabel", { Name = "Titulo", Parent = cardF, BackgroundTransparency = 1, Size = UDim2.new(0.72, 0, 0.15, 0), Position = UDim2.fromScale(0.5, 0.465), AnchorPoint = Vector2.new(0.5, 0.5), Font = FONTE_TITULO, Text = "RUBRA VENCEU!", TextColor3 = Color3.new(1, 1, 1), TextScaled = true, ZIndex = 15 })
		grad(UI.tituloFinal, COR.rosa, COR.car, 0); borda(UI.tituloFinal, COR.vinho, 2.5, 0.05)
		UI.subFinal = novo("TextLabel", { Name = "Subtitulo", Parent = cardF, BackgroundTransparency = 1, Size = UDim2.new(0.52, 0, 0.04, 0), Position = UDim2.fromScale(0.5, 0.575), AnchorPoint = Vector2.new(0.5, 0.5), Font = FONTE_TXT, Text = "O Colosso de pedra virou pó sob o eclipse", TextColor3 = COR.rosa, TextScaled = true, ZIndex = 15 })
		borda(UI.subFinal, COR.tinta, 1.5, 0.2)

		-- ===== botão MAGIA! (fundo em Frame separado para o texto não ser tingido) =====
		local btn = novo("TextButton", {
			Name = "BotaoMagia", Parent = gui, AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
			Text = "", Size = UDim2.new(0.17, 0, 0.07, 0), Position = UDim2.new(0.5, 0, 0.935, 0),
			AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 20,
		})
		local btnFundo = novo("Frame", { Name = "Fundo", Parent = btn, BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 20 })
		canto(btnFundo, 1)
		grad(btnFundo, COR.car, COR.roxo, 20)
		borda(btnFundo, COR.rosa, 2, 0.05)
		local brilho = novo("Frame", { Name = "Brilho", Parent = btnFundo, BackgroundColor3 = COR.branco, BackgroundTransparency = 0.86, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0.42, 0), Position = UDim2.new(0, 0, 0, 0), ZIndex = 20 })
		canto(brilho, 1)
		local txt = novo("TextLabel", { Name = "Texto", Parent = btn, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromScale(0, 0), Font = FONTE_TITULO, Text = "MAGIA!", TextColor3 = COR.branco, TextScaled = true, ZIndex = 21, TextStrokeColor3 = COR.vinho, TextStrokeTransparency = 0.2 })
		local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0.08, 0); pad.PaddingRight = UDim.new(0.08, 0); pad.PaddingTop = UDim.new(0.12, 0); pad.PaddingBottom = UDim.new(0.12, 0); pad.Parent = txt
		local escala = Instance.new("UIScale"); escala.Scale = 1; escala.Parent = btn
		UI.botao = btn
		UI.botaoTexto = txt
		btn.Activated:Connect(function() if UI.aoClicar then UI.aoClicar() end end)
		btn.MouseEnter:Connect(function() tw(escala, 0.12, { Scale = 1.06 }) end)
		btn.MouseLeave:Connect(function() tw(escala, 0.12, { Scale = 1 }) end)
		btn.MouseButton1Down:Connect(function() tw(escala, 0.08, { Scale = 0.95 }) end)
		btn.MouseButton1Up:Connect(function() tw(escala, 0.1, { Scale = 1.04 }) end)
	end

	local function clampPct(p) return math.clamp(p, 0, 100) end

	function UI.vida(lado, pct)
		local b = UI.barras and UI.barras[lado]
		if not b then return end
		pct = clampPct(pct)
		local antes = b.cont:GetAttribute("Valor") or 100
		if pct >= antes then
			b.cont:SetAttribute("Valor", pct)
			b.fill.Size = UDim2.fromScale(pct / 100, 1)
			b.fantasma.Size = UDim2.fromScale(pct / 100, 1)
			return
		end
		b.cont:SetAttribute("Valor", pct)
		b.fantasma.Size = UDim2.fromScale(antes / 100, 1)
		tw(b.fill, 0.18, { Size = UDim2.fromScale(pct / 100, 1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		tw(b.fantasma, 0.42, { Size = UDim2.fromScale(pct / 100, 1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0.16)
		b.fundo.BackgroundColor3 = COR.tinta:Lerp(Color3.new(1, 1, 1), 0.55)
		tw(b.fundo, 0.3, { BackgroundColor3 = COR.tinta })
	end

	function UI.letterbox(vis)
		local h = vis and 0.075 or 0
		tw(UI.barraT, 0.35, { Size = UDim2.new(1, 0, h, 0) })
		tw(UI.barraB, 0.35, { Size = UDim2.new(1, 0, h, 0) })
	end

	function UI.cardInicialVis(vis)
		local c = UI.cardInicial
		if vis then
			c.Visible = true
			for i, d in ipairs(UI.labelsInicial) do
				local y = d:GetAttribute("Y") or 0.5
				d.TextTransparency = 1
				d.Position = UDim2.fromScale(0.5, y + 0.025)
				local s = d:FindFirstChildOfClass("UIStroke")
				if s then s.Transparency = 1 end
				local atraso = 0.05 + (i - 1) * 0.07
				tw(d, 0.34, { TextTransparency = 0, Position = UDim2.fromScale(0.5, y) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, atraso)
				if s then tw(s, 0.34, { Transparency = 0.2 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, atraso) end
			end
		else
			c.Visible = false
		end
	end

	function UI.cardFinalVis(vis)
		local c = UI.cardFinal
		if vis then
			c.Visible = true
			local t = UI.tituloFinal
			t.Size = UDim2.new(0.3, 0, 0.07, 0)
			t.TextTransparency = 1
			tw(t, 0.5, { Size = UDim2.new(0.72, 0, 0.15, 0), TextTransparency = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			UI.subFinal.TextTransparency = 1
			tw(UI.subFinal, 0.4, { TextTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0.25)
			UI.faixaFinal.BackgroundTransparency = 0
		else
			c.Visible = false
		end
	end

	function UI.reset(mostrarInicial)
		for _, lado in ipairs({ "rubra", "colosso" }) do
			local b = UI.barras[lado]
			b.cont:SetAttribute("Valor", 100)
			b.fill.Size = UDim2.fromScale(1, 1)
			b.fantasma.Size = UDim2.fromScale(1, 1)
			b.fundo.BackgroundColor3 = COR.tinta
		end
		UI.cardFinalVis(false)
		UI.cardInicialVis(mostrarInicial and true or false)
	end

	return UI
end)()
return UI
