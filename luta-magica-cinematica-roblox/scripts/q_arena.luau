local a = workspace:FindFirstChild("ArenaMagia")
if not a then return "sem arena" end
local out = {}
for _, pasta in ipairs(a:GetChildren()) do
	out[#out+1] = pasta.Name .. "(" .. #pasta:GetChildren() .. ")"
end
local pil = a:FindFirstChild("Pilares")
if pil then
	for _, m in ipairs(pil:GetChildren()) do
		local base = m:FindFirstChild("Base")
		local p = base and base.Position or Vector3.zero
		out[#out+1] = m.Name .. "@" .. string.format("%.1f,%.1f,%.1f", p.X, p.Y, p.Z) .. " parts=" .. #m:GetChildren()
	end
end
local cris = a:FindFirstChild("Cristais")
if cris then
	for _, m in ipairs(cris:GetChildren()) do
		local b = m:FindFirstChild("Rocha") or m:FindFirstChild("Pé")
		local p = b and b.Position or Vector3.zero
		out[#out+1] = m.Name .. "@" .. string.format("%.1f,%.1f,%.1f", p.X, p.Y, p.Z)
	end
end
return table.concat(out, " | ")
