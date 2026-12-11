-- Ironward vendors.
-- Curated gear vendors for levels 1-90 across every Chromie Time campaign,
-- plus War Within / Midnight hub vendors for the modern leveling band.
-- The client has no "vendors for this Chromie Time" API: packs are shipped
-- data. CanUseItem / the active challenge filter them at runtime. Opening a
-- merchant always scans live stock (authoritative for that NPC).

local _, IW = ...

local Vendors = {}
IW.Vendors = Vendors

-- UIChromieTimeExpansionInfo IDs (Retail). Matched by id, then by name.
-- Midnight / War Within are not Chromie rows today; they are level-band packs
-- keyed by name alias when Blizzard adds them, and by player level otherwise.
Vendors.CHROMIE_KEYS = {
	[5] = "cataclysm",
	[6] = "burning_crusade",
	[7] = "wrath",
	[8] = "mop",
	[9] = "wod",
	[10] = "legion",
	[14] = "shadowlands",
	[15] = "bfa",
	[16] = "dragonflight",
}

local NAME_ALIASES = {
	{ key = "cataclysm", pattern = "cataclysm" },
	{ key = "burning_crusade", pattern = "outland" },
	{ key = "burning_crusade", pattern = "burning crusade" },
	{ key = "wrath", pattern = "lich king" },
	{ key = "wrath", pattern = "northrend" },
	{ key = "mop", pattern = "pandaria" },
	{ key = "wod", pattern = "draenor" },
	{ key = "legion", pattern = "legion" },
	{ key = "bfa", pattern = "battle for azeroth" },
	{ key = "bfa", pattern = "kul tiras" },
	{ key = "bfa", pattern = "zandalar" },
	{ key = "shadowlands", pattern = "shadowlands" },
	{ key = "dragonflight", pattern = "dragonflight" },
	{ key = "dragonflight", pattern = "dragon isles" },
	{ key = "war_within", pattern = "war within" },
	{ key = "war_within", pattern = "khaz algar" },
	{ key = "midnight", pattern = "midnight" },
}

--------------------------------------------------------------------
-- Shared item seeds (classic capital whites + catalog greens by band).
-- Invalid ids are skipped when the client has no data.
--------------------------------------------------------------------

local I = {}

I.cloth_starter = {
	791, 792, 793, 794, 3602, 3643, -- Knitted
	837, 838, 839, 840, 3589, 3590, -- Heavy Weave
	200, 201, 202, 203, 3597, 3598, -- Thick Cloth
	2612, 2613, 2614, 2615, 2616, 2617, -- Robes
}

I.cloth_mid = {
	2160, 2156, 2158, 2159, 3591, 3592, -- Padded
	2429, 2431, 2432, 2434, 3593, 3594, 3889, -- Russet
	2435, 2437, 2438, 2440, 3587, 3588, 3892, -- Embroidered
}

I.leather_starter = {
	1839, 1840, 1843, 1844, 1845, 1846, -- Rough / tanned bits
	2371, 2372, 2373, 2374, 2375, 2376, -- Battered leather
	2141, 2142, 2143, 2144, 2145, 2146, -- Cuirboulli
}

I.leather_mid = {
	2463, 2464, 2465, 2467, 2468, 2469, -- Studded
	2470, 2471, 2472, 2473, 2474, 2475, -- Reinforced leather
}

I.mail_starter = {
	2392, 2393, 2394, 2395, 2396, 2397, -- Light mail
	2148, 2149, 2150, 2151, 2152, 2153, -- Polished scale
	2417, 2418, 2419, 2420, 2421, 2422, 3891, -- Augmented chain
}

I.mail_mid = {
	2423, 2424, 2425, 2426, 2427, 2428, 3894, -- Brigandine
}

I.plate_mid = {
	8088, 8089, 8090, 8091, 8092, 8093, 8094, -- Platemail
}

I.shields = {
	17184, 17185, 17186, 17187, 17188, 17189, 17190, -- classic bucklers/heater progression
	2445, 2446, 17192, 1203, 1204,
}

