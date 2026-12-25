-- ajuste_luz.luau — refina o preset "Eclipse Carmesim" (mais frio/azul, menos rosa)
-- e reduz o brilho das luzes locais da arena. Rodar no Edit (idempotente).
local Lighting = game:GetService("Lighting")
local WS = game:GetService("Workspace")
local RGB = Color3.fromRGB
local arena = WS:FindFirstChild("ArenaMagia")
local n = 0

-- 1) luzes locais: brilho e alcance menores (menos "pink wash" na pedra)
if arena then
	for _, d in ipairs(arena:GetDescendants()) do
		if d:IsA("PointLight") then
			local host = d.Parent
			local nome = host and host.Name or ""
			if nome == "LuzCristal" then
				d.Brightness = 0.9; d.Range = 15
			elseif nome == "Chama" then
				d.Brightness = 1.0; d.Range = 14
			elseif nome == "Fogo" then
				d.Brightness = 1.3; d.Range = 18
			elseif nome == "TCristal" then
				d.Brightness = 1.4; d.Range = 20
			end
			d.Shadows = false
			n += 1
		end
	end
end

-- 2) preset global mais frio e contido
Lighting.Brightness = 1.45
Lighting.Ambient = RGB(16, 18, 42)
Lighting.OutdoorAmbient = RGB(46, 56, 112)
Lighting.ExposureCompensation = 0.12
Lighting.EnvironmentDiffuseScale = 0.6
Lighting.EnvironmentSpecularScale = 0.9
Lighting.ShadowSoftness = 0.4
Lighting.ColorShift_Top = RGB(30, 26, 74)
Lighting.ColorShift_Bottom = RGB(64, 24, 60)
Lighting.FogColor = RGB(22, 20, 50)

local atm = Lighting:FindFirstChildOfClass("Atmosphere")
local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
local dof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
local raios = Lighting:FindFirstChildOfClass("SunRaysEffect")
local sky = Lighting:FindFirstChildOfClass("Sky")
if atm then
	atm.Density = 0.26; atm.Offset = 0.18; atm.Glare = 0.3; atm.Haze = 1.3
	atm.Color = RGB(96, 116, 196); atm.Decay = RGB(132, 44, 84)
end
if bloom then bloom.Intensity = 0.45; bloom.Size = 24; bloom.Threshold = 1.20 end
if cc then cc.Brightness = 0.0; cc.Contrast = 0.20; cc.Saturation = 0.08; cc.TintColor = RGB(236, 240, 255) end
if dof then dof.FarIntensity = 0.22; dof.FocusDistance = 46; dof.InFocusRadius = 90; dof.NearIntensity = 0 end
if raios then raios.Intensity = 0.04; raios.Spread = 0.4 end
if sky then sky.StarCount = 6000 end

return string.format("AjusteLuz ok: luzes ajustadas=%d | Brightness=%.2f Ambient=%s OutdoorAmbient=%s | Bloom=%.2f/%.0f/%.2f CC=%.2f/%.2f/%.2f",
	n, Lighting.Brightness, tostring(Lighting.Ambient), tostring(Lighting.OutdoorAmbient),
	bloom and bloom.Intensity or -1, bloom and bloom.Size or -1, bloom and bloom.Threshold or -1,
	cc and cc.Contrast or -1, cc and cc.Saturation or -1, cc and cc.Brightness or -1)
