local p = Instance.new("ParticleEmitter")
local nomes = {"Shape","ShapeRadius","ShapeLength","ShapePartial","ShapeStyle","ShapeInOut","SpreadAngle","Acceleration","Drag","Rotation","RotSpeed","Squash","WindAffectsDrag","FlipbookLayout"}
local out = {}
for _, n in ipairs(nomes) do
	local ok, err = pcall(function() local _ = p[n] end)
	out[#out+1] = n .. "=" .. (ok and "OK" or "X")
end
return table.concat(out, " ")
