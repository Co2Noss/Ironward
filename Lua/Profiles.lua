-- Ironward profiles.
-- Seven built-in challenge presets. Custom reads its rule values from
-- IronwardCharDB.customRules; the built-ins also expose those values to the UI
-- so the Rules tab can explain what each preset enforces.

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
	definition.allowProfessions = definition.allowProfessions and true or false
	definition.allowFood = definition.allowFood and true or false
	definition.allowPotions = definition.allowPotions and true or false
	definition.allowGroups = definition.allowGroups and true or false
	definition.allowDungeons = definition.allowDungeons and true or false
	definition.allowRaids = definition.allowRaids and true or false
	definition.allowScenarios = definition.allowScenarios and true or false
	definition.allowPvP = definition.allowPvP and true or false
	definition.allowHealthstone = definition.allowHealthstone and true or false
	definition.noKills = definition.noKills and true or false
	definition.custom = definition.custom and true or false
	Profiles.list[#Profiles.list + 1] = definition
	Profiles.byKey[definition.key] = definition
	return definition
end

AddProfile({
	key = "greenman",
	logo = "LogoGreenman.tga",
	name = "Green Man",
	category = "Green Man",
	description = "Green gear (Uncommon) or lower. No gems, sockets, or enchants. At least one green equipped before level 20.",
	maxQuality = 2,
	banGems = true,
	banEnchants = true,
	requireGreenBy20 = true,
	allowProfessions = false,
	allowFood = false,
	allowPotions = false,
	allowGroups = false,
	allowDungeons = false,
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
	description = "White and grey gear only. No groups, dungeons, raids, scenarios, PvP, food, potions, or professions.",
	maxQuality = 1,
	allowProfessions = false,
	allowFood = false,
	allowPotions = false,
	allowGroups = false,
	allowDungeons = false,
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
	description = "White and grey gear only. No killing blows, groups, dungeons, raids, scenarios, PvP, food, or potions.",
	maxQuality = 1,
	noKills = true,
	allowProfessions = true,
	allowFood = false,
	allowPotions = false,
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
	description = "White and grey gear only. No sockets, gems, or enchants. No groups, dungeons, raids, scenarios, PvP, or professions.",
	maxQuality = 1,
	banGems = true,
	banEnchants = true,
	allowProfessions = false,
	allowFood = false,
	allowPotions = false,
	allowGroups = false,
	allowDungeons = false,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = false,
	allowHealthstone = false,
})

AddProfile({
	key = "workingman",
	logo = "LogoWorkingman.tga",
	name = "Working Man",
	category = "General",
	description = "Green gear or lower with professions allowed. No groups, dungeons, raids, scenarios, or PvP.",
	maxQuality = 2,
	allowProfessions = true,
	allowFood = true,
	allowPotions = true,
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
	description = "Green gear or lower. PvP, groups, dungeons, and professions are allowed; raids and scenarios are not.",
	maxQuality = 2,
	allowProfessions = true,
	allowFood = true,
	allowPotions = true,
	allowGroups = true,
	allowDungeons = true,
	allowRaids = false,
	allowScenarios = false,
	allowPvP = true,
	allowHealthstone = true,
})

AddProfile({
	key = "custom",
	name = "Custom",
	category = "General",
	description = "Your own rule set. Edit the quality cap and the allowed activities in the Rules & Settings tab.",
	maxQuality = 2,
	custom = true,
	allowProfessions = true,
	allowFood = true,
	allowPotions = true,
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
	iron = "ironman",
	iron_man = "ironman",
	ironman = "ironman",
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
