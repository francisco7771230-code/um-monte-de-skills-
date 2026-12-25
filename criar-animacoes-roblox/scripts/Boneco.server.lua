-- Script em ServerScriptService: só cria o boneco.
local Players = game:GetService("Players")
local boneco = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R6)
boneco.Name = "BonecoDanca"
boneco:PivotTo(CFrame.new(0, 3, -12) * CFrame.Angles(0, math.pi, 0))
boneco.HumanoidRootPart.Anchored = true
local humanoid = boneco:FindFirstChildOfClass("Humanoid")
if not humanoid:FindFirstChildOfClass("Animator") then Instance.new("Animator", humanoid) end
boneco.Parent = workspace
