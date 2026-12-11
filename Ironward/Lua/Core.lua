-- Ironward
-- A native World of Warcraft challenge guard for modern Retail.
--
-- Core owns saved variables, the event bus, the active warning list, the
-- violation log, shared helpers, and slash commands. It does not build widgets
-- or define a challenge's rules; those live in UI.lua and Profiles.lua.

local addonName, IW = ...
if type(IW) ~= "table" then
	IW = {}
end
_G.Ironward = IW

IW.name = "Ironward"
IW.version = "1.2.7"
IW.media = "Interface\\AddOns\\" .. tostring(addonName) .. "\\Media\\"
-- Community leaderboards that inspired this addon. Not a sponsor or affiliate.
IW.WOWCHALLENGES_URL = "https://wowchallenges.com/"
IW.modules = {}
IW.handlers = {}
IW.warnings = {}
IW.priceCache = {}
IW.initialized = false

-- Account-wide preferences. Character progress is deliberately separate.
IW.DB_DEFAULTS = {
	settings = {
		alertSound = true,
		banner = true,
		chatAlerts = false,
		theme = "ironward",
		auctionator = true,
		showMinimap = true,
		showHud = true,
		hudScale = 1,
		hudLocked = false,
		minimapAngle = 215,
	},
	mainPoint = { "CENTER", "CENTER", 0, 0 },
	seenWelcome = false,
	changelogSeen = "",
	achievements = {},
	characters = {},
}

-- Per-character state. The mini-HUD position is intentionally per character.
-- profileLocked is omitted here on purpose: nil means "needs migrate / pick".
-- Initialize sets it from history or the launch picker locks it on confirm.
IW.CHAR_DEFAULTS = {
	profile = "ironman",
	log = {},
	journey = {},
	journeyZone = "",
	journeyStarted = false,
	wishlist = {},
	history = {},
	flags = {},
	customRules = {
		maxQuality = 2,
		banGems = false,
		banEnchants = false,
		requireGreenBy20 = false,
		requireProfessionBy21 = false,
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
		limitQuests = false,
		noKills = false,
	},
	stats = {
		level = 1,
		deaths = 0,
		kills = 0,
		pvpKills = 0,
		questTurnIns = 0,
		warnings = 0,
		playedTotal = 0,
		playedLevel = 0,
	},
	hudPoint = { "TOP", "TOP", 0, -160 },
}

IW.state = {
	level = 1,
	scanned = false,
	greenCount = 0,
	greenCoreCount = 0,
	greenCoreNeeded = 0,
	allowedCount = 0,
	illegalCount = 0,
	weakestSlot = nil,
	itemLevels = {},
	closeCall = false,
	closeCallSurvived = false,
	usedPotion = false,
	professionCount = 0,
}

