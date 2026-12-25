-- TD_Config: dados de balanceamento do Tower Defense (ModuleScript em ReplicatedStorage)

local Config = {}

Config.START_COINS = 500
Config.START_LIVES = 20
Config.INTERMISSION_TIME = 20
Config.SELL_REFUND = 0.7
Config.EARLY_CALL_BONUS_PER_SEC = 1
Config.MAX_LEVEL = 4
Config.TOTAL_WAVES = 20

Config.HP_GROWTH = 1.14
Config.BOUNTY_GROWTH = 1.07
Config.SPEED_GROWTH = 1.015
Config.SPEED_GROWTH_CAP = 1.35

Config.TowerOrder = { "blaster", "cannon", "frost", "sniper" }

Config.Towers = {
	blaster = {
		name = "Blaster",
		role = "Dano unico",
		hotkey = "1",
		color = Color3.fromRGB(80, 160, 255),
		levels = {
			{ cost = 150, damage = 12, range = 17.0, cooldown = 0.55 },
			{ cost = 140, damage = 20, range = 18.5, cooldown = 0.50 },
			{ cost = 280, damage = 33, range = 20.0, cooldown = 0.45 },
			{ cost = 520, damage = 55, range = 22.0, cooldown = 0.40 },
		},
	},
	cannon = {
		name = "Cannon",
		role = "Dano em area",
		hotkey = "2",
		color = Color3.fromRGB(255, 140, 50),
		levels = {
			{ cost = 300, damage = 36, range = 15.0, cooldown = 1.60, splash = 7.0 },
			{ cost = 240, damage = 58, range = 16.0, cooldown = 1.50, splash = 8.0 },
			{ cost = 460, damage = 92, range = 17.0, cooldown = 1.40, splash = 9.5 },
			{ cost = 820, damage = 150, range = 18.0, cooldown = 1.30, splash = 11.0 },
		},
	},
	frost = {
		name = "Frost",
		role = "Lentidao em area",
		hotkey = "3",
		color = Color3.fromRGB(120, 220, 255),
		levels = {
			{ cost = 250, damage = 8, range = 14.0, cooldown = 1.00, splash = 5.0, slow = 0.60, slowDuration = 1.6 },
			{ cost = 200, damage = 13, range = 15.0, cooldown = 0.90, splash = 5.5, slow = 0.50, slowDuration = 1.8 },
			{ cost = 380, damage = 20, range = 16.0, cooldown = 0.80, splash = 6.0, slow = 0.40, slowDuration = 2.0 },
			{ cost = 680, damage = 32, range = 17.0, cooldown = 0.70, splash = 6.5, slow = 0.30, slowDuration = 2.4 },
		},
	},
	sniper = {
		name = "Sniper",
		role = "Alcance longo",
		hotkey = "4",
		color = Color3.fromRGB(110, 240, 200),
		pierceArmor = true,
		levels = {
			{ cost = 400, damage = 75, range = 30.0, cooldown = 2.20 },
			{ cost = 320, damage = 130, range = 34.0, cooldown = 2.00 },
			{ cost = 560, damage = 215, range = 38.0, cooldown = 1.80 },
			{ cost = 980, damage = 360, range = 42.0, cooldown = 1.60 },
		},
	},
}

Config.Enemies = {
	grunt = {
		name = "Goblin",
		hp = 40,
		speed = 6.0,
		bounty = 12,
		leak = 1,
		armor = 0.0,
		size = 1.0,
		color = Color3.fromRGB(80, 200, 95),
		bodyColor = Color3.fromRGB(52, 150, 70),
	},
	runner = {
		name = "Corredor",
		hp = 26,
		speed = 11.0,
		bounty = 14,
		leak = 1,
		armor = 0.0,
		size = 0.82,
		color = Color3.fromRGB(255, 214, 60),
		bodyColor = Color3.fromRGB(235, 160, 40),
	},
	armored = {
		name = "Blindado",
		hp = 95,
		speed = 4.2,
		bounty = 24,
		leak = 2,
		armor = 0.35,
		size = 1.25,
		color = Color3.fromRGB(140, 165, 200),
		bodyColor = Color3.fromRGB(90, 110, 140),
	},
	boss = {
		name = "CHEFE",
		hp = 650,
		speed = 3.2,
		bounty = 160,
		leak = 5,
		armor = 0.20,
		size = 1.9,
		color = Color3.fromRGB(235, 70, 100),
		bodyColor = Color3.fromRGB(160, 40, 70),
	},
}

