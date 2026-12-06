-- Ironward profiles.
-- Built-in presets mirror https://wowchallenges.com/ challenge rules. Custom
-- reads its values from IronwardCharDB.customRules; the built-ins expose the
-- same fields so the Rules tab can explain what each preset enforces.

local _, IW = ...

local Profiles = {}
IW.Profiles = Profiles
Profiles.list = {}
Profiles.byKey = {}

local function AddProfile(definition)
	definition.key = definition.key or definition.id
	definition.name = definition.name or definition.key
	definition.description = definition.description or ""
	definition.category = definition.category or "General"
	definition.maxQuality = tonumber(definition.maxQuality) or 1
	definition.banGems = definition.banGems and true or false
	definition.banEnchants = definition.banEnchants and true or false
	definition.requireGreenBy20 = definition.requireGreenBy20 and true or false
	definition.requireProfessionBy21 = definition.requireProfessionBy21 and true or false
	definition.allowProfessions = definition.allowProfessions and true or false
	definition.allowFood = definition.allowFood and true or false
	definition.allowPotions = definition.allowPotions and true or false
	definition.allowFlasks = definition.allowFlasks and true or false
	definition.allowGroups = definition.allowGroups and true or false
	definition.allowDungeons = definition.allowDungeons and true or false
	definition.allowRaids = definition.allowRaids and true or false
	definition.allowScenarios = definition.allowScenarios and true or false
	definition.allowPvP = definition.allowPvP and true or false
	definition.allowHealthstone = definition.allowHealthstone and true or false
	definition.teamHealthstone = definition.teamHealthstone and true or false
	definition.limitQuests = definition.limitQuests and true or false
	definition.noKills = definition.noKills and true or false
	definition.team = definition.team and true or false
	definition.custom = definition.custom and true or false
	-- Raid-target token for milestone chat lines (e.g. {skull}, {triangle}).
	definition.announceMarker = definition.announceMarker or "{skull}"
	Profiles.list[#Profiles.list + 1] = definition
	Profiles.byKey[definition.key] = definition
	return definition
end

-- Solo presets: no groups for help, no dungeons/raids/scenarios/delves,
-- no battlegrounds or arenas. War Mode itself is allowed by wowchallenges.
-- Team presets (Iron/Green/Blood Team) allow a 2-5 player party and dungeons;
-- one death ends the whole team on the site.

AddProfile({
	key = "greenman",
	logo = "LogoGreenman.tga",
	name = "Green Man",
	category = "Green Man",
	announceMarker = "{triangle}",
	description = "Solo green run. Green or lower, no gems/enchants, ≥1 green by 20. No groups, dungeons, raids, delves, BGs, professions, food buffs, or potions. Team variant: Green Team.",
	maxQuality = 2,
	banGems = true,
	banEnchants = true,
	requireGreenBy20 = true,
	allowProfessions = false,
	allowFood = false,
	allowPotions = false,
	allowFlasks = false,
	allowGroups = false,
	allowDungeons = false,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = false,
	allowHealthstone = false,
})

AddProfile({
	key = "greenteam",
	logo = "LogoGreenteam.tga",
	name = "Green Team",
	category = "Green Man",
	announceMarker = "{triangle}",
	description = "Party of 2-5 on wowchallenges Green Team rules. Green or lower, no enchants. Groups and dungeons OK; no raids, delves, BGs, professions, food buffs, or potions. Healthstones OK while a Warlock is in the party.",
	maxQuality = 2,
	banEnchants = true,
	team = true,
	teamHealthstone = true,
	allowProfessions = false,
	allowFood = false,
	allowPotions = false,
	allowFlasks = false,
	allowGroups = true,
	allowDungeons = true,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = false,
	allowHealthstone = false,
})

AddProfile({
	key = "ironman",
	logo = "LogoIronman.tga",
	name = "Iron Man",
	category = "Iron Man",
	announceMarker = "{skull}",
	description = "Solo white/grey run. No enchants, groups, dungeons, raids, delves, BGs, professions, food buffs, potions, or non-Warlock healthstones. Team variant: Iron Team.",
	maxQuality = 1,
	banEnchants = true,
	allowProfessions = false,
	allowFood = false,
	allowPotions = false,
	allowFlasks = false,
	allowGroups = false,
	allowDungeons = false,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = false,
	allowHealthstone = false,
})

AddProfile({
	key = "ironteam",
	logo = "LogoIronteam.tga",
	name = "Iron Team",
	category = "Iron Man",
	announceMarker = "{skull}",
	description = "Party of 2-5 on wowchallenges Iron Team rules. White/grey only, no enchants. Groups and dungeons OK; no raids, delves, BGs, professions, food buffs, or potions. Healthstones OK while a Warlock is in the party.",
	maxQuality = 1,
	banEnchants = true,
	team = true,
	teamHealthstone = true,
	allowProfessions = false,
	allowFood = false,
	allowPotions = false,
	allowFlasks = false,
	allowGroups = true,
	allowDungeons = true,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = false,
	allowHealthstone = false,
})

AddProfile({
	key = "pacifist",
	logo = "LogoPacifist.tga",
	name = "Pacifist",
	category = "Pacifist",
	announceMarker = "{diamond}",
	description = "White and grey gear only. No killing blows (wowchallenges allows up to 10 non-KB kills). Professions allowed. Solo only — no groups, dungeons, raids, delves, BGs, food buffs, or potions.",
	maxQuality = 1,
	banEnchants = true,
	noKills = true,
	allowProfessions = true,
	allowFood = false,
	allowPotions = false,
	allowFlasks = false,
	allowGroups = false,
	allowDungeons = false,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = false,
	allowHealthstone = false,
})

AddProfile({
	key = "tinman",
	logo = "LogoTinman.tga",
	name = "Tin Man",
	category = "Iron Man",
	announceMarker = "{moon}",
	description = "White and grey gear only. No enchants. Deaths, food buffs, healing/mana potions, and healthstones are allowed. No elixirs or flasks. Solo only — no groups, dungeons, raids, delves, BGs, or professions.",
	maxQuality = 1,
	banEnchants = true,
	allowProfessions = false,
	allowFood = true,
	allowPotions = true,
	allowFlasks = false,
	allowGroups = false,
	allowDungeons = false,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = false,
	allowHealthstone = true,
})

AddProfile({
	key = "workingman",
	logo = "LogoWorkingman.tga",
	name = "Working Man",
	category = "General",
	announceMarker = "{star}",
	description = "White and grey gear only (profession crafts still must stay white). All professions allowed — learn at least one by level 21. Solo only — no groups, dungeons, raids, delves, BGs, food buffs, or potions.",
	maxQuality = 1,
	banEnchants = true,
	requireProfessionBy21 = true,
	allowProfessions = true,
	allowFood = false,
	allowPotions = false,
	allowFlasks = false,
	allowGroups = false,
	allowDungeons = false,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = false,
	allowHealthstone = false,
})

AddProfile({
	key = "bloodthirsty",
	logo = "LogoBloodthirsty.tga",
	name = "Bloodthirsty",
	category = "General",
	announceMarker = "{cross}",
	description = "Solo kill-leveling. Green or lower, no enchants, minimal quests (wowchallenges allowlist). No groups, dungeons, raids, delves, BGs, professions, food buffs, or potions. Team variant: Blood Team (white gear).",
	maxQuality = 2,
	banEnchants = true,
	limitQuests = true,
	allowProfessions = false,
	allowFood = false,
	allowPotions = false,
	allowFlasks = false,
	allowGroups = false,
	allowDungeons = false,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = false,
	allowHealthstone = false,
})

AddProfile({
	key = "bloodteam",
	logo = "LogoBloodteam.tga",
	name = "Blood Team",
	category = "General",
	announceMarker = "{cross}",
	description = "Party of 2-5 on wowchallenges Blood Team rules. White/grey only (not green), no enchants, minimal quests. Groups and dungeons OK; no raids, delves, BGs, professions, food buffs, or potions. Healthstones OK while a Warlock is in the party.",
	maxQuality = 1,
	banEnchants = true,
	limitQuests = true,
	team = true,
	teamHealthstone = true,
	allowProfessions = false,
	allowFood = false,
	allowPotions = false,
	allowFlasks = false,
	allowGroups = true,
	allowDungeons = true,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = false,
	allowHealthstone = false,
})

AddProfile({
	key = "custom",
	name = "Custom",
	category = "General",
	announceMarker = "{square}",
	description = "Your own rule set. Edit the quality cap and the allowed activities in the Rules & Settings tab.",
	maxQuality = 2,
	custom = true,
	allowProfessions = true,
	allowFood = true,
	allowPotions = true,
	allowFlasks = true,
	allowGroups = true,
	allowDungeons = true,
	allowRaids = true,
	allowScenarios = true,
	allowPvP = true,
	allowHealthstone = true,
})

local aliases = {
	green = "greenman",
	green_man = "greenman",
	greenman = "greenman",
	greenteam = "greenteam",
	green_team = "greenteam",
	iron = "ironman",
	iron_man = "ironman",
	ironman = "ironman",
	ironteam = "ironteam",
	iron_team = "ironteam",
	pacifist = "pacifist",
	pac = "pacifist",
	tin = "tinman",
	tin_man = "tinman",
	tinman = "tinman",
	working = "workingman",
	working_man = "workingman",
	workingman = "workingman",
	blood = "bloodthirsty",
	bloodthirsty = "bloodthirsty",
	blood_thirsty = "bloodthirsty",
	bloodteam = "bloodteam",
	blood_team = "bloodteam",
	custom = "custom",
}

local function Normalize(text)
	return tostring(text or "")
		:lower()
		:gsub("^%s+", "")
		:gsub("%s+$", "")
		:gsub("[%s%-]+", "_")
end

function Profiles:Get(key)
	return self.byKey[key] or self.byKey.custom
end

function Profiles:Find(text)
	if not text then
		return nil
	end
	local normalized = Normalize(text)
	local key = aliases[normalized] or normalized:gsub("_", "")
	return self.byKey[key] or self.byKey[aliases[normalized]] or nil
end

function Profiles:All()
	return self.list
end

function Profiles:Names()
	local names = {}
	for _, profile in ipairs(self.list) do
		names[#names + 1] = profile.name
	end
	return table.concat(names, ", ")
end

function Profiles:CustomRules()
	return IW.charDB and IW.charDB.customRules or {}
end

function Profiles:SetCustomRule(field, value)
	if not IW.charDB then
		return
	end
	IW.charDB.customRules = IW.charDB.customRules or {}
	IW.charDB.customRules[field] = value
	if IW:CurrentProfile().custom and IW.Rules then
		IW.Rules:CheckAll()
	end
	if IW.UI then
		IW.UI:RefreshSettings()
		IW.UI:Refresh()
	end
end

function Profiles:Describe(profile)
	return profile and (profile.description or "") or ""
end