local function CopyTable(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, inner in pairs(value) do
		copy[key] = CopyTable(inner)
	end
	return copy
end

local function ApplyDefaults(target, defaults)
	for key, value in pairs(defaults) do
		if type(value) == "table" then
			if type(target[key]) ~= "table" then
				target[key] = {}
			end
			ApplyDefaults(target[key], value)
		elseif target[key] == nil then
			target[key] = CopyTable(value)
		end
	end
end

local function Trim(text)
	return (tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

function IW:RegisterModule(starter)
	if type(starter) == "function" then
		self.modules[#self.modules + 1] = starter
	end
end

-- Event bus. Events are registered only once; handlers can be added by any
-- module before or after initialization.
IW.eventFrame = CreateFrame("Frame")
IW.eventFrame:SetScript("OnEvent", function(_, event, ...)
	local handlers = IW.handlers[event]
	if not handlers then
		return
	end
	for index = 1, #handlers do
		local ok, err = pcall(handlers[index], event, ...)
		if not ok then
			IW:ReportError(err, "event " .. tostring(event))
		end
	end
end)

function IW:Watch(event)
	if not event then
		return
	end
	self.watched = self.watched or {}
	if self.watched[event] then
		return
	end
	self.watched[event] = true
	pcall(self.eventFrame.RegisterEvent, self.eventFrame, event)
end

function IW:On(event, handler)
	if type(handler) ~= "function" then
		return
	end
	self.handlers[event] = self.handlers[event] or {}
	local list = self.handlers[event]
	list[#list + 1] = handler
	self:Watch(event)
end

-- Midnight can pass secret values to addons. Never concatenate an opaque
-- value; readable strings and numbers are the only safe text inputs.
function IW:Text(value)
	if value == nil then
		return nil
	end
	if issecretvalue and issecretvalue(value) then
		return nil
	end
	local kind = type(value)
	if kind == "string" then
		return value
	end
	if kind == "number" then
		return tostring(value)
	end
	return nil
end

function IW:Number(value)
	if value == nil then
		return nil
	end
	if issecretvalue and issecretvalue(value) then
		return nil
	end
	local kind = type(value)
	if kind == "number" then
		return value
	elseif kind == "string" then
		return tonumber(value)
	end
	return nil
end

function IW:Debug(message)
	if not self.debug then
		return
	end
	self:Print("|cff8f9f8f" .. tostring(message) .. "|r")
end

-- Feed failures to the client error handler so BugGrabber / Bugsack (or the
-- stock Lua error frame) can catch them. Do not Print errors to chat.
function IW:ReportError(err, context)
	local message = tostring(err or "unknown error")
	if context and context ~= "" then
		message = "Ironward [" .. tostring(context) .. "]: " .. message
	else
		message = "Ironward: " .. message
	end
	if CallErrorHandler then
		pcall(CallErrorHandler, message)
		return
	end
	local handler = geterrorhandler and geterrorhandler()
	if type(handler) == "function" then
		pcall(handler, message)
	end
end

function IW:Print(message)
	if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
		DEFAULT_CHAT_FRAME:AddMessage("|cff4dff9aIronward|r: " .. tostring(message))
	end
end

function IW:CopyWowChallengesLink()
	local url = self.WOWCHALLENGES_URL or "https://wowchallenges.com/"
	-- CopyToClipboard is ADDON_ACTION_FORBIDDEN for addons. Show a select box
	-- instead so the player can Ctrl+C from a hardware-event UI.
	if self.UI and self.UI.ShowWowChallengesLink then
		self.UI:ShowWowChallengesLink(url)
		return true
	end
	self:Print("Register your challenge at " .. url .. " (level 10+). Not a sponsor — that community is why Ironward exists.")
	return false
end

-- One soft nudge per character when they first reach the leaderboard level.
function IW:MaybeNudgeWowChallenges(level)
	level = tonumber(level) or self:PlayerLevel()
	if level < 10 or not self.charDB then
		return
	end
	self.charDB.flags = self.charDB.flags or {}
	if self.charDB.flags.wowchallengesNudge then
		return
	end
	self.charDB.flags.wowchallengesNudge = true
	local url = self.WOWCHALLENGES_URL or "https://wowchallenges.com/"
	if self.UI and self.UI.ShowBanner then
		self.UI:ShowBanner("Level 10 — register on wowchallenges.com for the community leaderboard.", "yellow")
	end
	-- Keep chat quiet unless they opted in; Overview / banner carry the nudge.
	if self.db and self.db.settings and self.db.settings.chatAlerts then
		self:Print("Ready for the leaderboard? Sign up at " .. url .. " (not a sponsor — that site is why Ironward exists).")
	end
end

function IW:After(seconds, func)
	if C_Timer and C_Timer.After then
		C_Timer.After(seconds, func)
	else
		func()
	end
end

function IW:Ticker(seconds, func)
	if C_Timer and C_Timer.NewTicker then
		return C_Timer.NewTicker(seconds, func)
	end
	return nil
end

function IW:Safe(label, func)
	local ok, err = pcall(func)
	if not ok then
		self:ReportError(err, label)
	end
	return ok
end

function IW:PlayerClass()
	local ok, _, classFile = pcall(UnitClass, "player")
	if ok and type(classFile) == "string" then
		return classFile
	end
	return "UNKNOWN"
end

function IW:PlayerClassName()
	if UnitClass then
		local ok, className = pcall(UnitClass, "player")
		if ok and type(className) == "string" and className ~= "" then
			return className
		end
	end
	return self:PlayerClass()
end

-- Active talent specialization (Retail). Returns localized name + index/id.
function IW:PlayerSpec()
	local index
	if C_SpecializationInfo and C_SpecializationInfo.GetSpecialization then
		local ok, value = pcall(C_SpecializationInfo.GetSpecialization)
		if ok then
			index = tonumber(value)
		end
	end
	if not index and GetSpecialization then
		local ok, value = pcall(GetSpecialization)
		if ok then
			index = tonumber(value)
		end
	end
	if not index or index < 1 then
		return nil
	end
	local id, name, role
	local function applySpecInfo(a, b, c, d, e)
		if type(a) == "table" then
			id = a.id or a.ID or a.specID
			name = a.name or a.Name
			role = a.role or a.Role
			return
		end
		id, name, role = a, b, e or c
	end
	if C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo then
		local ok, a, b, c, d, e = pcall(C_SpecializationInfo.GetSpecializationInfo, index)
		if ok then
			applySpecInfo(a, b, c, d, e)
		end
	end
	if (not name or name == "") and GetSpecializationInfo then
		local ok, a, b, c, d, e = pcall(GetSpecializationInfo, index)
		if ok then
			applySpecInfo(a, b, c, d, e)
		end
	end
	name = self:Text(name)
	if not name or name == "" then
		return nil
	end
	return {
		index = index,
		id = tonumber(id),
		name = name,
		role = self:Text(role),
	}
end

function IW:PlayerLevel()
	local level = UnitLevel and UnitLevel("player")
	return math.max(1, self:Number(level) or 1)
end

function IW:Now()
	return (time and time()) or 0
end

function IW:CurrentProfile()
	if self.Profiles and self.Profiles.Get then
		return self.Profiles:Get(self.charDB and self.charDB.profile)
	end
	return { key = "custom", name = "Custom", maxQuality = 2, custom = true }
end

function IW:ProfileKey()
	return self:CurrentProfile().key or "custom"
end

function IW:ProfileName()
	return self:CurrentProfile().name or "Custom"
end

function IW:MarkChangelogSeen()
	if self.db and self.db.changelogSeen ~= self.version then
		self.db.changelogSeen = self.version
	end
	self.hasUnseenChanges = false
	if self.UI and self.UI.RefreshVersionButton then
		self.UI:RefreshVersionButton()
	end
end

-- Each built-in challenge ships its own badge in Media\Logos; Custom falls
-- back to the addon logo.
function IW:ProfileLogo()
	local profile = self:CurrentProfile()
	if profile and profile.logo then
		return self.media .. "Logos\\" .. profile.logo
	end
	return self.media .. "IronwardLogo.tga"
end

-- Custom rules are stored separately so a player can switch to Custom without
-- losing their selected built-in preset and its defaults.
function IW:Allowed(field)
	local profile = self:CurrentProfile()
	if profile.custom and self.charDB and type(self.charDB.customRules) == "table" then
		local custom = self.charDB.customRules
		if custom[field] ~= nil then
			return custom[field]
		end
	end
	if profile[field] ~= nil then
		return profile[field]
	end
	return false
end

function IW:MaxQuality()
	return tonumber(self:Allowed("maxQuality")) or 1
end

function IW:QualityName(quality)
	quality = self:Number(quality)
	local names = { [0] = "Poor", [1] = "Common", [2] = "Uncommon", [3] = "Rare", [4] = "Epic", [5] = "Legendary", [6] = "Artifact", [7] = "Heirloom" }
	return names[quality] or ("Quality " .. tostring(quality or "?"))
end

function IW:QualityColor(quality)
	quality = tonumber(quality) or 1
	if quality >= 7 then
		return 1, 0.85, 0.15
	elseif quality == 6 then
		return 0.92, 0.55, 0.15
	elseif quality == 5 then
		return 0.85, 0.35, 0.12
	elseif quality == 4 then
		return 0.62, 0.28, 0.92
	elseif quality == 3 then
		return 0.25, 0.55, 1
	elseif quality == 2 then
		return 0.25, 0.85, 0.35
	elseif quality == 1 then
		return 0.88, 0.88, 0.88
	end
	return 0.62, 0.62, 0.62
end

function IW:FormatMoney(copper)
	copper = math.floor((self:Number(copper) or 0) + 0.5)
	if copper <= 0 then
		return "0c"
	end
	local gold = math.floor(copper / 10000)
	local silver = math.floor((copper % 10000) / 100)
	local left = copper % 100
	if gold > 0 then
		return gold .. "g " .. silver .. "s"
	end
	if silver > 0 then
		return silver .. "s " .. left .. "c"
	end
	return left .. "c"
end

function IW:FormatAgo(timestamp)
	timestamp = tonumber(timestamp)
	if not timestamp or timestamp <= 0 then
		return "never"
	end
	local delta = math.max(0, self:Now() - timestamp)
	if delta < 60 then
		return "just now"
	end
	if delta < 3600 then
		return math.floor(delta / 60) .. "m ago"
	end
	if delta < 86400 then
		return math.floor(delta / 3600) .. "h ago"
	end
	return math.floor(delta / 86400) .. "d ago"
end

function IW:GetStatus()
	local warnings = self:GetWarnings()
	for _, warning in ipairs(warnings) do
		if warning.severity == "red" then
			return "red", warnings
		end
	end
	if #warnings > 0 then
		return "warning", warnings
	end
	return "ok", warnings
end

function IW:StatusLabel()
	local status = self:GetStatus()
	if status == "red" then
		return "VIOLATION"
	elseif status == "warning" then
		return "WARNING"
	end
	return "OK"
end

function IW:GetWarnings()
	local list = {}
	for key, info in pairs(self.warnings) do
		list[#list + 1] = {
			key = key,
			severity = info.severity or "yellow",
			message = info.message or "",
			reason = info.reason or "",
			time = info.time or 0,
		}
	end
	table.sort(list, function(a, b)
		if a.severity ~= b.severity then
			return a.severity == "red"
		end
		return (a.message or "") < (b.message or "")
	end)
	return list
end

function IW:AddLog(severity, message, reason)
	if not self.charDB then
		return
	end
	self.charDB.log = self.charDB.log or {}
	local entry = {
		t = (date and date("%m/%d %H:%M")) or "?",
		time = self:Now(),
		severity = severity or "yellow",
		message = tostring(message or ""),
		reason = tostring(reason or ""),
		profile = self:ProfileKey(),
	}
	table.insert(self.charDB.log, 1, entry)
	while #self.charDB.log > 200 do
		table.remove(self.charDB.log)
	end
end

IW.JOURNEY_MAX = 300

function IW:PlayerMoney()
	if GetMoney then
		return self:Number(GetMoney()) or 0
	end
	return 0
end

function IW:CurrentZoneName()
	if GetZoneText then
		local ok, zone = pcall(GetZoneText)
		local text = ok and self:Text(zone) or nil
		if text and text ~= "" then
			return text
		end
	end
	if GetRealZoneText then
		local ok, zone = pcall(GetRealZoneText)
		local text = ok and self:Text(zone) or nil
		if text and text ~= "" then
			return text
		end
	end
	return nil
end

-- Challenge journey milestones (equip, level, quests, zone, gold). Locked runs only.
function IW:RecordJourney(kind, note, extra)
	if not self.charDB or not self:IsProfileLocked() then
		return nil
	end
	kind = tostring(kind or "note")
	extra = type(extra) == "table" and extra or {}
	self.charDB.journey = self.charDB.journey or {}
	local greens = extra.greens
	if greens == nil then
		greens = (self.state and self.state.greenCount) or 0
	end
	local entry = {
		t = (date and date("%m/%d %H:%M")) or "?",
		at = self:Now(),
		kind = kind,
		note = self:Text(note) or "",
		level = tonumber(extra.level) or self:PlayerLevel() or 1,
		greens = tonumber(greens) or 0,
		gold = tonumber(extra.gold) or self:PlayerMoney(),
		zone = self:Text(extra.zone) or self:CurrentZoneName() or "",
		quests = tonumber(extra.quests) or tonumber(self.charDB.stats and self.charDB.stats.questTurnIns) or 0,
		profile = self:ProfileKey(),
	}
	if extra.slot then
		entry.slot = tostring(extra.slot)
	end
	if extra.itemID then
		entry.itemID = tonumber(extra.itemID)
	end
	if extra.link then
		entry.link = tostring(extra.link)
	end
	if extra.quality ~= nil then
		entry.quality = tonumber(extra.quality)
	end
	if extra.timeline then
		entry.timeline = self:Text(extra.timeline)
	end
	table.insert(self.charDB.journey, 1, entry)
	while #self.charDB.journey > (self.JOURNEY_MAX or 300) do
		table.remove(self.charDB.journey)
	end
	return entry
end

-- Spotlight journey only tracks lock / zone path / level marks.
-- Greens are still stamped on level entries for Minimalist Challenger.
function IW:EnsureJourneyStart(force)
	if not self.charDB or not self:IsProfileLocked() then
		return
	end
	self.charDB.journey = self.charDB.journey or {}
	if self.charDB.journeyStarted and not force then
		if #self.charDB.journey == 0 then
			self:RecordJourney("start", "Challenge locked", {
				zone = self.charDB.journeyZone or self:CurrentZoneName() or "",
			})
		end
		return
	end
	self.charDB.journeyStarted = true
	self.charDB.journeyZone = self:CurrentZoneName() or ""
	if #self.charDB.journey == 0 or force then
		self:RecordJourney("start", "Challenge locked", {
			zone = self.charDB.journeyZone,
		})
	end
end

function IW:SyncJourneyZone()
	if not self.charDB or not self:IsProfileLocked() then
		return
	end
	local zone = self:CurrentZoneName()
	if not zone or zone == "" then
		return
	end
	local prev = self:Text(self.charDB.journeyZone) or ""
	if prev == zone then
		return
	end
	self.charDB.journeyZone = zone
	self:EnsureJourneyStart()
	self:RecordJourney("zone", zone, { zone = zone })
end

-- Chromie Time scales starter zones up to this level. At the cap the
-- character is forced onto the Midnight (current) timeline.
IW.CHROMIE_CAP_LEVEL = 81

-- Reads the client's Chromie Time options (same source as the Gear vendor
-- packs). Returns nil while the list is not loaded yet, so we never record a
-- false "current timeline" before the client answers.
function IW:ReadChromieTimeline()
	if not C_ChromieTime or not C_ChromieTime.GetChromieTimeExpansionOptions then
		return nil
	end
	local ok, options = pcall(C_ChromieTime.GetChromieTimeExpansionOptions)
	if not ok or type(options) ~= "table" or #options == 0 then
		return nil
	end
	for index = 1, #options do
		local info = options[index]
		if info and info.alreadyOn then
			local name = self:Text(info.name) or "Chromie Time"
			local key
			if self.Vendors and self.Vendors.KeyFromChromieInfo then
				key = self.Vendors:KeyFromChromieInfo(info)
			end
			return {
				key = key or ("chromie-" .. tostring(info.id or name)),
				name = name,
				chromie = true,
			}
		end
	end
	return { key = "current", name = "Current timeline", chromie = false }
end

-- Notes when the active timeline changes (Chromie campaign, back to current,
-- or forced to Midnight at the cap). Locked runs only.
function IW:SyncJourneyTimeline(level)
	if not self.charDB or not self:IsProfileLocked() then
		return
	end
	level = tonumber(level) or self:PlayerLevel()
	local observed = self:ReadChromieTimeline()
	if not observed then
		return
	end
	if level >= IW.CHROMIE_CAP_LEVEL then
		observed = { key = "midnight", name = "Midnight", chromie = false, forced = true }
	end
	if self.charDB.journeyTimelineKey == observed.key then
		return
	end
	local wasChromie = self.charDB.journeyTimelineChromie == true
	self:EnsureJourneyStart()
	self.charDB.journeyTimelineKey = observed.key
	self.charDB.journeyTimelineName = observed.name
	self.charDB.journeyTimelineChromie = observed.chromie == true
	local note
	if observed.forced and wasChromie then
		note = ("Forced into the Midnight timeline at level %d."):format(level)
	elseif observed.forced then
		note = "On the Midnight timeline."
	elseif observed.chromie then
		note = ("Chromie Time: %s."):format(observed.name)
	else
		note = "On the current timeline."
	end
	self:RecordJourney("timeline", note, {
		level = level,
		timeline = observed.name,
	})
end

function IW:RecordJourneyLevel(level)
	if not self.charDB or not self:IsProfileLocked() then
		return
	end
	level = tonumber(level) or self:PlayerLevel() or 1
	self:EnsureJourneyStart()
	self:RecordJourney("level", ("Reached level %d"):format(level), {
		level = level,
	})
	self:SyncJourneyTimeline(level)
end

-- Earliest locked-run snapshot of uncommon+ gear count at/above level.
function IW:JourneyGreensAtLevel(level)
	level = tonumber(level) or 0
	if not self.charDB or type(self.charDB.journey) ~= "table" then
		return nil
	end
	local best
	for i = #self.charDB.journey, 1, -1 do
		local e = self.charDB.journey[i]
		if e and (tonumber(e.level) or 0) >= level then
			best = tonumber(e.greens)
			break
		end
	end
	return best
end

function IW:PlayerRace()
	if UnitRace then
		local ok, raceName, raceFile = pcall(UnitRace, "player")
		if ok then
			return self:Text(raceName) or self:Text(raceFile) or "Unknown"
		end
	end
	return "Unknown"
end

function IW:PlayerFaction()
	if UnitFactionGroup then
		local ok, faction = pcall(UnitFactionGroup, "player")
		if ok then
			return self:Text(faction) or "Unknown"
		end
	end
	return "Unknown"
end

function IW:FormatPlayed(seconds)
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))
	local days = math.floor(seconds / 86400)
	local hours = math.floor((seconds % 86400) / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local secs = seconds % 60
	if days > 0 then
		return ("%d day%s, %d hours, %d minutes, %d seconds"):format(
			days, days == 1 and "" or "s", hours, minutes, secs)
	end
	if hours > 0 then
		return ("%d hours, %d minutes, %d seconds"):format(hours, minutes, secs)
	end
	return ("%d minutes, %d seconds"):format(minutes, secs)
end

function IW:RequestPlayedTime()
	if RequestTimePlayed then
		pcall(RequestTimePlayed)
	end
end

-- Unique zones in chronological order (oldest first).
function IW:JourneyZonePath()
	local entries = self.charDB and self.charDB.journey or {}
	local path, seen = {}, {}
	for i = #entries, 1, -1 do
		local zone = self:Text(entries[i] and entries[i].zone)
		if zone and zone ~= "" and not seen[zone] then
			seen[zone] = true
			path[#path + 1] = zone
		end
	end
	return path
end

function IW:JourneyLevelMarks()
	local entries = self.charDB and self.charDB.journey or {}
	local marks, seen = {}, {}
	for i = #entries, 1, -1 do
		local e = entries[i]
		local level = tonumber(e and e.level)
		if e and e.kind == "level" and level and not seen[level] then
			seen[level] = true
			marks[#marks + 1] = {
				level = level,
				zone = self:Text(e.zone) or "",
				t = e.t,
			}
		end
	end
	return marks
end

local function JsonEscape(text)
	text = tostring(text or "")
	text = text:gsub("\\", "\\\\")
	text = text:gsub('"', '\\"')
	text = text:gsub("\n", "\\n")
	text = text:gsub("\r", "\\r")
	text = text:gsub("\t", "\\t")
	return text
end

function IW:JsonEncode(value)
	local kind = type(value)
	if value == nil then
		return "null"
	end
	if kind == "boolean" then
		return value and "true" or "false"
	end
	if kind == "number" then
		if value ~= value or value == math.huge or value == -math.huge then
			return "null"
		end
		return tostring(value)
	end
	if kind == "string" then
		return '"' .. JsonEscape(value) .. '"'
	end
	if kind ~= "table" then
		return "null"
	end
	local n = #value
	local count = 0
	local array = true
	for key in pairs(value) do
		count = count + 1
		if type(key) ~= "number" or key < 1 or key > n or key % 1 ~= 0 then
			array = false
		end
	end
	if array and (count == 0 or count == n) then
		local parts = {}
		for i = 1, n do
			parts[i] = self:JsonEncode(value[i])
		end
		return "[" .. table.concat(parts, ",") .. "]"
	end
	local parts = {}
	for key, inner in pairs(value) do
		if type(key) == "string" or type(key) == "number" then
			parts[#parts + 1] = '"' .. JsonEscape(tostring(key)) .. '":' .. self:JsonEncode(inner)
		end
	end
	table.sort(parts)
	return "{" .. table.concat(parts, ",") .. "}"
end

local function JourneyStoryKind(kind)
	kind = tostring(kind or "")
	return kind == "start" or kind == "zone" or kind == "level" or kind == "timeline"
end

local function JourneySkipLogMessage(message)
	message = tostring(message or "")
	if message == "" then
		return true
	end
	if message:find("^Challenge locked", 1, true)
		or message:find("^Challenge changed", 1, true)
		or message:find("^Death recorded", 1, true)
		or message:find("^Cannot lock", 1, true)
		or message:find("^Removed a false unlock", 1, true)
	then
		return true
	end
	return false
end

-- Group activity-log warning fires for Spotlight close-call detail.
function IW:JourneyWarningSummary()
	local stats = self.charDB and self.charDB.stats or {}
	local log = self.charDB and self.charDB.log or {}
	local byMessage = {}
	local order = {}
	local logged = 0
	-- Walk oldest → newest so firstSeen stays chronological.
	for i = #log, 1, -1 do
		local entry = log[i]
		if entry and (entry.severity == "red" or entry.severity == "yellow") and not JourneySkipLogMessage(entry.message) then
			logged = logged + 1
			local message = tostring(entry.message or "")
			local bucket = byMessage[message]
			if not bucket then
				bucket = {
					message = message,
					reason = tostring(entry.reason or ""),
					severity = entry.severity,
					count = 0,
					firstSeen = entry.t,
					lastSeen = entry.t,
				}
				byMessage[message] = bucket
				order[#order + 1] = message
			end
			bucket.count = bucket.count + 1
			bucket.lastSeen = entry.t or bucket.lastSeen
			if entry.severity == "red" then
				bucket.severity = "red"
			end
			if entry.reason and entry.reason ~= "" then
				bucket.reason = tostring(entry.reason)
			end
		end
	end
	local events = {}
	for _, message in ipairs(order) do
		events[#events + 1] = byMessage[message]
	end
	table.sort(events, function(a, b)
		if a.severity ~= b.severity then
			return a.severity == "red"
		end
		if a.count ~= b.count then
			return a.count > b.count
		end
		return (a.message or "") < (b.message or "")
	end)
	local active = {}
	for _, warning in ipairs(self:GetWarnings()) do
		active[#active + 1] = {
			severity = warning.severity,
			message = warning.message,
			reason = warning.reason,
			key = warning.key,
		}
	end
	return {
		total = tonumber(stats.warnings) or logged,
		logged = logged,
		unique = #events,
		events = events,
		active = active,
	}
end

-- Structured dump for the site spotlight builder (co2noss.github.io/Ironward/#story).
-- Matches the interview doc: identity, /played, path, levels, deaths — not loot/gold/gear.
function IW:BuildJourneyExport()
	local stats = self.charDB and self.charDB.stats or {}
	local profile = self:CurrentProfile()
	local name = (UnitName and UnitName("player")) or "Unknown"
	local realm = (GetRealmName and GetRealmName()) or "Unknown"
	local journey = {}
	local source = self.charDB and self.charDB.journey or {}
	local warningSummary = self:JourneyWarningSummary()
	-- Export oldest-first so the story reads chronologically.
	for i = #source, 1, -1 do
		local e = source[i]
		if e and JourneyStoryKind(e.kind) then
			journey[#journey + 1] = {
				t = e.t,
				at = e.at,
				kind = e.kind,
				note = e.note,
				level = e.level,
				zone = e.zone,
				timeline = e.timeline,
				profile = e.profile,
			}
		end
	end
	local timelineKey = self.charDB and self.charDB.journeyTimelineKey
	local timelineName = self.charDB and self.charDB.journeyTimelineName
	return {
		v = 2,
		addon = "Ironward",
		addonVersion = self.version,
		exportedAt = self:Now(),
		site = "https://co2noss.github.io/Ironward/#story",
		character = (function()
			local spec = self:PlayerSpec()
			return {
				name = name,
				realm = realm,
				key = realm .. "-" .. name,
				class = self:PlayerClass(),
				className = self:PlayerClassName(),
				spec = spec and spec.name or nil,
				specId = spec and spec.id or nil,
				specIndex = spec and spec.index or nil,
				role = spec and spec.role or nil,
				race = self:PlayerRace(),
				faction = self:PlayerFaction(),
				level = self:PlayerLevel(),
				profile = profile.key,
				profileName = profile.name,
				played = self:FormatPlayed(stats.playedTotal),
				playedSeconds = tonumber(stats.playedTotal) or 0,
				deaths = tonumber(stats.deaths) or 0,
				warnings = warningSummary.total or 0,
				locked = self:IsProfileLocked() and true or false,
				timeline = timelineName or "Current timeline",
				timelineKey = timelineKey or "current",
				chromieCapLevel = IW.CHROMIE_CAP_LEVEL,
			}
		end)(),
		path = self:JourneyZonePath(),
		levels = self:JourneyLevelMarks(),
		warningsDetail = warningSummary,
		journey = journey,
	}
end

function IW:EncodeJourneyExport()
	return self:JsonEncode(self:BuildJourneyExport())
end

local function FormatWarningDetailLines(detail, maxLines)
	maxLines = maxLines or 12
	local lines = {}
	detail = detail or {}
	local events = detail.events or {}
	if #events == 0 then
		lines[#lines + 1] = "No rule warnings were logged in the activity log."
		return lines
	end
	lines[#lines + 1] = ("Ironward logged %d warning event%s (%d unique):"):format(
		tonumber(detail.logged) or #events,
		(tonumber(detail.logged) or #events) == 1 and "" or "s",
		tonumber(detail.unique) or #events
	)
	for index = 1, math.min(maxLines, #events) do
		local event = events[index]
		local times = (tonumber(event.count) or 1) > 1 and (" ×" .. tostring(event.count)) or ""
		local reason = event.reason and event.reason ~= "" and (" — " .. event.reason) or ""
		lines[#lines + 1] = ("- [%s]%s %s%s"):format(
			tostring(event.severity or "yellow"):upper(),
			times,
			tostring(event.message or "Warning"),
			reason
		)
	end
	if #events > maxLines then
		lines[#lines + 1] = ("- …and %d more unique warning%s."):format(
			#events - maxLines,
			(#events - maxLines) == 1 and "" or "s"
		)
	end
	local active = detail.active or {}
	if #active > 0 then
		lines[#lines + 1] = ("Still active now: %d."):format(#active)
	end
	return lines
end

-- Spotlight-style draft matching wowchallenges interview posts (fill-in blanks kept).
function IW:BuildJourneyStoryDraft()
	local data = self:BuildJourneyExport()
	local c = data.character
	local lines = {}
	local function add(text)
		lines[#lines + 1] = text
	end
	add((c.profileName or "Challenger") .. " Challenger Spotlight: " .. (c.name or "Unknown"))
	add("")
	local classLabel = c.className or c.class or "?"
	local specLabel = c.spec and (classLabel .. " — " .. c.spec) or classLabel
	add("What name(s) should we use for you in the blogpost?")
	add((c.name or "Unknown") .. "-" .. (c.realm or "Unknown") .. " (" .. (c.race or "?") .. " " .. specLabel .. ").")
	add("[Add how you want to be referred to…]")
	add("")
	add("What was the /played time for your character?")
	add(c.played and c.played ~= "" and c.played or "[Open Journey and refresh after /played updates, or paste /played here.]")
	add("")
	add("Is this your first max-level challenger?")
	add("[Yes / No — add context.]")
	add("")
	add("Why did you choose this challenge to play?")
	add("[Your reason for locking " .. (c.profileName or "this ruleset") .. "…]")
	add("")
	add("What race/class/spec did you choose, and why?")
	add((c.race or "?") .. " " .. specLabel .. " · " .. (c.faction or "?") .. ".")
	add("[Add why you picked this…]")
	add("")
	add("What path did you take to level, and why?")
	if data.path and #data.path > 0 then
		add("Ironward recorded this zone path:")
		add(table.concat(data.path, " → "))
	else
		add("[No zone path recorded yet.]")
	end
	if data.levels and #data.levels > 0 then
		add("Level marks:")
		for _, mark in ipairs(data.levels) do
			local zoneBit = mark.zone ~= "" and (" in " .. mark.zone) or ""
			add(("- Level %d%s"):format(mark.level, zoneBit))
		end
	end
	local timelineLines = {}
	for _, e in ipairs(data.journey or {}) do
		if e.kind == "timeline" then
			timelineLines[#timelineLines + 1] = ("- Level %d: %s"):format(tonumber(e.level) or 0, tostring(e.note or ""))
		end
	end
	if #timelineLines > 0 then
		add("Timeline:")
		for _, line in ipairs(timelineLines) do
			add(line)
		end
	elseif c.timeline then
		add("Timeline: " .. c.timeline .. " (Chromie Time scales starter zones up to level " .. tostring(c.chromieCapLevel or 81) .. ").")
	end
	add("[Add why you took this route…]")
	add("")
	add("Did you have any close calls while leveling?")
	add(("Deaths recorded: %d."):format(c.deaths or 0))
	for _, line in ipairs(FormatWarningDetailLines(data.warningsDetail, 12)) do
		add(line)
	end
	add("[Describe any close calls the log does not capture…]")
	add("")
	add("Do you have any advice for aspiring challengers?")
	add("[Your tips…]")
	add("")
	add("Are you planning any future challenges?")
	add("[What's next…]")
	add("")
	add("---")
	add("Paste the JSON export into https://co2noss.github.io/Ironward/#story for a formatted spotlight draft.")
	return table.concat(lines, "\n")
end

function IW:Warn(key, severity, message, reason, opts)
	opts = opts or {}
	if not key or not message then
		return false
	end
	local existing = self.warnings[key]
	if existing and existing.message == message and existing.severity == severity then
		return false
	end
	self.warnings[key] = {
		severity = severity or "yellow",
		message = message,
		reason = reason or "",
		time = self:Now(),
	}
	-- Dry-run lock eligibility only records warnings; no log, toast, or awards.
	if self.lockEval then
		return true
	end
	if not opts.test then
		self:AddLog(severity, message, reason)
		self.charDB.stats.warnings = (tonumber(self.charDB.stats.warnings) or 0) + 1
		if self.Achievements then
			self.Achievements:Update()
		end
	end
	if not opts.silent then
		self:Alert(severity, message)
	end
	self:UpdateUI()
	return true
end

-- Above this level, Lock challenge requires a clean Rules check for the
-- selected preset. Level 20 and below may lock with soft warnings.
IW.LOCK_GATE_LEVEL = 20

function IW:LockRequiresCleanRules()
	return (self:PlayerLevel() or 0) > self.LOCK_GATE_LEVEL
end

function IW:ClearWarning(key, quiet)
	if not self.warnings[key] then
		return false
	end
	self.warnings[key] = nil
	if not quiet then
		self:UpdateUI()
	end
	return true
end

function IW:ClearWarnings(prefix, keep)
	keep = keep or {}
	local remove = {}
	for key in pairs(self.warnings) do
		if type(key) == "string" and key:sub(1, #prefix) == prefix and not keep[key] then
			remove[#remove + 1] = key
		end
	end
	for _, key in ipairs(remove) do
		self.warnings[key] = nil
	end
	if #remove > 0 then
		self:UpdateUI()
	end
end

function IW:ClearAllWarnings()
	self.warnings = {}
	self:UpdateUI()
end

function IW:Alert(severity, message)
	-- Banner, sound, and the mini-HUD carry alerts by default. Chat lines are
	-- opt-in so a long session does not fill the log.
	if self.db and self.db.settings.chatAlerts then
		local color = severity == "red" and "|cffff5a52" or "|cffffd76a"
		self:Print(color .. tostring(message or "Ironward warning") .. "|r")
	end
	if self.db and self.db.settings.banner and self.UI and self.UI.ShowBanner then
		self.UI:ShowBanner(message, severity)
	end
	if self.db and self.db.settings.alertSound then
		self:PlayAlert(severity)
	end
end

function IW:PlayAlert(severity)
	local kit
	if severity == "red" then
		kit = (SOUNDKIT and SOUNDKIT.RAID_WARNING) or 8959
	else
		kit = (SOUNDKIT and SOUNDKIT.READY_CHECK_FAILED) or 846
	end
	pcall(PlaySound, kit, "Master")
end

function IW:NotifyAchievement(definition)
	if not definition then
		return
	end
	if self.db and self.db.settings.chatAlerts then
		self:Print("|cffffd76aAchievement earned: " .. tostring(definition.name) .. "|r")
	end
	if self.UI and self.UI.ShowAchievementToast then
		self.UI:ShowAchievementToast(definition)
	end
end

function IW:UpdateUI()
	if self.UI and self.UI.Refresh then
		self.UI:Refresh()
	end
end

function IW:RefreshStats(level)
	if not self.charDB then
		return
	end
	local stats = self.charDB.stats
	local live = self:PlayerLevel() or 1
	level = tonumber(level) or live
	-- PLAYER_LEVEL_UP often fires before UnitLevel catches up; keep the higher.
	if level < live then
		level = live
	end
	stats.level = level
	self.state.level = level
end

function IW:RecordDeath(reason)
	if not self.charDB then
		return
	end
	self.charDB.stats.deaths = (tonumber(self.charDB.stats.deaths) or 0) + 1
	self.charDB.stats.lastDeath = self:Now()
	self.state.closeCall = false
	self.state.closeCallSurvived = false
	self:AddLog("red", "Death recorded.", reason or "The character died.")
	self:UpdateUI()
	if self.Achievements then
		self.Achievements:Update()
	end
end

function IW:RecordKill(pvp)
	if not self.charDB then
		return
	end
	self.charDB.stats.kills = (tonumber(self.charDB.stats.kills) or 0) + 1
	if pvp then
		self.charDB.stats.pvpKills = (tonumber(self.charDB.stats.pvpKills) or 0) + 1
	end
	-- wowchallenges Pacifist: <=10 kills with 0 KB stays green; 1-2 KB yellow;
	-- 3+ KB or >10 kills red. Ironward only sees killing blows, so treat each
	-- recorded kill as a KB and escalate severity from the running total.
	if self:Allowed("noKills") then
		local kills = tonumber(self.charDB.stats.kills) or 0
		local severity = "red"
		local detail = "Pacifist forbids killing blows."
		if kills <= 2 then
			severity = "yellow"
			detail = "wowchallenges yellow-flags 1-2 killing blows (red at 3+ or over 10 kills)."
		end
		self:Warn("pacifist:kill", severity,
			"Pacifist: killing blow #" .. kills .. ".",
			detail, { test = false })
	end
	self:UpdateUI()
	if self.Achievements then
		self.Achievements:Update()
	end
end

-- Bloodthirsty tracks quest turn-ins after lock. Race/class intro and a few
-- expansion unlocks are exempt on wowchallenges.com; Ironward counts every
-- turn-in and warns so the player can abandon extras against that allowlist.
function IW:RecordQuestTurnIn()
	if not self.charDB or not self:IsProfileLocked() then
		return
	end
	-- Journey tracks turn-ins for every locked challenge; Bloodthirsty warnings
	-- only fire when the active ruleset caps quests.
	self.charDB.stats.questTurnIns = (tonumber(self.charDB.stats.questTurnIns) or 0) + 1
	local count = tonumber(self.charDB.stats.questTurnIns) or 0
	if self:Allowed("limitQuests") then
		if count >= 10 then
			self:Warn("quest:limit", "red",
				"Bloodthirsty: " .. count .. " quest turn-ins (red at 10+).",
				"Only the wowchallenges.com allowlist is permitted. Abandon extras.")
		elseif count >= 5 then
			self:Warn("quest:limit", "yellow",
				"Bloodthirsty: " .. count .. " quest turn-ins (yellow at 5-9).",
				"Only the wowchallenges.com allowlist is permitted.")
		else
			self:ClearWarning("quest:limit", true)
		end
	end
	self:UpdateUI()
end

-- WoW does not expose other characters' levels, so every character stores a
-- small snapshot in account-wide saved variables while it is played. The
-- characters tab reads those snapshots.
function IW:RecordCharacter(force)
	if not self.db or not self.charDB then
		return
	end
	local now = self:Now()
	if not force and self.characterRecordedAt and now - self.characterRecordedAt < 30 then
		return
	end
	local name = UnitName and UnitName("player")
	if not name or name == "" then
		return
	end
	local realm = (GetRealmName and GetRealmName()) or "Unknown"
	local rested = 0
	if GetXPExhaustion then
		rested = self:Number(GetXPExhaustion()) or 0
	end
	local xpMax = 0
	if UnitXPMax then
		xpMax = self:Number(UnitXPMax("player")) or 0
	end
	local cap = 90
	if GetMaxLevelForPlayerExpansion then
		local ok, value = pcall(GetMaxLevelForPlayerExpansion)
		if ok and (self:Number(value) or 0) > 0 then
			cap = self:Number(value)
		end
	end
	self.characterRecordedAt = now
	self.db.characters = self.db.characters or {}
	self.db.characters[realm .. "-" .. name] = {
		key = realm .. "-" .. name,
		name = name,
		realm = realm,
		level = self:PlayerLevel(),
		cap = cap,
		class = self:PlayerClass(),
		profile = self.charDB.profile,
		rested = rested,
		restedPercent = xpMax > 0 and math.min(150, (rested / xpMax) * 100) or nil,
		lastSeen = now,
	}
end

-- Drop a snapshot from the Characters tab (deleted toons, alts you no longer
-- track). The active character is refused because the next login rewrite would
-- just recreate it.
function IW:RemoveCharacter(key)
	if not self.db or type(self.db.characters) ~= "table" or type(key) ~= "string" or key == "" then
		return false
	end
	local record = self.db.characters[key]
	if not record then
		-- Older snapshots may only match by composed realm-name.
		for storedKey, stored in pairs(self.db.characters) do
			if stored and (stored.key == key or (stored.realm and stored.name and (stored.realm .. "-" .. stored.name) == key)) then
				key = storedKey
				record = stored
				break
			end
		end
	end
	if not record then
		return false
	end
	local realm = (GetRealmName and GetRealmName()) or ""
	local name = UnitName and UnitName("player")
	if record.name == name and record.realm == realm then
		return false
	end
	self.db.characters[key] = nil
	return true
end

function IW:IsProfileLocked()
	return self.charDB and self.charDB.profileLocked and true or false
end

function IW:HasProfileHistory()
	if not self.charDB then
		return false
	end
	local stats = self.charDB.stats or {}
	if #(self.charDB.log or {}) > 0 then
		return true
	end
	if #(self.charDB.wishlist or {}) > 0 or #(self.charDB.history or {}) > 0 then
		return true
	end
	if (tonumber(stats.warnings) or 0) > 0
		or (tonumber(stats.deaths) or 0) > 0
		or (tonumber(stats.kills) or 0) > 0
	then
		return true
	end
	return false
end

function IW:SetProfile(key, options)
	if not self.Profiles or not self.charDB then
		return false
	end
	options = type(options) == "table" and options or {}
	local profile = self.Profiles:Get(key)
	if not profile then
		return false
	end
	-- Locked challenges stay fixed for the character. ConfirmProfile uses lock
	-- on first choice; later switches are refused.
	if self:IsProfileLocked() and self.charDB.profile ~= profile.key then
		return false
	end
	local changed = self.charDB.profile ~= profile.key
	local lockingNow = options.lock and not self:IsProfileLocked()
	self.charDB.profile = profile.key
	if options.lock then
		self.charDB.profileLocked = true
		-- Bloodthirsty quest cap starts at lock so earlier leveling does not
		-- immediately red-flag a fresh challenger.
		if profile.limitQuests then
			self.charDB.stats.questTurnIns = 0
		end
	end
	if self.Achievements and self.Achievements.StartLadder then
		-- Fresh locks wipe provisional ladder credit from unlocked logins.
		self.Achievements:StartLadder(profile.key, lockingNow and true or false)
	end
	-- Clear live rules so the new profile can rebuild them without stale
	-- violations from the previous preset.
	if changed then
		for warningKey in pairs(self.warnings) do
			if warningKey:find("^gear:")
				or warningKey:find("^buff:")
				or warningKey:find("^activity:")
				or warningKey:find("^level:")
				or warningKey:find("^healthstone:")
				or warningKey:find("^profession:")
				or warningKey:find("^quest:")
				or warningKey:find("^pacifist:")
			then
				self.warnings[warningKey] = nil
			end
		end
	end
	if options.lock then
		self:AddLog("yellow", "Challenge locked: " .. profile.name .. ".", "This character cannot switch rulesets.")
		self:EnsureJourneyStart(lockingNow)
	elseif changed then
		self:AddLog("yellow", "Challenge changed to " .. profile.name .. ".", profile.description or "")
	end
	self:RecordCharacter(true)
	if self.Upgrades then
		self.Upgrades.catalogCacheKey = nil
		self.Upgrades.catalogCacheList = nil
	end
	if self.Rules then
		self.Rules:CheckAll()
	end
	if self.Achievements then
		-- After the gear scan, backfill ladder tiers when this lock is clean
		-- (e.g. Iron Team already at 80 in whites). Illegal gear stays empty.
		if lockingNow and self.Achievements.SyncLadderCredit then
			self.Achievements:SyncLadderCredit()
		end
		self.Achievements:Update()
	end
	self:UpdateUI()
	return true
end

function IW:ConfirmProfile(key)
	if self.Rules and self.Rules.EvaluateLockEligibility then
		local report = self.Rules:EvaluateLockEligibility(key)
		if report and report.blocked then
			self:AddLog("red", "Cannot lock " .. (report.profileName or "challenge") .. " yet.",
				table.concat(report.blockers or { "Fix active rule breaches, then Rescan." }, " | "))
			return false
		end
	end
	return self:SetProfile(key, { lock = true })
end

function IW:ResetUI()
	if not self.db then
		return
	end
	self.db.settings.hudScale = 1
	self.db.settings.hudLocked = false
	self.db.settings.showHud = true
	self.db.settings.showMinimap = true
	self.db.mainPoint = { "CENTER", "CENTER", 0, 0 }
	self.charDB.hudPoint = { "TOP", "TOP", 0, -160 }
	if self.UI then
		self.UI:ApplyPositions()
		self.UI:Refresh()
	end
end

-- Wipe account progress and this character's challenge state. Keeps UI theme,
-- window positions, and Custom rule toggles. Challenge lock is cleared so the
-- picker opens again on this character.
function IW:FactoryReset()
	if not self.db or not self.charDB then
		return false
	end
	self.db.achievements = {}
	self.db.characters = {}
	self.db.changelogSeen = ""
	self.db.seenWelcome = false
	self.warnings = {}
	self.charDB.log = {}
	self.charDB.journey = {}
	self.charDB.journeyZone = ""
	self.charDB.journeyStarted = false
	self.charDB.journeyTimelineKey = nil
	self.charDB.journeyTimelineName = nil
	self.charDB.journeyTimelineChromie = nil
	self.charDB.wishlist = {}
	self.charDB.history = {}
	self.charDB.flags = {}
	self.charDB.stats = CopyTable(self.CHAR_DEFAULTS.stats)
	self.charDB.ladderTiers = {}
	self.charDB.ladderStart = {}
	self.charDB.ladderLastLevel = nil
	self.charDB.achievements = nil
	self.charDB.profileLocked = false
	self.profilePickerShown = false
	self.hasUnseenChanges = true
	self:RefreshStats()
	if self.Achievements and self.Achievements.StartLadder then
		self.Achievements:StartLadder(self.charDB.profile)
	end
	if self.Rules then
		self.Rules:CheckAll()
	end
	if self.UI then
		self.UI:Refresh()
		if self.UI.RefreshLogo then
			self.UI:RefreshLogo()
		end
		if self.UI.ShowProfilePicker then
			self.UI:ShowProfilePicker()
		end
	end
	self:Print("Ironward reset: characters and achievements cleared. Pick a challenge when ready.")
	return true
end

function IW:HandleSlash(msg)
	if not self.initialized then
		return
	end
	local command = string.lower(Trim(msg):match("^(%S*)") or "")
	if command == "" then
		if self.UI then
			self.UI:ToggleMain()
		end
	elseif command == "reset" then
		self:ResetUI()
	else
		self:Print("|cff7dffb0/iw|r opens the hub. |cff7dffb0/iw reset|r restores position.")
	end
end

SLASH_IRONWARD1 = "/iw"
SLASH_IRONWARD2 = "/ironward"
SlashCmdList.IRONWARD = function(msg)
	IW:HandleSlash(msg)
end

function IW:Initialize()
	if self.initialized then
		return
	end
	if type(IronwardDB) ~= "table" then
		IronwardDB = {}
	end
	if type(IronwardCharDB) ~= "table" then
		IronwardCharDB = {}
	end
	ApplyDefaults(IronwardDB, self.DB_DEFAULTS)
	ApplyDefaults(IronwardCharDB, self.CHAR_DEFAULTS)
	if type(IronwardCharDB.log) ~= "table" then
		IronwardCharDB.log = {}
	end
	if type(IronwardCharDB.wishlist) ~= "table" then
		IronwardCharDB.wishlist = {}
	end
	if type(IronwardCharDB.history) ~= "table" then
		IronwardCharDB.history = {}
	end
	if type(IronwardCharDB.journey) ~= "table" then
		IronwardCharDB.journey = {}
	end
	self.db = IronwardDB
	self.charDB = IronwardCharDB
	if self.db.changelogSeen == nil or self.db.changelogSeen == "" then
		-- Existing installs upgrading from a version without changelog
		-- tracking get the notice; a brand-new character does not.
		self.db.changelogSeen = self.db.seenWelcome and "" or self.version
	end
	self.hasUnseenChanges = self.db.changelogSeen ~= self.version
	self.db.settings = self.db.settings or {}
	self.charDB.stats = self.charDB.stats or {}
	self.charDB.customRules = self.charDB.customRules or {}
	ApplyDefaults(self.charDB.customRules, self.CHAR_DEFAULTS.customRules)
	if self.Profiles and not self.Profiles.byKey[self.charDB.profile] then
		self.charDB.profile = "ironman"
	end
	-- Existing characters that already used Ironward keep their current
	-- ruleset and lock it. Brand-new characters pick once on login.
	if self.charDB.profileLocked == nil then
		self.charDB.profileLocked = self:HasProfileHistory() and true or false
	end
	if self.Achievements and self.Achievements.Migrate then
		self.Achievements:Migrate()
	end
	self.state = {
		level = self:PlayerLevel(),
		scanned = false,
		greenCount = 0,
		inventoryQualityReady = false,
		greenCoreCount = 0,
		greenCoreNeeded = 0,
		allowedCount = 0,
		illegalCount = 0,
		weakestSlot = nil,
		itemLevels = {},
		closeCall = false,
		closeCallSurvived = false,
		usedPotion = false,
		professionCount = 0,
	}
	self.initialized = true
	self:RefreshStats()
	self:RecordCharacter(true)
	for _, starter in ipairs(self.modules) do
		local ok, err = pcall(starter)
		if not ok then
			self:ReportError(err, "module start")
		end
	end
	if self.Rules then
		self.Rules:CheckAll()
	end
	if self.Achievements then
		self.Achievements:Update()
	end
	self:UpdateUI()
end

IW:On("ADDON_LOADED", function(_, name)
	if name == addonName then
		IW:Initialize()
	end
end)

IW:On("PLAYER_ENTERING_WORLD", function()
	if not IW.initialized then
		return
	end
	-- Rules owns CheckAll / Achievements:Update on this event.
	IW:RefreshStats()
	IW:RecordCharacter(true)
	-- First-load and update notices live on the hub / Changes tab. Keep chat
	-- quiet unless the player opts into chat alerts.
	if IW.db and not IW.db.seenWelcome then
		IW.db.seenWelcome = true
	end
	if IW.hasUnseenChanges and not IW.announcedChanges then
		IW.announcedChanges = true
	end
	-- New characters must confirm a challenge before it locks. Defer briefly
	-- so the rest of login UI finishes before the picker opens.
	if IW.UI and not IW:IsProfileLocked() and not IW.profilePickerShown then
		IW.profilePickerShown = true
		IW:After(0.35, function()
			if IW.initialized and IW.UI and not IW:IsProfileLocked() then
				IW.UI:ShowProfilePicker()
			end
		end)
	end
	-- Catch characters who already passed 10 before this nudge existed.
	IW:MaybeNudgeWowChallenges()
end)

IW:On("PLAYER_LEVEL_UP", function(_, level)
	if not IW.initialized then
		return
	end
	-- Pass the event level: UnitLevel can still report the previous value here.
	-- Rules owns CheckAll on level-up; Core only records ladder progress + UI.
	IW:RefreshStats(level)
	IW:RecordCharacter(true)
	IW:RecordJourneyLevel(level or IW:PlayerLevel())
	if IW.Achievements then
		IW.Achievements:RecordLevel(level or IW:PlayerLevel())
	end
	IW:MaybeNudgeWowChallenges(level)
	IW:UpdateUI()
end)

IW:On("TIME_PLAYED_MSG", function(_, total, levelPlayed)
	if not IW.initialized or not IW.charDB then
		return
	end
	IW.charDB.stats = IW.charDB.stats or {}
	IW.charDB.stats.playedTotal = tonumber(total) or IW.charDB.stats.playedTotal or 0
	IW.charDB.stats.playedLevel = tonumber(levelPlayed) or IW.charDB.stats.playedLevel or 0
end)

IW:On("PLAYER_ENTERING_WORLD", function()
	if not IW.initialized then
		return
	end
	IW:RequestPlayedTime()
	if IW:IsProfileLocked() then
		IW:EnsureJourneyStart()
		IW:SyncJourneyZone()
		IW:SyncJourneyTimeline()
	end
end)

IW:On("ZONE_CHANGED_NEW_AREA", function()
	if IW.initialized then
		IW:SyncJourneyZone()
		IW:SyncJourneyTimeline()
	end
end)

IW:On("ZONE_CHANGED", function()
	if IW.initialized then
		IW:SyncJourneyZone()
	end
end)

local lastCharactersRefresh = 0

local function RefreshCharactersTab()
	if not (IW.UI and IW.UI.frame and IW.UI.frame:IsShown() and IW.UI.currentTab == "characters") then
		return
	end
	local now = IW:Now()
	if now - lastCharactersRefresh < 2 then
		return
	end
	lastCharactersRefresh = now
	IW.UI:RefreshCharacters()
end

IW:On("PLAYER_XP_UPDATE", function()
	if IW.initialized then
		IW:RecordCharacter(false)
		RefreshCharactersTab()
	end
end)

IW:On("UPDATE_EXHAUSTION", function()
	if IW.initialized then
		IW:RecordCharacter(false)
		RefreshCharactersTab()
	end
end)

IW:On("PLAYER_LOGOUT", function()
	if IW.initialized then
		IW:RecordCharacter(true)
	end
end)
