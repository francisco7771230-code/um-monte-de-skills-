local pg = game:GetService("Players").LocalPlayer.PlayerGui
local gui = pg:FindFirstChild("MagiaUI")
if not gui then return "sem MagiaUI" end
local vf = workspace:FindFirstChild("MagiaVFX")
local at = workspace:FindFirstChild("MagiaAtores")
local cam = workspace.CurrentCamera
local bR = gui:FindFirstChild("BarraRubra")
local bC = gui:FindFirstChild("BarraColosso")
local cI = gui:FindFirstChild("CardInicial")
local cF = gui:FindFirstChild("CardFinal")
local bt = gui:FindFirstChild("BotaoMagia")
local btTxt = bt and bt:FindFirstChild("Texto")
local L = game:GetService("Lighting")
local cc = L:FindFirstChildOfClass("ColorCorrectionEffect")
local bl = L:FindFirstChildOfClass("BloomEffect")
local terr = workspace:FindFirstChildOfClass("Terrain")
local cl = terr and terr:FindFirstChildOfClass("Clouds")
local function z(pos) return string.format("%.1f,%.1f,%.1f", pos.X, pos.Y, pos.Z) end
local tR = at and at:FindFirstChild("Rubra") and at.Rubra:FindFirstChild("Torso")
local tC = at and at:FindFirstChild("Colosso") and at.Colosso:FindFirstChild("Torso")
local garrafa = at and at:FindFirstChild("Rubra")
return string.format("estado=%s t=%.2f vfx=%d atores=%d cam=%s fov=%.1f | rubra=%s colosso=%s | vidaR=%s vidaC=%s | cardIni=%s cardFim=%s botao=%s/%s | exp=%.2f bloom=%.2f sat=%.2f nuvem=%.2f",
	tostring(gui:GetAttribute("Estado")), tonumber(gui:GetAttribute("TAnim")) or -1, tonumber(gui:GetAttribute("VFX")) or -1,
	at and #at:GetChildren() or 0, z(cam.CFrame.Position), cam.FieldOfView,
	tR and z(tR.Position) or "-", tC and z(tC.Position) or "-",
	tostring(bR and bR:GetAttribute("Valor")), tostring(bC and bC:GetAttribute("Valor")),
	tostring(cI and cI.Visible), tostring(cF and cF.Visible), tostring(bt and bt.Visible), tostring(btTxt and btTxt.Text),
	L.ExposureCompensation, bl and bl.Intensity or -1, cc and cc.Saturation or -1, cl and cl.Cover or -1)
