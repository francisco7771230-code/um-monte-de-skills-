local sps = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
local s = sps:FindFirstChild("MagiaEngine")
if not s then return "sem script" end
local src = s.Source
if type(loadstring) ~= "function" then return "sem loadstring; tamanho=" .. #src end
local f, err = loadstring(src, "MagiaEngine")
if f then return "SINTAXE OK; tamanho=" .. #src end
return "ERRO: " .. tostring(err)
