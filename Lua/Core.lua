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
		announceChat = false,
		-- Emote/Say only fire from the settings Test announce click. Blizzard
		-- blocks SendChatMessage from login/scan/level-up (no hardware event),
		-- and guild chat is not available to addons here.
		announceEmote = true,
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
	},
	hudPoint = { "TOP", "TOP", 0, -160 },
}

IW.state = {
	level = 1,
	scanned = false,
	greenCount = 0,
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
	-- opt-in so a long session does not fill the log. /say and guild stay on
	-- their own announce switches.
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

-- Public chat lines. Blizzard only allows SendChatMessage from a hardware
-- event (button click). Auto unlocks use the toast instead; Test announce
-- passes fromUser=true so Emote/Say can post.
function IW:Announce(message, options)
	if not message or not self.db or not self.db.settings then
		return
	end
	options = type(options) == "table" and options or {}
	if not options.fromUser then
		return
	end
	local text = tostring(message)
	if #text > 255 then
		text = text:sub(1, 252) .. "..."
	end
	-- announceEmote defaults on (nil counts as enabled for older saved vars).
	if self.db.settings.announceEmote ~= false then
		pcall(SendChatMessage, text, "EMOTE")
	end
	if self.db.settings.announceChat then
		pcall(SendChatMessage, text, "SAY")
	end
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
	-- Do not SendChatMessage here — login/scan/level-up are blocked by the
	-- client (ADDON_ACTION_BLOCKED). Use Test announce for a public line.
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
	if not self.charDB or not self:IsProfileLocked() or not self:Allowed("limitQuests") then
		return
	end
	self.charDB.stats.questTurnIns = (tonumber(self.charDB.stats.questTurnIns) or 0) + 1
	local count = tonumber(self.charDB.stats.questTurnIns) or 0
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
	elseif changed then
		self:AddLog("yellow", "Challenge changed to " .. profile.name .. ".", profile.description or "")
	end
	self:RecordCharacter(true)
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
		self:Print("|cff7dffb0/iw|r opens the hub. |cff7dffb0/iw reset|r restores its position and scale. Everything else is a toggle in the hub.")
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
	IW:RefreshStats()
	IW:RecordCharacter(true)
	if IW.Rules then
		IW.Rules:CheckAll()
	end
	if IW.Achievements then
		IW.Achievements:Update()
	end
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
	IW:RefreshStats(level)
	IW:RecordCharacter(true)
	if IW.Rules then
		IW.Rules:CheckAll()
	end
	if IW.Achievements then
		IW.Achievements:RecordLevel(level or IW:PlayerLevel())
		IW.Achievements:Update()
	end
	IW:MaybeNudgeWowChallenges(level)
	IW:UpdateUI()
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