I.weapons_starter = {
	1194, 2130, 2131, 2132, 2134, 2136, 2137, 2138, 2139,
	2207, 2208, 2209, 2494, 2495, 1196, 1197, 1198,
	4765, 4766, 4817, 4818, 5340, 5345, 5346, 5347,
}

I.weapons_mid = {
	15210, 15211, 15212, 15213, 15214, 15215, 15216, 15217,
	15218, 15219, 15220, 15221, 15222, 15223, 15224, 15225,
	15226, 15227, 15228, 15229, 15230, 15231, 15232, 15233,
}

-- Green catalog seeds already shipped in Upgrades.lua, split by rough band.
I.green_low = {
	14175, 14091, 14127, 14380, 3310, 6531, 6610, 14371, 4035, 7110, 6263, 2582,
	5770, 7058, 3309, 10048, 7048, 7050, 10288, 14113, 68747, 3645, 3315, 6586,
	3058, 7359, 14560, 9776, 6557, 15305, 15142, 15129, 4251, 9807, 4246, 6602,
}

I.green_mid = {
	14966, 14970, 14968, 14924, 14928, 14975, 14977, 14981, 14931, 14854, 14859,
	14840, 14915, 14895, 14900, 10384, 10203, 10209, 10133, 7937, 7936, 12428,
	7930, 36335, 10086, 15514, 15511, 6573, 3835, 3837, 8203, 10230, 10329, 10331,
	10076, 10084, 15665, 14802, 15577, 4079, 6411, 7928, 7926, 6599, 3656, 4064,
}

I.green_high = {
	4067, 15894, 3653, 3655, 7108, 14954, 15552, 15633, 9804, 7330, 9753, 14842,
	2021, 7536, 14947, 4444, 3719, 6604, 14179, 15559, 68743, 6542, 6575,
	49270, 49271, 49275, 799, 6523, 6524, 3890, 2472, 2143,
}

