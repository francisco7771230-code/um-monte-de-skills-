-- q_estudo.luau — radiografia de um lugar (Edit): luz, pós, céu, VFX, UI, contagens
local Lighting = game:GetService("Lighting")
local WS = workspace
local out = {}
local function add(s) out[#out + 1] = s end
local function fmt(v)
	if typeof(v) == "Color3" then
		return string.format("(%d,%d,%d)", v.R * 255, v.G * 255, v.B * 255)
	elseif typeof(v) == "EnumItem" then
		return tostring(v)
	elseif typeof(v) == "number" then
		if v == math.floor(v) then return tostring(v) end
		return string.format("%.3f", v)
	end
	return tostring(v)
end
local function props(obj, list)
	local p = {}
	for _, k in ipairs(list) do
		local ok, v = pcall(function() return obj[k] end)
		if ok then p[#p + 1] = k .. "=" .. fmt(v) end
	end
	return table.concat(p, " ")
end

add("== LUGAR: " .. tostring(game.Name) .. " | maxPlayers? ")
-- contagens
local counts, parts = {}, 0
for _, d in ipairs(game:GetDescendants()) do
	local c = d.ClassName
	counts[c] = (counts[c] or 0) + 1
end
local keys = {}
for k in pairs(counts) do keys[#keys + 1] = k end
table.sort(keys, function(a, b) return counts[a] > counts[b] end)
local cc = {}
for i = 1, math.min(#keys, 30) do cc[#cc + 1] = keys[i] .. "=" .. counts[keys[i]] end
add("CLASSES(top30): " .. table.concat(cc, ", "))
add("TOTAL instancias=" .. #game:GetDescendants())

-- Lighting
add("LIGHTING: " .. props(Lighting, { "Technology", "LightingStyle", "PrioritizeLightingQuality", "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "TimeOfDay", "GeographicLatitude", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "GlobalShadows", "ShadowSoftness", "FogStart", "FogEnd", "FogColor", "ColorShift_Top", "ColorShift_Bottom" }))
for _, c in ipairs(Lighting:GetChildren()) do
	local cn = c.ClassName
	if cn == "Atmosphere" then add("  Atmosphere: " .. props(c, { "Density", "Offset", "Glare", "Haze", "Color", "Decay" }))
	elseif cn == "Sky" then add("  Sky: " .. props(c, { "StarCount", "CelestialBodiesShown", "MoonAngularSize", "SunAngularSize", "MoonTextureId", "SunTextureId", "SkyboxUp" }))
	elseif cn == "BloomEffect" then add("  Bloom: " .. props(c, { "Enabled", "Intensity", "Size", "Threshold" }))
	elseif cn == "ColorCorrectionEffect" then add("  ColorCorrection: " .. props(c, { "Enabled", "Brightness", "Contrast", "Saturation", "TintColor" }))
	elseif cn == "ColorGradingEffect" then add("  ColorGrading: " .. props(c, { "Enabled", "TonemapperPreset" }))
	elseif cn == "SunRaysEffect" then add("  SunRays: " .. props(c, { "Enabled", "Intensity", "Spread" }))
	elseif cn == "DepthOfFieldEffect" then add("  DOF: " .. props(c, { "Enabled", "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity" }))
	elseif cn == "BlurEffect" then add("  Blur: " .. props(c, { "Enabled", "Size" }))
	elseif cn == "Clouds" then add("  Clouds: " .. props(c, { "Enabled", "Cover", "Density", "Color", "Offset" }))
	elseif cn ~= "Terrain" then add("  outro: " .. cn .. ":" .. c.Name)
	end
end
local terr = WS:FindFirstChildOfClass("Terrain")
local clouds = terr and terr:FindFirstChildOfClass("Clouds")
if clouds then add("CLOUDS(terrain): " .. props(clouds, { "Enabled", "Cover", "Density", "Color", "Offset" })) end
local cam = WS.CurrentCamera
if cam then add("CAMERA: " .. props(cam, { "FieldOfView", "CameraType" })) end
-- workspace top
local top = {}
for _, c in ipairs(WS:GetChildren()) do
	if #top < 14 and not c:IsA("Terrain") then
		local n = 0
		for _ in ipairs(c:GetDescendants()) do n += 1 end
		top[#top + 1] = c.ClassName .. ":" .. c.Name .. "(" .. n .. ")"
	end
end
add("WS top: " .. table.concat(top, ", "))

-- luzes
local nl, ns, totB, totR, maxR = 0, 0, 0, 0, 0
local lightKinds = {}
for _, d in ipairs(game:GetDescendants()) do
	if d:IsA("Light") then
		nl += 1
		lightKinds[d.ClassName] = (lightKinds[d.ClassName] or 0) + 1
		if d.Shadows then ns += 1 end
		totB += d.Brightness
		totR += d.Range
		if d.Range > maxR then maxR = d.Range end
	end
end
local lk = {}
for k, v in pairs(lightKinds) do lk[#lk + 1] = k .. "=" .. v end
if nl > 0 then
	add(string.format("LUZES: total=%d (%s) shadows=%d brilhoMed=%.1f rangeMed=%.1f rangeMax=%.0f", nl, table.concat(lk, ","), ns, totB / nl, totR / nl, maxR))
else
	add("LUZES: 0")
end

-- partículas
local pel = {}
for _, d in ipairs(game:GetDescendants()) do
	if d:IsA("ParticleEmitter") then pel[#pel + 1] = d end
end
if #pel > 0 then
	table.sort(pel, function(a, b) return a.Rate > b.Rate end)
	local s = {}
	for i = 1, math.min(#pel, 4) do
		local e = pel[i]
		local st = "  P" .. i .. ": " .. props(e, { "Rate", "Lifetime", "Speed", "LightEmission", "LightInfluence", "Orientation" }) .. " Size=" .. fmt(e.Size) .. " Tex=" .. tostring(e.Texture):sub(1, 70)
		s[#s + 1] = st
	end
	add("PARTICULAS total=" .. #pel)
	for _, x in ipairs(s) do add(x) end
end
local nb, nt, nh, nsa, nmv = 0, 0, 0, 0, 0
local texs = {}
for _, d in ipairs(game:GetDescendants()) do
	if d:IsA("Beam") then nb += 1
	elseif d:IsA("Trail") then nt += 1
	elseif d:IsA("Highlight") then nh += 1
	elseif d:IsA("SurfaceAppearance") then nsa += 1
	elseif d:IsA("MaterialVariant") then nmv += 1
	end
	if (d:IsA("Decal") or d:IsA("Texture") or d:IsA("ImageLabel") or d:IsA("ImageButton") or d:IsA("Sky")) and #texs < 6 then
		local ok, id = pcall(function() return d.Texture or d.Image or d.SkyboxUp end)
		if ok and id and tostring(id) ~= "" then texs[#texs + 1] = tostring(d.ClassName) .. ":" .. tostring(id):sub(1, 64) end
	end
end
add(string.format("VFX: Beams=%d Trails=%d Highlights=%d SurfaceAppearance=%d MaterialVariant=%d", nb, nt, nh, nsa, nmv))
if #texs > 0 then add("TEXTURAS ex: " .. table.concat(texs, " | ")) end

-- modos de material e cores dominantes de BasePart
local mats, matTop = {}, {}
local nBase = 0
for _, d in ipairs(WS:GetDescendants()) do
	if d:IsA("BasePart") then
		nBase += 1
		local m = d.Material.Name
		mats[m] = (mats[m] or 0) + 1
	end
end
for k, v in pairs(mats) do matTop[#matTop + 1] = { k, v } end
table.sort(matTop, function(a, b) return a[2] > b[2] end)
local ms = {}
for i = 1, math.min(#matTop, 8) do ms[#ms + 1] = matTop[i][1] .. "=" .. matTop[i][2] end
add("BASEPARTS no WS=" .. nBase .. " materiais: " .. table.concat(ms, ", "))

-- UI
local ui = {}
for _, d in ipairs(game:GetDescendants()) do
	if d:IsA("ScreenGui") then
		local n = 0
		for _ in ipairs(d:GetDescendants()) do n += 1 end
		ui[#ui + 1] = d.Name .. "(" .. n .. ")"
	end
end
if #ui > 0 then add("SCREENGUI(" .. #ui .. "): " .. table.concat(ui, ", "):sub(1, 300)) end
return table.concat(out, "\n")
