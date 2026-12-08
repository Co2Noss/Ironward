-- Ironward achievements.
-- These are internal milestones, not Blizzard achievement IDs. Definitions are
-- shared by every character; earned records live in account-wide
-- IronwardDB.achievements and progress is measured on the logged-in character.

local _, IW = ...

local Achievements = {}
IW.Achievements = Achievements
Achievements.definitions = {}
Achievements.categories = { "All", "General", "Iron Man", "Green Man", "Survival", "Pacifist", "Legacy" }

local function Def(definition)
	definition.category = definition.category or "General"
	definition.points = definition.points or 10
	definition.description = definition.description or ""
	definition.progress = definition.progress or function()
		return 0, 1
	end
	Achievements.definitions[#Achievements.definitions + 1] = definition
	return definition
end

local function LevelProgress(maxLevel)
	return function()
		local level = IW.charDB and IW.charDB.stats and IW.charDB.stats.level or IW:PlayerLevel()
		return math.min(level, maxLevel), maxLevel
	end
end

Def({
	id = "first_steps_in_iron",
	name = "First Steps in Iron",
	category = "Iron Man",
	description = "Reach level 10 with zero rule violations.",
	points = 10,
	progress = LevelProgress(10),
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "ironman"
	end,
	check = function()
		local stats = IW.charDB.stats
		return IW.Achievements:ReachedWhileChallenging(10) and (stats.warnings or 0) == 0
	end,
})

Def({
	id = "touch_of_emerald",
	name = "Touch of Emerald",
	category = "Green Man",
	description = "Equip your first Uncommon green item before level 20 in Green Man.",
	points = 15,
	progress = function()
		local flags = IW.charDB and IW.charDB.flags
		return flags and flags.emeraldBefore20 and 1 or 0, 1
	end,
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "greenman"
	end,
	check = function()
		return IW.charDB.flags and IW.charDB.flags.emeraldBefore20 == true
	end,
})

Def({
	id = "minimalist_challenger",
	name = "Minimalist Challenger",
	category = "Green Man",
	description = "Reach level 40 in Green Man with 3 or fewer green items equipped.",
	points = 20,
	progress = LevelProgress(40),
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "greenman"
	end,
	check = function()
		-- Prefer the locked-run journey snapshot at/above 40 so later green
		-- swaps cannot rewrite history. Fall back to live count only when
		-- inventory quality is ready and no journey milestone exists yet.
		if not IW.Achievements:ReachedWhileChallenging(40) then
			return false
		end
		local journeyGreens = IW.JourneyGreensAtLevel and IW:JourneyGreensAtLevel(40)
		if journeyGreens ~= nil then
			return journeyGreens <= 3
		end
		if not IW.state or not IW.state.inventoryQualityReady then
			return false
		end
		return (IW.state.greenCount or 0) <= 3
	end,
})

Def({
	id = "true_iron_resolve",
	name = "True Iron Resolve",
	category = "Iron Man",
	description = "Reach level 50 with only white or grey gear and zero deaths.",
	points = 30,
	progress = LevelProgress(50),
	eligible = function()
		if not IW:IsProfileLocked() then
			return false
		end
		local profile = IW:ProfileKey()
		return profile == "ironman" or profile == "tinman"
	end,
	check = function()
		local stats = IW.charDB.stats
		return IW.Achievements:ReachedWhileChallenging(50) and (IW.state.illegalCount or 0) == 0 and (stats.deaths or 0) == 0
	end,
})

Def({
	id = "close_call",
	name = "Close Call",
	category = "Survival",
	description = "Survive a fight that triggers Blizzard's low-health warning without dying or using a potion or elixir.",
	points = 20,
	progress = function()
		local flags = IW.charDB.flags or {}
		if flags.closeCallSurvived and not IW.state.usedPotion then
			return 1, 1
		end
		return 0, 1
	end,
	eligible = function()
		return IW:IsProfileLocked()
	end,
	check = function()
		local flags = IW.charDB.flags or {}
		return flags.closeCallSurvived and not IW.state.usedPotion
	end,
})

Def({
	id = "untouched",
	name = "Untouched",
	category = "Survival",
	description = "Reach level 30 with 0 deaths and 0 rule warnings.",
	points = 25,
	progress = LevelProgress(30),
	eligible = function()
		return IW:IsProfileLocked()
	end,
	check = function()
		local stats = IW.charDB.stats
		return IW.Achievements:ReachedWhileChallenging(30) and (stats.deaths or 0) == 0 and (stats.warnings or 0) == 0
	end,
})

Def({
	id = "thrifty_survivor",
	name = "Thrifty Survivor",
	category = "General",
	description = "Equip a safe green upgrade found through the Auction House or a vendor.",
	points = 10,
	progress = function()
		local flags = IW.charDB and IW.charDB.flags
		return flags and flags.thrifty and 1 or 0, 1
	end,
	eligible = function()
		return IW:IsProfileLocked()
	end,
	check = function()
		return IW.charDB.flags and IW.charDB.flags.thrifty == true
	end,
})

Def({
	id = "ironclad",
	name = "Ironclad",
	category = "Iron Man",
	description = "Reach level 20 in Iron Man without warning or death.",
	points = 15,
	progress = LevelProgress(20),
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "ironman"
	end,
	check = function()
		local stats = IW.charDB.stats
		return IW.Achievements:ReachedWhileChallenging(20) and (stats.warnings or 0) == 0 and (stats.deaths or 0) == 0
	end,
})

Def({
	id = "green_thumb",
	name = "Green Thumb",
	category = "Green Man",
	description = "Equip five green items at once in Green Man.",
	points = 15,
	progress = function()
		return math.min(IW.state.greenCount or 0, 5), 5
	end,
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "greenman"
	end,
	check = function()
		return (IW.state.greenCount or 0) >= 5
	end,
})

Def({
	id = "clad_in_emerald",
	name = "Clad in Emerald",
	category = "Green Man",
	description = "Fill every gear slot with Uncommon items in Green Man (shirt and tabard excluded). Two-hand and ranged weapons waive the off-hand.",
	points = 25,
	progress = function()
		local needed = math.max(1, tonumber(IW.state.greenCoreNeeded) or 16)
		return math.min(tonumber(IW.state.greenCoreCount) or 0, needed), needed
	end,
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "greenman"
	end,
	check = function()
		local needed = tonumber(IW.state.greenCoreNeeded) or 0
		local filled = tonumber(IW.state.greenCoreCount) or 0
		return needed > 0 and filled >= needed
	end,
})

Def({
	id = "tin_soldier",
	name = "Tin Soldier",
	category = "Iron Man",
	description = "Reach level 30 in Tin Man with no illegal gear.",
	points = 20,
	progress = LevelProgress(30),
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "tinman"
	end,
	check = function()
		return IW.Achievements:ReachedWhileChallenging(30) and (IW.state.illegalCount or 0) == 0
	end,
})

Def({
	id = "pacifist_path",
	name = "Pacifist's Path",
	category = "Pacifist",
	description = "Reach level 30 in Pacifist without a killing blow.",
	points = 25,
	progress = LevelProgress(30),
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "pacifist"
	end,
	check = function()
		return IW.Achievements:ReachedWhileChallenging(30) and (IW.charDB.stats.kills or 0) == 0
	end,
})

Def({
	id = "working_stiff",
	name = "Working Stiff",
	category = "General",
	description = "Reach level 20 in Working Man with two professions learned.",
	points = 15,
	progress = function()
		return math.min(IW.state.professionCount or 0, 2), 2
	end,
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "workingman"
	end,
	check = function()
		return IW.Achievements:ReachedWhileChallenging(20) and (IW.state.professionCount or 0) >= 2
	end,
})

Def({
	id = "bloodthirsty_veteran",
	name = "Bloodthirsty Veteran",
	category = "General",
	description = "Score 100 killing blows in Bloodthirsty while staying under the soft quest cap.",
	points = 20,
	progress = function()
		local stats = IW.charDB and IW.charDB.stats
		return math.min(stats and stats.kills or 0, 100), 100
	end,
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "bloodthirsty"
	end,
	check = function()
		local stats = IW.charDB and IW.charDB.stats
		local kills = stats and tonumber(stats.kills) or 0
		local quests = stats and tonumber(stats.questTurnIns) or 0
		return kills >= 100 and quests < 5
	end,
})

Def({
	id = "custom_path",
	name = "Custom Path",
	category = "General",
	description = "Reach level 10 with a custom rule set.",
	points = 10,
	progress = LevelProgress(10),
	eligible = function()
		return IW:IsProfileLocked() and IW:ProfileKey() == "custom"
	end,
	check = function()
		return IW.Achievements:ReachedWhileChallenging(10)
	end,
})

-- General level milestones that are not tied to a single ruleset. They sit
-- alongside the per-ruleset ladders below.
Def({
	id = "tempered_at_sixty",
	name = "Tempered at Sixty",
	category = "Legacy",
	description = "Reach level 60 on any challenge profile.",
	points = 35,
	progress = LevelProgress(60),
	eligible = function()
		return IW:IsProfileLocked()
	end,
	check = function()
		return IW.Achievements:ReachedWhileChallenging(60)
	end,
})

Def({
	id = "seventy_strong",
	name = "Seventy Strong",
	category = "Legacy",
	description = "Reach level 70 on any challenge profile.",
	points = 40,
	progress = LevelProgress(70),
	eligible = function()
		return IW:IsProfileLocked()
	end,
	check = function()
		return IW.Achievements:ReachedWhileChallenging(70)
	end,
})

Def({
	id = "eighty_unbroken",
	name = "Eighty Unbroken",
	category = "Legacy",
	description = "Reach level 80 on any challenge profile.",
	points = 45,
	progress = LevelProgress(80),
	eligible = function()
		return IW:IsProfileLocked()
	end,
	check = function()
		return IW.Achievements:ReachedWhileChallenging(80)
	end,
})

Def({
	id = "ironward_legend",
	name = "Ironward Legend",
	category = "Legacy",
	description = "Reach level 90, the current level cap, on any challenge profile.",
	points = 60,
	progress = LevelProgress(90),
	eligible = function()
		return IW:IsProfileLocked()
	end,
	check = function()
		return IW.Achievements:ReachedWhileChallenging(90)
	end,
})

-- Every ruleset carries its own 10-90 ladder. The definitions are shared,
-- but the profile gate is evaluated against the character currently logged
-- in, so characters on different rulesets feed different ladders into the same
-- account-wide list.
local LEVEL_TIERS = {
	{ level = 10, points = 5 },
	{ level = 20, points = 10 },
	{ level = 30, points = 15 },
	{ level = 40, points = 20 },
	{ level = 50, points = 25 },
	{ level = 60, points = 35 },
	{ level = 70, points = 40 },
	{ level = 80, points = 45 },
	{ level = 90, points = 60 },
}

for _, profile in ipairs(IW.Profiles:All()) do
	-- Custom has no fixed ladder; solo and team wowchallenges presets do.
	if not profile.custom then
		for tierIndex, tier in ipairs(LEVEL_TIERS) do
			local profileKey = profile.key
			local profileName = profile.name
			local level = tier.level
			local tierPosition = tierIndex
			Def({
				id = "ladder_" .. profileKey .. "_" .. level,
				name = profileName .. ": Level " .. level,
				category = profile.category,
				description = "Reach level " .. level .. " on a " .. profileName .. " character.",
				points = tier.points,
				progress = function()
					-- The bar follows the ladder's credited tiers, not raw level, so
					-- it can never read 90/90 while the tier is unearned.
					local credit = IW.charDB and IW.charDB.ladderTiers and IW.charDB.ladderTiers[profileKey]
					local done = 0
					for index = 1, tierPosition do
						if credit and credit[LEVEL_TIERS[index].level] then
							done = done + 1
						end
					end
					return done, tierPosition
				end,
				eligible = function()
					return IW:IsProfileLocked() and IW:ProfileKey() == profileKey
				end,
				check = function()
					local credit = IW.charDB and IW.charDB.ladderTiers and IW.charDB.ladderTiers[profileKey]
					-- A tier only counts when it was actually crossed while this
					-- ruleset was active, so switching cannot backfill the ladder.
					return credit ~= nil and credit[level] == true
				end,
			})
		end
	end
end

-- Ladder bookkeeping is per character: ladderTiers records the 10-90 tiers
-- actually crossed while each ruleset was active, and ladderLastLevel is the
-- last character level seen so a missed level-up can be credited once.
function Achievements:CreditedTiers(level)
	local tiers = {}
	level = tonumber(level) or 0
	for _, tier in ipairs(LEVEL_TIERS) do
		if tier.level <= level then
			tiers[tier.level] = true
		end
	end
	return tiers
end

function Achievements:EnsureLadderState()
	local charDB = IW.charDB
	if not charDB then
		return
	end
	if type(charDB.ladderTiers) ~= "table" then
		charDB.ladderTiers = {}
	end
	if type(charDB.ladderStart) ~= "table" then
		charDB.ladderStart = {}
	end
	if type(charDB.ladderLastLevel) ~= "number" then
		charDB.ladderLastLevel = IW:PlayerLevel()
	end
end

function Achievements:StartLadder(profileKey, reset)
	local charDB = IW.charDB
	if not profileKey or not charDB then
		return
	end
	self:EnsureLadderState()
	local level = IW:PlayerLevel()
	-- reset=true on a fresh challenge lock clears provisional unlocked state.
	-- SyncLadderCredit then grants tiers when the character is currently legal.
	if reset or not charDB.ladderTiers[profileKey] then
		charDB.ladderTiers[profileKey] = {}
	end
	if reset or not charDB.ladderStart[profileKey] then
		charDB.ladderStart[profileKey] = level
	end
	if reset then
		charDB.ladderLastLevel = level
	end
end

-- When a challenge is locked and gear is currently legal, credit every ladder
-- tier at or below the character's level. Lets a clean Iron Team lock at 80 earn
-- the ladder without forcing them to re-level; illegal gear still starts empty.
function Achievements:SyncLadderCredit()
	if not IW:IsProfileLocked() or not IW.charDB then
		return false
	end
	if IW.Rules and IW.Rules.ScanGear then
		IW.Rules:ScanGear()
	end
	if (IW.state.illegalCount or 0) > 0 then
		return false
	end
	self:EnsureLadderState()
	local profile = IW:ProfileKey()
	local level = IW:PlayerLevel() or 0
	IW.charDB.ladderTiers[profile] = self:CreditedTiers(level)
	IW.charDB.ladderStart[profile] = 1
	if type(IW.charDB.ladderLastLevel) ~= "number" or IW.charDB.ladderLastLevel < level then
		IW.charDB.ladderLastLevel = level
	end
	return true
end

-- True when this character crossed `level` while a challenge was locked in,
-- or when SyncLadderCredit backfilled that tier for a clean mid-level lock.
function Achievements:ReachedWhileChallenging(level)
	if not IW:IsProfileLocked() or not IW.charDB then
		return false
	end
	level = tonumber(level) or 0
	local profile = IW:ProfileKey()
	local credit = IW.charDB.ladderTiers and IW.charDB.ladderTiers[profile]
	if credit and credit[level] == true then
		return true
	end
	local start = IW.charDB.ladderStart and tonumber(IW.charDB.ladderStart[profile])
	local current = tonumber(IW.charDB.stats and IW.charDB.stats.level) or IW:PlayerLevel() or 0
	return type(start) == "number" and start < level and current >= level
end

function Achievements:RecordLevel(level)
	local charDB = IW.charDB
	-- No challenge lock = spectator character. Do not credit ladder tiers.
	if not charDB or not IW:IsProfileLocked() then
		if charDB then
			self:EnsureLadderState()
			level = tonumber(level) or IW:PlayerLevel()
			if type(charDB.ladderLastLevel) ~= "number" or level > charDB.ladderLastLevel then
				charDB.ladderLastLevel = level
			end
		end
		return
	end
	self:EnsureLadderState()
	level = tonumber(level) or IW:PlayerLevel()
	local profile = charDB.profile or "ironman"
	local credit = charDB.ladderTiers[profile] or {}
	charDB.ladderTiers[profile] = credit
	local previous = tonumber(charDB.ladderLastLevel) or (level - 1)
	for _, tier in ipairs(LEVEL_TIERS) do
		if tier.level > previous and tier.level <= level then
			credit[tier.level] = true
		end
	end
	if level > previous then
		charDB.ladderLastLevel = level
	end
end

-- Drop provisional ladder credit and achievements granted before a challenge
-- was locked (e.g. logging a level-90 main with the default Iron Man profile).
function Achievements:RepairUnlockedCharacter()
	if not IW.db or not IW.charDB or IW:IsProfileLocked() then
		return
	end
	self:EnsureLadderState()
	local profile = IW.charDB.profile or "ironman"
	IW.charDB.ladderTiers[profile] = nil
	IW.charDB.ladderStart[profile] = nil
	local me = (UnitName and UnitName("player")) or nil
	local realm = (GetRealmName and GetRealmName()) or nil
	if not me or not IW.db.achievements then
		return
	end
	local openLevel = {
		tempered_at_sixty = true,
		seventy_strong = true,
		eighty_unbroken = true,
		ironward_legend = true,
		untouched = true,
	}
	for id, record in pairs(IW.db.achievements) do
		if type(record) == "table"
			and record.character == me
			and (not record.realm or not realm or record.realm == realm)
		then
			local ladder = type(id) == "string" and id:match("^ladder_")
			if ladder or openLevel[id] or record.profile == profile then
				IW.db.achievements[id] = nil
			end
		end
	end
end

function Achievements:Migrate()
	if not IW.db or not IW.charDB then
		return
	end
	IW.db.achievements = IW.db.achievements or {}
	if type(IW.charDB.achievements) == "table" then
		for id, record in pairs(IW.charDB.achievements) do
			if IW.db.achievements[id] == nil then
				IW.db.achievements[id] = record
			end
		end
		IW.charDB.achievements = nil
	end
	self:EnsureLadderState()
	-- Unlocked / "decide later" characters must not receive ladder backfill.
	if not IW:IsProfileLocked() then
		self:RepairUnlockedCharacter()
		return
	end
	local profile = IW.charDB.profile or "ironman"
	if not IW.charDB.ladderTiers[profile] then
		-- Existing locked challenge characters keep credit for tiers already
		-- reached. Fresh locks use StartLadder then SyncLadderCredit instead.
		IW.charDB.ladderTiers[profile] = self:CreditedTiers(IW:PlayerLevel())
	end
	if not IW.charDB.ladderStart[profile] then
		IW.charDB.ladderStart[profile] = 1
	end
	-- Repair clean mid-level locks stranded by the 1.2.5 empty-ladder reset.
	self:SyncLadderCredit()
end

function Achievements:Get(id)
	for _, definition in ipairs(self.definitions) do
		if definition.id == id then
			return definition
		end
	end
	return nil
end

-- Named achievements ship Media\Achievements\{id}.tga. Ladder tiers reuse the
-- ruleset badge until they get their own art.
local NAMED_ICONS = {
	first_steps_in_iron = true,
	ironclad = true,
	true_iron_resolve = true,
	touch_of_emerald = true,
	green_thumb = true,
	clad_in_emerald = true,
	minimalist_challenger = true,
	tin_soldier = true,
	pacifist_path = true,
	working_stiff = true,
	bloodthirsty_veteran = true,
	custom_path = true,
	close_call = true,
	untouched = true,
	thrifty_survivor = true,
	tempered_at_sixty = true,
	seventy_strong = true,
	eighty_unbroken = true,
	ironward_legend = true,
}

function Achievements:Texture(definition)
	if type(definition) == "string" then
		definition = self:Get(definition)
	end
	if not definition then
		return "Interface\\Icons\\INV_Misc_Trophy_Argent"
	end
	if definition.icon then
		return definition.icon
	end
	local id = definition.id or ""
	if NAMED_ICONS[id] then
		-- TGA keeps alpha reliable in the client; PNG plates sometimes drew white.
		return IW.media .. "Achievements\\" .. id .. ".tga"
	end
	local profileKey = id:match("^ladder_([%w]+)_%d+$")
	if profileKey and IW.Profiles then
		local profile = IW.Profiles:Get(profileKey)
		if profile and profile.logo then
			return IW.media .. "Logos\\" .. profile.logo
		end
		if profile and profile.custom then
			return IW.media .. "IronwardLogo.tga"
		end
	end
	return "Interface\\Icons\\INV_Misc_Trophy_Argent"
end

function Achievements:All()
	return self.definitions
end

function Achievements:IsEarned(id)
	return IW.db and IW.db.achievements and IW.db.achievements[id] ~= nil
end

function Achievements:GetProgress(id)
	local definition = self:Get(id)
	if not definition then
		return 0, 1, false, nil
	end
	local function ReadProgress()
		if type(definition.progress) ~= "function" then
			return 0, 1
		end
		local ok, current, max = pcall(definition.progress, IW)
		if not ok then
			return 0, 1
		end
		return math.max(0, tonumber(current) or 0), math.max(1, tonumber(max) or 1)
	end
	if self:IsEarned(id) then
		local _, max = ReadProgress()
		return max, max, true, IW.db.achievements[id]
	end
	local current, max = ReadProgress()
	if current > max then
		current = max
	end
	if definition.eligible then
		local okEligible, eligible = pcall(definition.eligible, IW)
		if okEligible and not eligible then
			-- A ruleset-specific achievement shows no progress on another ruleset.
			return 0, max, false, nil
		end
	end
	return current, max, false, nil
end

function Achievements:Unlock(definition)
	if not definition or self:IsEarned(definition.id) or not IW.db then
		return false
	end
	IW.db.achievements = IW.db.achievements or {}
	IW.db.achievements[definition.id] = {
		at = IW:Now(),
		date = (date and date("%Y-%m-%d %H:%M")) or "Unknown",
		name = definition.name,
		category = definition.category,
		points = definition.points,
		character = (UnitName and UnitName("player")) or "Unknown",
		realm = (GetRealmName and GetRealmName()) or nil,
		profile = IW:ProfileKey(),
	}
	IW:AddLog("green", "Achievement earned: " .. definition.name, definition.description)
	IW:NotifyAchievement(definition)
	-- Update() refreshes the list once after batching every unlock.
	return true
end

-- One-time cleanup: Minimalist Challenger awarded during the login quality race
-- (greenCount briefly 0). Clears only this character's false stamp when a live
-- scan shows more than 3 greens. Not a general revoke path.
function Achievements:RepairFalseMinimalist()
	if not IW.db or not IW.charDB or not IW:IsProfileLocked() then
		return false
	end
	IW.charDB.flags = IW.charDB.flags or {}
	if IW.charDB.flags.repairedMinimalistRace then
		return false
	end
	if not IW.state or not IW.state.inventoryQualityReady then
		return false
	end
	if (IW.state.greenCount or 0) <= 3 then
		return false
	end
	local record = IW.db.achievements and IW.db.achievements.minimalist_challenger
	if type(record) ~= "table" then
		IW.charDB.flags.repairedMinimalistRace = true
		return false
	end
	local me = (UnitName and UnitName("player")) or nil
	local realm = (GetRealmName and GetRealmName()) or nil
	if record.character and me and record.character ~= me then
		return false
	end
	if record.realm and realm and record.realm ~= realm then
		return false
	end
	IW.db.achievements.minimalist_challenger = nil
	IW.charDB.flags.repairedMinimalistRace = true
	IW:AddLog("yellow", "Achievement corrected: Minimalist Challenger",
		"Removed a false unlock from a login gear-quality race. You have more than 3 greens equipped.")
	return true
end

function Achievements:Update()
	if self.updating or not IW.charDB or not IW.db then
		return
	end
	-- No awards until this character locks a challenge. Logging a high-level
	-- non-challenge alt must not dump the ladder into account achievements.
	if not IW:IsProfileLocked() then
		return
	end
	self.updating = true
	local changed = false
	for _, definition in ipairs(self.definitions) do
		if not self:IsEarned(definition.id) then
			local current, max = definition.progress(IW)
			current = math.max(0, tonumber(current) or 0)
			max = math.max(1, tonumber(max) or 1)
			if current > max then
				current = max
			end
			local eligible = not definition.eligible or definition.eligible(IW)
			-- The check is authoritative: ladder bars count credited tiers, which
			-- can legitimately be below a full bar when lower tiers were reached
			-- on another ruleset.
			local complete
			if definition.check then
				complete = definition.check(IW) == true
			else
				complete = current >= max
			end
			if eligible and complete then
				if self:Unlock(definition) then
					changed = true
				end
			end
		end
	end
	self.updating = false
	if changed and IW.UI and IW.UI.Refresh then
		-- Refresh() only redraws the tab that is open, so a hidden hub does
		-- not build the achievement list just because a tier unlocked.
		IW.UI:Refresh()
	end
end

function Achievements:Reset()
	if not IW.db then
		return
	end
	IW.db.achievements = {}
	if IW.UI and IW.UI.RefreshAchievements then
		IW.UI:RefreshAchievements()
	end
end

function Achievements:Rescan()
	if not IW.charDB then
		return
	end
	IW:RefreshStats()
	if IW.Rules and IW.Rules.ScanGear then
		IW.Rules:ScanGear()
	end
	self:SyncLadderCredit()
	self:Update()
	if IW.UI and IW.UI.RefreshAchievements then
		IW.UI:RefreshAchievements()
	end
end

function Achievements:CountEarned()
	local count = 0
	for _, definition in ipairs(self.definitions) do
		if self:IsEarned(definition.id) then
			count = count + 1
		end
	end
	return count
end

function Achievements:Filter(category, earnedFilter)
	local list = {}
	for _, definition in ipairs(self.definitions) do
		local earned = self:IsEarned(definition.id)
		local categoryMatch = not category or category == "All" or category == definition.category
		local earnedMatch = not earnedFilter or earnedFilter == "all"
			or (earnedFilter == "earned" and earned)
			or (earnedFilter == "unearned" and not earned)
		if categoryMatch and earnedMatch then
			list[#list + 1] = definition
		end
	end
	return list
end
