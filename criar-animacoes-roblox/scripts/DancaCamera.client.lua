-- LocalScript em StarterPlayer > StarterPlayerScripts. Digite test no chat.
local Clips = game:GetService("AnimationClipProvider")
local RunService = game:GetService("RunService")
local TextChat = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local function sine(t) return math.sin(t * math.pi / 2) end
local function quad(t) return 1 - (1 - t) ^ 2 end
local function back(t) local c, u = 1.70158, t - 1 return 1 + (c + 1) * u ^ 3 + c * u ^ 2 end

-- quadro (60 fps), {altura, agacho, tronco, braçoD, braçoE, pernaD, pernaE, cabeça}, curva
local K = {
	{0,   {0, 0, 0, 10, -10, 4, -4, 0}, sine},
	{24,  {0, 26, -6, 35, -35, 14, -14, 8}, sine},
	{33,  {80, -6, 4, 160, -160, 22, -22, -10}, back},
	{54,  {0, 30, 0, 70, -70, 18, -18, 12}, quad},
	{66,  {0, 4, -14, 30, -130, 8, -16, -14}, back},
	{96,  {0, 4, 14, 130, -30, 16, -8, 14}, back},
	{126, {0, 4, -14, 30, -130, 8, -16, -14}, back},
	{150, {0, 22, 0, -20, 20, 12, -12, 6}, sine},
	{162, {14, 0, 0, 145, -145, 26, -26, 0}, back},
	{222, {10, 2, 3, 150, -140, 26, -26, 6}, sine},
	{270, {0, 0, 0, 10, -10, 4, -4, 0}, sine},
}

local function valores(f)
	local i = 2
	while K[i][1] < f do i += 1 end
	local a, b = K[i - 1], K[i]
	local e = b[3]((f - a[1]) / (b[1] - a[1]))
	local v = {}
	for j = 1, 8 do v[j] = a[2][j] + (b[2][j] - a[2][j]) * e end
	return v
end

local function pose(nome, pai, cf)
	local p = Instance.new("Pose")
	p.Name = nome
	p.CFrame = cf or CFrame.identity
	p.Parent = pai
	return p
end

local ks = Instance.new("KeyframeSequence")
ks.Name = "DancaTeste"
ks.Loop = false
ks.Priority = Enum.AnimationPriority.Action

for f = 0, 270, 2 do
	local h, agacho, tronco, bd, be, pd, pe, cabeca = table.unpack(valores(f))
	local kf = Instance.new("Keyframe")
	kf.Time = f / 60
	local raiz = pose("HumanoidRootPart", kf)
	local torso = pose("Torso", raiz, CFrame.new(0, 0, (h - agacho) / 50) * CFrame.Angles(0, math.rad(tronco), 0))
	pose("Head", torso, CFrame.Angles(0, math.rad(cabeca), 0))
	-- braços e pernas do R6: o eixo X da junta abre para o lado
	pose("Right Arm", torso, CFrame.Angles(math.rad(-bd), 0, 0))
	pose("Left Arm", torso, CFrame.Angles(math.rad(be), 0, 0))
	pose("Right Leg", torso, CFrame.Angles(math.rad(-pd), 0, 0))
	pose("Left Leg", torso, CFrame.Angles(math.rad(pe), 0, 0))
	kf.Parent = ks
end

local boneco = workspace:WaitForChild("BonecoDanca")
local animator = boneco:WaitForChild("Humanoid"):WaitForChild("Animator")
local anim = Instance.new("Animation")
anim.AnimationId = Clips:RegisterAnimationClip(ks) -- ID temporário do Studio
local track = animator:LoadAnimation(anim)

local gui = Instance.new("ScreenGui")
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
local flash = Instance.new("Frame")
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundColor3 = Color3.new(1, 1, 1)
flash.BackgroundTransparency = 1
flash.Parent = gui
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local alvo = Vector3.new(0, 3, -12)
-- segundo, posição da câmera em relação ao boneco, campo de visão
local CAM = {
	{0.0, Vector3.new(0, 1, 16), 70},
	{0.4, Vector3.new(0, -1, 12), 60},
	{0.55, Vector3.new(0, 0, 14), 82},
	{1.1, Vector3.new(6, 1, 11), 65},
	{1.6, Vector3.new(-6, 1, 11), 65},
	{2.5, Vector3.new(0, 2, 10), 55},
	{2.7, Vector3.new(0, 0, 12), 80},
	{4.5, Vector3.new(0, 1, 13), 68},
}

local ocupado = false
local function tocar()
	if ocupado then return end
	ocupado = true
	local camera = workspace.CurrentCamera
	local tipo, fov = camera.CameraType, camera.FieldOfView
	camera.CameraType = Enum.CameraType.Scriptable
	track:Play(0)
	local inicio, piscou, con = os.clock(), false, nil
	con = RunService.RenderStepped:Connect(function()
		local t = os.clock() - inicio
		if t >= 4.5 then
			con:Disconnect()
			camera.CameraType, camera.FieldOfView = tipo, fov
			ocupado = false
			return
		end
		local i = 2
		while CAM[i][1] < t do i += 1 end
		local a, b = CAM[i - 1], CAM[i]
		local e = quad((t - a[1]) / (b[1] - a[1]))
		local tremor = Vector3.zero
		if t > 0.9 and t < 1.15 then -- aterrissagem
			local forca = (1.15 - t) * 1.6
			tremor = Vector3.new(math.noise(t * 40, 0), math.noise(0, t * 40), 0) * forca
		end
		camera.CFrame = CFrame.lookAt(alvo + a[2]:Lerp(b[2], e) + tremor, alvo + tremor)
		camera.FieldOfView = a[3] + (b[3] - a[3]) * e
		if not piscou and t >= 2.7 then
			piscou = true
			flash.BackgroundTransparency = 0.1
			TweenService:Create(flash, TweenInfo.new(0.18), {BackgroundTransparency = 1}):Play()
		end
	end)
end

TextChat.SendingMessage:Connect(function(m)
	if m.Text:lower():match("^%s*test%s*$") then tocar() end
end)