-- Cada onda: lista de grupos em sequencia. spacing = segundos entre inimigos do grupo.
Config.Waves = {
	{ groups = { { type = "grunt", count = 8, spacing = 0.85 } }, bonus = 40 },
	{ groups = { { type = "grunt", count = 6, spacing = 0.80 }, { type = "runner", count = 5, spacing = 0.55 } }, bonus = 45 },
	{ groups = { { type = "runner", count = 10, spacing = 0.45 }, { type = "grunt", count = 6, spacing = 0.70 } }, bonus = 50 },
	{ groups = { { type = "armored", count = 4, spacing = 1.20 }, { type = "grunt", count = 8, spacing = 0.65 } }, bonus = 60 },
	{ groups = { { type = "grunt", count = 14, spacing = 0.50 }, { type = "runner", count = 8, spacing = 0.45 } }, bonus = 70 },
	{ groups = { { type = "armored", count = 5, spacing = 1.10 }, { type = "runner", count = 10, spacing = 0.40 } }, bonus = 80 },
	{ groups = { { type = "runner", count = 16, spacing = 0.35 }, { type = "armored", count = 4, spacing = 1.20 } }, bonus = 85 },
	{ groups = { { type = "grunt", count = 18, spacing = 0.45 }, { type = "armored", count = 7, spacing = 1.00 } }, bonus = 95 },
	{ groups = { { type = "armored", count = 9, spacing = 0.90 }, { type = "runner", count = 12, spacing = 0.35 } }, bonus = 105 },
	{ groups = { { type = "boss", count = 1, spacing = 1.00 }, { type = "grunt", count = 10, spacing = 0.50 } }, bonus = 180 },
	{ groups = { { type = "grunt", count = 20, spacing = 0.40 }, { type = "runner", count = 12, spacing = 0.30 } }, bonus = 120 },
	{ groups = { { type = "armored", count = 10, spacing = 0.80 }, { type = "runner", count = 10, spacing = 0.35 } }, bonus = 130 },
	{ groups = { { type = "runner", count = 22, spacing = 0.25 }, { type = "grunt", count = 12, spacing = 0.45 } }, bonus = 140 },
	{ groups = { { type = "armored", count = 12, spacing = 0.75 }, { type = "grunt", count = 10, spacing = 0.45 } }, bonus = 150 },
	{ groups = { { type = "boss", count = 2, spacing = 2.00 }, { type = "runner", count = 12, spacing = 0.35 } }, bonus = 220 },
	{ groups = { { type = "grunt", count = 24, spacing = 0.35 }, { type = "armored", count = 10, spacing = 0.80 } }, bonus = 170 },
	{ groups = { { type = "runner", count = 26, spacing = 0.22 }, { type = "armored", count = 8, spacing = 0.90 } }, bonus = 185 },
	{ groups = { { type = "armored", count = 16, spacing = 0.65 }, { type = "boss", count = 1, spacing = 1.00 } }, bonus = 240 },
	{ groups = { { type = "runner", count = 24, spacing = 0.25 }, { type = "grunt", count = 20, spacing = 0.35 }, { type = "armored", count = 10, spacing = 0.70 } }, bonus = 220 },
	{ groups = { { type = "boss", count = 3, spacing = 2.50 }, { type = "armored", count = 12, spacing = 0.60 }, { type = "runner", count = 16, spacing = 0.30 } }, bonus = 500 },
}

Config.TargetModes = { "first", "last", "strongest", "weakest", "closest" }
Config.TargetLabels = {
	first = "Primeiro",
	last = "Ultimo",
	strongest = "Mais forte",
	weakest = "Mais fraco",
	closest = "Mais perto",
}

function Config.getWaveScale(waveNum)
	return {
		hp = Config.HP_GROWTH ^ (waveNum - 1),
		bounty = Config.BOUNTY_GROWTH ^ (waveNum - 1),
		speed = math.min(Config.SPEED_GROWTH ^ (waveNum - 1), Config.SPEED_GROWTH_CAP),
	}
end

function Config.getWavePreview(waveNum)
	local wave = Config.Waves[waveNum]
	if not wave then
		return ""
	end
	local parts = {}
	for _, group in ipairs(wave.groups) do
		local def = Config.Enemies[group.type]
		local nm = def and def.name or group.type
		table.insert(parts, tostring(group.count) .. "x " .. nm)
	end
	return table.concat(parts, ", ")
end

return Config