local function merge(...)
	local out = {}
	for i = 1, select("#", ...) do
		local list = select(i, ...)
		if type(list) == "table" then
			for j = 1, #list do
				out[#out + 1] = list[j]
			end
		end
	end
	return out
end

local function vendor(id, name, faction, zone, mapID, x, y, minLevel, maxLevel, items)
	return {
		id = id,
		name = name,
		faction = faction,
		zone = zone,
		mapID = mapID,
		x = x,
		y = y,
		minLevel = minLevel,
		maxLevel = maxLevel,
		items = items,
	}
end

--------------------------------------------------------------------
-- Packs: Chromie campaigns + modern 70-90 hubs through Midnight.
--------------------------------------------------------------------

Vendors.PACKS = {
	{
		key = "classic_cities",
		label = "Capital city gear (1-45)",
		chromieIds = { 5 },
		minLevel = 1,
		maxLevel = 45,
		vendors = {
			-- Alliance Stormwind
			vendor(1291, "Carla Granger", "Alliance", "Stormwind City", 84, 0.62, 0.68, 1, 20, merge(I.cloth_starter)),
			vendor(1314, "Duncan Cullen", "Alliance", "Stormwind City", 84, 0.53, 0.82, 10, 35, merge(I.cloth_mid, I.green_low)),
			vendor(1350, "Theresa Moulaine", "Alliance", "Stormwind City", 84, 0.53, 0.57, 1, 25, merge(I.cloth_starter, I.cloth_mid)),
			vendor(1295, "Lara Moore", "Alliance", "Stormwind City", 84, 0.62, 0.67, 1, 20, merge(I.leather_starter)),
			vendor(1320, "Seoman Griffith", "Alliance", "Stormwind City", 84, 0.72, 0.62, 15, 40, merge(I.leather_mid, I.green_low)),
			vendor(1294, "Aldric Moore", "Alliance", "Stormwind City", 84, 0.62, 0.67, 1, 25, merge(I.mail_starter)),
			vendor(1349, "Agustus Moulaine", "Alliance", "Stormwind City", 84, 0.54, 0.58, 10, 40, merge(I.mail_starter, I.mail_mid)),
			vendor(1341, "Wilhelm Strang", "Alliance", "Stormwind City", 84, 0.65, 0.48, 15, 45, merge(I.mail_mid, I.plate_mid)),
			vendor(53641, "Allison Potts", "Alliance", "Stormwind City", 84, 0.65, 0.48, 10, 45, merge(I.mail_starter, I.mail_mid, I.plate_mid, I.shields)),
			vendor(1323, "Osric Strang", "Alliance", "Stormwind City", 84, 0.74, 0.48, 15, 45, merge(I.plate_mid, I.shields)),
			vendor(1287, "Marda Weller", "Alliance", "Stormwind City", 84, 0.64, 0.69, 1, 30, merge(I.weapons_starter)),
			vendor(1289, "Gunther Weller", "Alliance", "Stormwind City", 84, 0.64, 0.69, 1, 35, merge(I.weapons_starter, I.weapons_mid)),
			vendor(1319, "Bryan Cross", "Alliance", "Stormwind City", 84, 0.64, 0.68, 5, 35, merge(I.shields)),
			-- Horde Orgrimmar
			vendor(3315, "Tor'phan", "Horde", "Orgrimmar", 85, 0.63, 0.50, 1, 45, merge(I.cloth_starter, I.cloth_mid, I.leather_starter, I.leather_mid)),
			vendor(3316, "Handor", "Horde", "Orgrimmar", 85, 0.60, 0.50, 1, 25, merge(I.cloth_starter, I.cloth_mid)),
			vendor(3321, "Morgum", "Horde", "Orgrimmar", 85, 0.60, 0.55, 1, 25, merge(I.leather_starter)),
			vendor(3319, "Sana", "Horde", "Orgrimmar", 85, 0.56, 0.73, 1, 30, merge(I.mail_starter)),
			vendor(3359, "Kiro", "Horde", "Orgrimmar", 85, 0.46, 0.41, 10, 40, merge(I.mail_mid, I.plate_mid)),
			vendor(3360, "Koru", "Horde", "Orgrimmar", 85, 0.40, 0.50, 1, 35, merge(I.weapons_starter, I.weapons_mid)),
			vendor(3349, "Ukranor", "Horde", "Orgrimmar", 85, 0.45, 0.50, 10, 40, merge(I.weapons_mid, I.shields)),
		},
	},
	{
		key = "cataclysm",
		label = "The Cataclysm",
		chromieIds = { 5 },
		minLevel = 1,
		maxLevel = 35,
		vendors = {
			-- Renovated old-world capitals are the main Cata Chromie shopping.
			vendor(1291, "Carla Granger", "Alliance", "Stormwind City", 84, 0.62, 0.68, 1, 20, merge(I.cloth_starter, I.green_low)),
			vendor(53641, "Allison Potts", "Alliance", "Stormwind City", 84, 0.65, 0.48, 10, 35, merge(I.mail_starter, I.mail_mid, I.plate_mid)),
			vendor(3315, "Tor'phan", "Horde", "Orgrimmar", 85, 0.63, 0.50, 1, 35, merge(I.cloth_starter, I.cloth_mid, I.leather_starter, I.green_low)),
			vendor(1289, "Gunther Weller", "Alliance", "Stormwind City", 84, 0.64, 0.69, 1, 35, merge(I.weapons_starter, I.green_low)),
			vendor(3360, "Koru", "Horde", "Orgrimmar", 85, 0.40, 0.50, 1, 35, merge(I.weapons_starter, I.green_low)),
		},
	},
	{
		key = "burning_crusade",
		label = "Burning Crusade / Outland",
		chromieIds = { 6 },
		minLevel = 10,
		maxLevel = 35,
		vendors = {
			vendor(19213, "Eiin", "Neutral", "Shattrath City", 111, 0.66, 0.68, 10, 35, merge(I.cloth_mid, I.green_low, I.green_mid)),
			vendor(19662, "Aaron Hollman", "Neutral", "Shattrath City", 111, 0.64, 0.71, 10, 35, merge(I.weapons_mid, I.green_mid)),
			vendor(19223, "Granny Smith", "Neutral", "Shattrath City", 111, 0.64, 0.68, 10, 30, merge(I.green_low)),
			vendor(19043, "Ahemen", "Neutral", "Shattrath City", 111, 0.56, 0.81, 10, 35, merge(I.leather_mid, I.green_mid)),
			vendor(3360, "Koru", "Horde", "Orgrimmar", 85, 0.40, 0.50, 10, 30, merge(I.weapons_starter, I.green_low)),
			vendor(1289, "Gunther Weller", "Alliance", "Stormwind City", 84, 0.64, 0.69, 10, 30, merge(I.weapons_starter, I.green_low)),
		},
	},
	{
		key = "wrath",
		label = "Wrath of the Lich King",
		chromieIds = { 7 },
		minLevel = 10,
		maxLevel = 40,
		vendors = {
			vendor(29491, "Karandonna", "Neutral", "Dalaran", 125, 0.44, 0.46, 10, 40, merge(I.cloth_mid, I.green_mid)),
			vendor(28951, "Breanni", "Neutral", "Dalaran", 125, 0.58, 0.39, 10, 35, merge(I.green_low)),
			vendor(28714, "Ildine Sorrowspear", "Neutral", "Dalaran", 125, 0.39, 0.41, 15, 40, merge(I.green_mid)),
			vendor(28989, "Aemara", "Neutral", "Dalaran", 125, 0.61, 0.51, 15, 40, merge(I.weapons_mid, I.green_mid)),
			vendor(29523, "Bragund Brightlink", "Neutral", "Dalaran", 125, 0.51, 0.72, 15, 40, merge(I.mail_mid, I.plate_mid, I.green_mid)),
			vendor(29495, "Norvin Alderman", "Neutral", "Dalaran", 125, 0.52, 0.55, 15, 40, merge(I.leather_mid, I.green_mid)),
		},
	},
	{
		key = "mop",
		label = "Mists of Pandaria",
		chromieIds = { 8 },
		minLevel = 10,
		maxLevel = 45,
		vendors = {
			vendor(64001, "Sage Lotusbloom", "Neutral", "Vale of Eternal Blossoms", 390, 0.63, 0.22, 15, 45, merge(I.green_mid, I.green_high)),
			vendor(59908, "Jaluu the Generous", "Neutral", "Vale of Eternal Blossoms", 390, 0.84, 0.62, 15, 45, merge(I.green_mid)),
			vendor(64595, "Rushi the Fox", "Neutral", "Townlong Steppes", 388, 0.49, 0.70, 20, 45, merge(I.green_mid, I.weapons_mid)),
			vendor(58414, "San Redscale", "Neutral", "Jade Forest", 371, 0.57, 0.44, 10, 35, merge(I.green_low, I.green_mid)),
			vendor(29491, "Karandonna", "Neutral", "Dalaran", 125, 0.44, 0.46, 10, 35, merge(I.cloth_mid, I.green_mid)),
		},
	},
	{
		key = "wod",
		label = "Warlords of Draenor",
		chromieIds = { 9 },
		minLevel = 10,
		maxLevel = 50,
		vendors = {
			vendor(85946, "Shadow-Sage Brakoss", "Alliance", "Stormshield", 622, 0.52, 0.61, 10, 50, merge(I.green_mid, I.green_high)),
			vendor(86037, "Ravenspeaker Skeega", "Horde", "Warspear", 624, 0.53, 0.60, 10, 50, merge(I.green_mid, I.green_high)),
			vendor(87393, "Scribe Chi-Yuan", "Alliance", "Stormshield", 622, 0.55, 0.55, 10, 45, merge(I.green_mid)),
			vendor(86065, "Private Tristan", "Alliance", "Stormshield", 622, 0.49, 0.61, 10, 45, merge(I.weapons_mid, I.green_mid)),
			vendor(86777, "Elder Surehide", "Horde", "Warspear", 624, 0.50, 0.61, 10, 45, merge(I.leather_mid, I.green_mid)),
		},
	},
	{
		key = "legion",
		label = "Legion",
		chromieIds = { 10 },
		minLevel = 10,
		maxLevel = 50,
		vendors = {
			vendor(112865, "Merchant Faleigh", "Neutral", "Dalaran", 627, 0.50, 0.46, 10, 50, merge(I.green_mid, I.green_high)),
			vendor(96979, "Arcanomancer Vridiel", "Neutral", "Dalaran", 627, 0.45, 0.29, 15, 50, merge(I.green_high)),
			vendor(93521, "Ranid Glowergold", "Neutral", "Dalaran", 627, 0.34, 0.29, 15, 50, merge(I.leather_mid, I.green_mid)),
			vendor(92489, "Mei Francis", "Neutral", "Dalaran", 627, 0.58, 0.42, 10, 45, merge(I.green_mid)),
			vendor(96782, "Lucan Malory", "Neutral", "Dalaran", 627, 0.59, 0.38, 15, 50, merge(I.weapons_mid, I.green_high)),
			vendor(97331, "Icks", "Neutral", "Dalaran", 627, 0.47, 0.28, 15, 50, merge(I.plate_mid, I.mail_mid, I.green_high)),
		},
	},
	{
		key = "bfa",
		label = "Battle for Azeroth",
		chromieIds = { 15 },
		minLevel = 10,
		maxLevel = 55,
		vendors = {
			vendor(142169, "Philbert \"Folksy\" Ashworth", "Alliance", "Boralus", 1161, 0.56, 0.47, 10, 55, merge(I.green_mid, I.green_high)),
			vendor(135808, "Provisioner Fray", "Alliance", "Boralus", 1161, 0.67, 0.24, 15, 55, merge(I.green_high)),
			vendor(132261, "Chaka the Scalper", "Horde", "Dazar'alor", 1165, 0.55, 0.55, 10, 55, merge(I.green_mid, I.green_high)),
			vendor(131287, "Natal'ha", "Horde", "Dazar'alor", 1165, 0.51, 0.41, 15, 55, merge(I.green_high)),
			vendor(148923, "Captain Zen'taga", "Horde", "Dazar'alor", 1165, 0.44, 0.94, 20, 55, merge(I.weapons_mid, I.green_high)),
			vendor(142691, "Tricky Nick", "Alliance", "Boralus", 1161, 0.56, 0.27, 15, 55, merge(I.weapons_mid, I.green_mid)),
		},
	},
	{
		key = "shadowlands",
		label = "Shadowlands",
		chromieIds = { 14 },
		minLevel = 10,
		maxLevel = 60,
		vendors = {
			vendor(156690, "Distributor Au'van", "Neutral", "Oribos", 1670, 0.48, 0.50, 10, 60, merge(I.green_mid, I.green_high)),
			vendor(156676, "Distributor Au'til", "Neutral", "Oribos", 1670, 0.47, 0.77, 10, 60, merge(I.green_high)),
			vendor(156689, "Distributor Au'van", "Neutral", "Oribos", 1670, 0.39, 0.40, 10, 55, merge(I.cloth_mid, I.green_mid)),
			vendor(164588, "Retainer Goro", "Neutral", "Oribos", 1670, 0.61, 0.72, 20, 60, merge(I.weapons_mid, I.green_high)),
			vendor(167762, "Dar Vattish", "Neutral", "Oribos", 1670, 0.34, 0.56, 20, 60, merge(I.green_high)),
		},
	},
	{
		key = "dragonflight",
		label = "Dragonflight",
		chromieIds = { 16 },
		minLevel = 10,
		maxLevel = 70,
		vendors = {
			vendor(193659, "Provisioner Thom", "Neutral", "Valdrakken", 2112, 0.48, 0.55, 10, 70, merge(I.green_mid, I.green_high)),
			vendor(195770, "Armorsmith Terisk", "Neutral", "Valdrakken", 2112, 0.36, 0.50, 60, 70, merge(I.plate_mid, I.mail_mid, I.green_high)),
			vendor(196729, "Clockwork Assistant", "Neutral", "Valdrakken", 2112, 0.39, 0.56, 60, 70, merge(I.green_high)),
			vendor(185556, "Erugosa", "Neutral", "Valdrakken", 2112, 0.47, 0.46, 60, 70, merge(I.green_high)),
			vendor(187783, "Pakak", "Neutral", "Valdrakken", 2112, 0.44, 0.61, 10, 70, merge(I.weapons_mid, I.green_mid)),
			vendor(193029, "Sorotis", "Neutral", "Valdrakken", 2112, 0.48, 0.49, 60, 70, merge(I.green_high)),
		},
	},
	{
		key = "war_within",
		label = "The War Within (70-80)",
		chromieIds = {},
		minLevel = 68,
		maxLevel = 80,
		vendors = {
			-- Renown / hub gear. Live merchant scan fills exact stock; seeds cover
			-- known greens until Crystal-priced rewards resolve on the client.
			vendor(223728, "Auditor Balwurz", "Neutral", "Dornogal", 2339, 0.39, 0.24, 70, 80, merge(I.green_high)),
			vendor(219217, "Velerd", "Neutral", "Dornogal", 2339, 0.55, 0.77, 70, 80, merge(I.green_high)),
			vendor(224106, "Waxmonger Squick", "Neutral", "The Ringing Deeps", 2214, 0.47, 0.33, 70, 80, merge(I.green_high)),
			vendor(221390, "Auralia Steelstrike", "Neutral", "Hallowfall", 2215, 0.42, 0.55, 70, 80, merge(I.green_high)),
			vendor(226214, "Lyrann", "Neutral", "Dornogal", 2339, 0.58, 0.56, 70, 80, merge(I.weapons_mid, I.green_high)),
			vendor(219226, "Osidion", "Neutral", "Dornogal", 2339, 0.57, 0.51, 70, 80, merge(I.green_high)),
		},
	},
	{
		key = "midnight",
		label = "Midnight (80-90)",
		chromieIds = {},
		minLevel = 78,
		maxLevel = 90,
		vendors = {
			-- Midnight hub vendors: grow from scrapes as NPCs stabilize. Live
			-- merchant scan remains authoritative while talking to any vendor.
			vendor(223728, "Auditor Balwurz", "Neutral", "Dornogal", 2339, 0.39, 0.24, 78, 85, merge(I.green_high)),
			vendor(219217, "Velerd", "Neutral", "Dornogal", 2339, 0.55, 0.77, 78, 85, merge(I.green_high)),
			vendor(193659, "Provisioner Thom", "Neutral", "Valdrakken", 2112, 0.48, 0.55, 78, 90, merge(I.green_high)),
			vendor(156690, "Distributor Au'van", "Neutral", "Oribos", 1670, 0.48, 0.50, 78, 90, merge(I.green_high)),
			vendor(53641, "Allison Potts", "Alliance", "Stormwind City", 84, 0.65, 0.48, 78, 90, merge(I.mail_mid, I.plate_mid, I.green_high)),
			vendor(3315, "Tor'phan", "Horde", "Orgrimmar", 85, 0.63, 0.50, 78, 90, merge(I.cloth_mid, I.leather_mid, I.green_high)),
		},
	},
}

local function PlayerFaction()
	local ok, faction = pcall(UnitFactionGroup, "player")
	if ok and type(faction) == "string" then
		return faction
	end
	return nil
end

local function FactionOk(vendor, faction)
	if not vendor.faction or vendor.faction == "Neutral" then
		return true
	end
	if not faction then
		return true
	end
	return vendor.faction == faction
end

local function LevelOverlap(minA, maxA, minB, maxB)
	minA = tonumber(minA) or 1
	maxA = tonumber(maxA) or 90
	minB = tonumber(minB) or 1
	maxB = tonumber(maxB) or 90
	return minA <= maxB and minB <= maxA
end

function Vendors:KeyFromChromieInfo(info)
	if not info then
		return nil
	end
	local id = tonumber(info.id)
	if id and self.CHROMIE_KEYS[id] then
		return self.CHROMIE_KEYS[id], id
	end
	local name = tostring(info.name or ""):lower()
	for index = 1, #NAME_ALIASES do
		local alias = NAME_ALIASES[index]
		if name:find(alias.pattern, 1, true) then
			return alias.key, id
		end
	end
	return nil, id
end

function Vendors:GetActiveChromie()
	if not C_ChromieTime or not C_ChromieTime.GetChromieTimeExpansionOptions then
		return nil
	end
	local ok, options = pcall(C_ChromieTime.GetChromieTimeExpansionOptions)
	if not ok or type(options) ~= "table" then
		return nil
	end
	for index = 1, #options do
		local info = options[index]
		if info and info.alreadyOn then
			local key, id = self:KeyFromChromieInfo(info)
			return {
				id = id or info.id,
				key = key,
				name = info.name,
				description = info.description,
			}
		end
	end
	return nil
end

function Vendors:GetPackByKey(key)
	if not key then
		return nil
	end
	for index = 1, #self.PACKS do
		local pack = self.PACKS[index]
		if pack.key == key then
			return pack
		end
	end
	return nil
end

function Vendors:GetRelevantPacks(level)
	level = tonumber(level) or IW:PlayerLevel() or 1
	local chromie = self:GetActiveChromie()
	local list = {}
	local function add(pack, reason)
		if not pack then
			return
		end
		for index = 1, #list do
			if list[index].pack == pack then
				return
			end
		end
		list[#list + 1] = { pack = pack, reason = reason, chromie = chromie }
	end

	if chromie and chromie.key then
		add(self:GetPackByKey(chromie.key), "chromie")
		if chromie.key == "cataclysm" then
			add(self:GetPackByKey("classic_cities"), "chromie")
		end
	end

	-- Capitals stay useful for Iron/Tin whites early, and as a fallback shop.
	if level <= 45 then
		add(self:GetPackByKey("classic_cities"), "level")
	end

	-- Modern band: War Within then Midnight when not on (or past) Chromie Time.
	if level >= 68 and level < 80 then
		add(self:GetPackByKey("war_within"), "level")
	end
	if level >= 78 then
		add(self:GetPackByKey("midnight"), "level")
		add(self:GetPackByKey("war_within"), "level")
	end

	-- Always include every pack whose level band overlaps, so a missing Chromie
	-- detection still yields a full 1-90 shopping list filtered by challenge.
	for index = 1, #self.PACKS do
		local pack = self.PACKS[index]
		if LevelOverlap(pack.minLevel, pack.maxLevel, level, level) then
			add(pack, chromie and chromie.key == pack.key and "chromie" or "level")
		end
	end

	return list, chromie
end

function Vendors:GetOpenMerchantNpcID()
	if not UnitExists or not UnitExists("npc") then
		return nil
	end
	local ok, guid = pcall(UnitGUID, "npc")
	if not ok or type(guid) ~= "string" then
		return nil
	end
	local npc = guid:match("Creature%-.-%-.-%-.-%-.-%-(%d+)")
		or guid:match("Vehicle%-.-%-.-%-.-%-.-%-(%d+)")
	return tonumber(npc)
end

function Vendors:FindVendorRecord(npcID)
	npcID = tonumber(npcID)
	if not npcID then
		return nil, nil
	end
	for index = 1, #self.PACKS do
		local pack = self.PACKS[index]
		for v = 1, #(pack.vendors or {}) do
			local vendor = pack.vendors[v]
			if tonumber(vendor.id) == npcID then
				return vendor, pack
			end
		end
	end
	return nil, nil
end

-- Vendors that stock an item ID, optionally filtered to the player's level band.
function Vendors:FindVendorsForItem(itemID, level)
	itemID = tonumber(itemID)
	if not itemID then
		return {}
	end
	level = tonumber(level) or IW:PlayerLevel()
	local hits = {}
	local faction
	do
		local ok, value = pcall(UnitFactionGroup, "player")
		if ok then
			faction = value
		end
	end
	for index = 1, #self.PACKS do
		local pack = self.PACKS[index]
		for v = 1, #(pack.vendors or {}) do
			local vendor = pack.vendors[v]
			local minLevel = tonumber(vendor.minLevel or pack.minLevel) or 1
			local maxLevel = tonumber(vendor.maxLevel or pack.maxLevel) or 90
			if level >= minLevel and level <= maxLevel
				and (not vendor.faction or vendor.faction == "Neutral" or vendor.faction == faction)
			then
				for i = 1, #(vendor.items or {}) do
					if tonumber(vendor.items[i]) == itemID then
						hits[#hits + 1] = {
							id = vendor.id,
							name = vendor.name,
							zone = vendor.zone,
							pack = pack.key or pack.name,
						}
						break
					end
				end
			end
		end
	end
	return hits
end

function Vendors:ScanOpenMerchant()
	local count = GetMerchantNumItems and GetMerchantNumItems() or 0
	if type(count) ~= "number" or count <= 0 then
		self.liveMerchant = nil
		return nil
	end
	local npcID = self:GetOpenMerchantNpcID()
	local vendor, pack = self:FindVendorRecord(npcID)
	local items = {}
	for index = 1, count do
		local link
		if GetMerchantItemLink then
			local ok, value = pcall(GetMerchantItemLink, index)
			if ok then
				link = value
			end
		end
		local itemID
		if GetMerchantItemID then
			local ok, value = pcall(GetMerchantItemID, index)
			if ok then
				itemID = tonumber(value)
			end
		end
		if not itemID and type(link) == "string" then
			itemID = tonumber(link:match("item:(%d+)"))
		end
		local price, stack = 0, 1
		if GetMerchantItemInfo then
			local ok, _, _, cost, quantity = pcall(GetMerchantItemInfo, index)
			if ok then
				price = tonumber(cost) or 0
				stack = tonumber(quantity) or 1
			end
		end
		if itemID then
			items[#items + 1] = {
				id = itemID,
				link = link,
				index = index,
				price = price,
				stack = stack,
			}
		end
	end
	self.liveMerchant = {
		npcID = npcID,
		vendor = vendor,
		pack = pack,
		name = vendor and vendor.name or (UnitName and UnitName("npc")) or "Vendor",
		zone = vendor and vendor.zone,
		items = items,
		scannedAt = IW:Now(),
	}
	return self.liveMerchant
end

function Vendors:ClearLiveMerchant()
	self.liveMerchant = nil
end

function Vendors:CountVendors()
	local n = 0
	for index = 1, #self.PACKS do
		n = n + #(self.PACKS[index].vendors or {})
	end
	return n
end

function Vendors:RequestItemData()
	if not C_Item or not C_Item.RequestLoadItemDataByID then
		return
	end
	local now = IW:Now()
	if self.requestedAt and now - self.requestedAt < 30 then
		return
	end
	self.requestedAt = now
	local seen = {}
	for index = 1, #self.PACKS do
		local pack = self.PACKS[index]
		for v = 1, #(pack.vendors or {}) do
			local vendor = pack.vendors[v]
			for i = 1, #(vendor.items or {}) do
				local id = tonumber(vendor.items[i])
				if id and not seen[id] then
					seen[id] = true
					pcall(C_Item.RequestLoadItemDataByID, id)
				end
			end
		end
	end
end

function Vendors:DescribeActive()
	local chromie = self:GetActiveChromie()
	if chromie and chromie.name then
		return chromie.name, chromie.key
	end
	local level = IW:PlayerLevel() or 1
	if level >= 78 then
		return "Midnight / War Within band", "midnight"
	end
	if level >= 68 then
		return "The War Within band", "war_within"
	end
	return "No Chromie Time", nil
end
