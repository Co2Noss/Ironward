-- Ironward changelog.
-- Version history shown in the hub's Changes tab. Entries are newest first and
-- are data only; the UI renders collapsible cards. Kinds: new, changed, fix, hotfix.

local _, IW = ...

local Changelog = {}
IW.Changelog = Changelog

Changelog.MAX_SHOWN = 10

-- colorKey maps to Theme palette entries so Changes tab text follows UI theme.
Changelog.kinds = {
	new = { label = "NEW", colorKey = "gold" },
	changed = { label = "CHANGED", colorKey = "ok" },
	fix = { label = "FIX", colorKey = "info" },
	hotfix = { label = "HOTFIX", colorKey = "yellow" },
}

-- Expanded-card section order and Whisperwell-style headings.
Changelog.sections = {
	{ key = "new", heading = "ADDITIONAL FEATURES", colorKey = "gold" },
	{ key = "changed", heading = "CHANGES", colorKey = "ok" },
	{ key = "fix", heading = "BUG FIXES", colorKey = "info" },
	{ key = "hotfix", heading = "HOTFIXES", colorKey = "yellow" },
}

Changelog.entries = {
	{
		version = "1.2.7",
		date = "2026-12-06",
		title = "Hub chrome matches the site mockups",
		notes = {
			{ kind = "changed", text = "Ironward (Emerald) theme retuned to the charcoal + emerald mockup palette with flat 1px panels. New installs default to this theme; Blizzard / ElvUI / RealUI / GW2UI / EllesmereUI presets are unchanged." },
			{ kind = "changed", text = "Overview layout: Active Challenge and Character side by side, Activity Log and Control below. Challenge badge on the Active panel; warnings sit under Character stats." },
			{ kind = "changed", text = "Challenge picker rows show ruleset logos; Lock challenge uses a gold accent CTA." },
			{ kind = "changed", text = "Status HUD and achievement toast restyled to match the site cards (status under the name, larger toast icon, profile · points line)." },
			{ kind = "changed", text = "Green Man (require green by 20) yellow-flags from level 10 with no Uncommon equipped — the wowchallenges leaderboard level — instead of waiting until 15. Still red at 20+." },
			{ kind = "new", text = "Clad in Emerald: fill every gear slot with Uncommon in Green Man (shirt and tabard excluded; 2H/ranged waives off-hand)." },
			{ kind = "fix", text = "Potion of Shrouding (Westfall quest potion) no longer red-flags potion bans — allowed by wowchallenges for Green Man and similar presets." },
			{ kind = "fix", text = "Green-by-20 yellow no longer false-fires when Uncommons are equipped: equipped quality uses GetInventoryItemQuality instead of a Common default on item-cache misses, and the caution message stays stable across levels." },
			{ kind = "fix", text = "Tooltip upgrade lines compare the Item Level the tooltip shows, not a second API read. Bare item links no longer produce a false upgrade (a +303 ilvl upgrade on a 71 vs 59 helm)." },
			{ kind = "fix", text = "Bag and compare tooltips mark Rare/Epic as DISALLOWED on Green Man. Quality takes the highest of link color, GetItemQualityByID, GetItemInfo, and painted name color — early white defaults no longer hide blues as Common upgrades. Bag UI hooks SetBagItem and annotates next frame." },
			{ kind = "changed", text = "Removed milestone Emote/Say announce (and /iw probechat). Outdoor chat needs a hardware click Blizzard will not let addons fake; unlocks stay toast-only." },
			{ kind = "changed", text = "Rules & Settings retiled: Challenge | Alerts | Interface on top, Custom Rules + Reset below (Display and Appearance merged after Announce left a hole)." },
			{ kind = "changed", text = "Performance tune-up: single CheckAll owner on login/level-up, targeted UI refresh for bag/AH/item-info/money, ItemFromLink cache, catalog suggestion memo, cheaper healthstone bag scan." },
			{ kind = "fix", text = "Green-by-20 no longer logs a false red when equipped item links or inventory quality are not ready yet (login/reload/zone). Warning reason no longer embeds the current level." },
			{ kind = "fix", text = "Minimalist Challenger only unlocks when inventory quality is live (login greenCount race). A one-time migrate clears a false unlock on this character when a live scan shows more than 3 greens." },
			{ kind = "fix", text = "XP-buff scan no longer flags Grand Expedition Yak (and similar): the old xp substring matched inside Expedition." },
			{ kind = "new", text = "Journey tab: locked-run zone path, level marks, and /played — export JSON or a spotlight draft for the site interview builder." },
			{ kind = "new", text = "Site Spotlight page: paste Journey JSON for a wowchallenges-style interview draft (names, /played, race/class, path, close calls, advice)." },
			{ kind = "new", text = "Journey records Chromie Time timeline changes and notes the forced move to Midnight at level 81, which the Spotlight draft and site include." },
			{ kind = "changed", text = "Minimalist Challenger prefers the greens count saved on the level-40 journey milestone instead of only the live scan." },
			{ kind = "changed", text = "Custom forged-iron + emerald UI art pack: beveled borders with riveted corners, hammered-iron window/panel fills, riveted emerald header bar, styled buttons, active/inactive tabs, and an emerald achievement toast border, wired into the Ironward theme." },
		},
	},
	{
		version = "1.2.6",
		date = "2026-12-06",
		title = "Lock gate at 20 and clean mid-level ladder credit",
		notes = {
			{ kind = "hotfix", text = "Locking a challenge on a clean mid-level character (legal gear for the ruleset) now credits ladder tiers already reached. A level-80 Iron Team in whites gets the Iron Team ladder and shared level milestones instead of staying at 0 earned." },
			{ kind = "hotfix", text = "Achievements Rescan and login migrate repair characters stranded by the 1.2.5 empty-ladder lock. Illegal gear still starts with no backfill until the kit is legal." },
			{ kind = "hotfix", text = "Milestone unlocks no longer call SendChatMessage from login/scan (ADDON_ACTION_BLOCKED). Toast still shows; Emote/Say only post from Test announce. Guild announce removed — Blizzard does not allow addon guild chat here." },
			{ kind = "changed", text = "Above level 20, Lock challenge is hard-blocked until the selected preset's live rules pass (gear, buffs, professions, activities, healthstones). The picker lists blockers and has Rescan. Level 20 and below may still lock with soft warnings." },
		},
	},
	{
		version = "1.2.5",
		date = "2026-12-06",
		title = "No achievements without a locked challenge",
		notes = {
			{ kind = "hotfix", text = "Logging into a character without a locked challenge no longer awards ladder or milestone achievements. Unlocked alts also clear provisional backfill and revoke those false awards for that character." },
			{ kind = "hotfix", text = "Level milestones only count tiers crossed after the challenge is locked. Locking Iron Man on a level-90 alt will not instantly grant the full ladder." },
		},
	},
	{
		version = "1.2.4",
		date = "2026-12-06",
		title = "wowchallenges rules and team presets",
		notes = {
			{ kind = "new", text = "Iron Team, Green Team, and Blood Team presets (with their own Media\\Logos badges on the hub and challenge picker): party of 2-5 and dungeons allowed; raids, delves, and BGs still blocked. Healthstones allowed while a Warlock is in the party." },
			{ kind = "new", text = "Blood Team uses white/grey gear only (stricter than solo Bloodthirsty), with the same minimal-quest soft/hard flags after lock." },
			{ kind = "changed", text = "Built-in presets realigned to wowchallenges.com: Working Man is white/grey with a profession required by 21; Bloodthirsty is solo kill-leveling (no groups/dungeons/professions); Tin Man allows food buffs, healing/mana potions, and healthstones but still bans flasks/elixirs." },
			{ kind = "changed", text = "War Mode is allowed on every listed challenge. Allow PvP now means battlegrounds and arenas only." },
			{ kind = "changed", text = "Enchants are banned on the iron-style presets. Shirt and tabard quality is checked (Worgen Hunter/Rogue/Warrior starter shirt excepted)." },
			{ kind = "changed", text = "Pacifist killing blows escalate yellow then red to match wowchallenges KB thresholds. Bloodthirsty quest turn-ins warn at 5 and 10 after lock." },
			{ kind = "changed", text = "Flasks/elixirs are gated separately from potions so Tin Man can allow potions without opening flasks." },
			{ kind = "fix", text = "Challenge picker fills the PortraitFrame badge, offsets the title clear of the metal ring, packs the footer, and is draggable." },
			{ kind = "fix", text = "Settings checkboxes no longer steal clicks from neighbors: labels size to their text, and Alerts & Prices uses fixed columns." },
			{ kind = "new", text = "Characters tab Remove button drops a deleted or unused alt from the tracked list. The character you are logged into cannot be removed." },
			{ kind = "new", text = "Rules & Settings Full reset (two-step confirm) clears tracked characters, earned achievements, and this character's challenge progress. Theme and window layout stay; the challenge picker opens again." },
			{ kind = "new", text = "Milestone announcements: earning an Ironward achievement can emote (on by default), say, or guild a short line naming the challenge and achievement. Toggle under Rules & Settings → Alerts & Prices." },
			{ kind = "changed", text = "Announce lines use a raid marker for the active challenge: Green triangle, Iron skull, Working star, Bloodthirsty/Blood cross, Tin moon (Pacifist diamond, Custom square)." },
			{ kind = "changed", text = "Achievement toast follows the UI theme (Blizzard gets recessed panel chrome). The separate Gold/Emerald popup option is removed." },
			{ kind = "changed", text = "Rules & Settings rebuilt into Challenge, Alerts, Announce, Display, Appearance, Custom Rules, and Reset. Removed the duplicate Clear log; Full reset sits in its own Reset panel." },
			{ kind = "changed", text = "Changes tab section colors follow the active UI theme." },
		},
	},
	{
		version = "1.2.3",
		date = "2026-12-06",
		title = "Challenge lock, vendors, and achievement art",
		notes = {
			{ kind = "new", text = "Challenge lock: new characters pick a ruleset on login and lock it. Switching presets afterward is blocked for that character; Custom switches still work when Custom is locked in." },
			{ kind = "new", text = "Encourages registering on wowchallenges.com from level 10 for the community leaderboard (not a sponsor — that site is why Ironward exists). Overview has a WoW Challenges button; a one-time banner nudges at level 10." },
			{ kind = "new", text = "Custom achievement art for all 18 named milestones. Achievements tab and toast use Media\\Achievements\\{id}.tga; ladder tiers reuse the ruleset badge." },
			{ kind = "new", text = "Chromie Time vendor packs expanded for levels 1-90 across every campaign through Midnight, plus War Within hubs. Challenge-filtered; open merchants scan live stock first on the Gear tab." },
			{ kind = "changed", text = "Gear upgrade rows show item tooltips with equipped compare on hover, and source lines name the vendor/zone, bags, open AH page, or AH/world drop instead of Catalog." },
			{ kind = "changed", text = "Changes tab uses collapsible version cards (latest open by default). Shows the last 10 releases with feature/change/fix sections." },
			{ kind = "changed", text = "Overview log renamed to Activity Log. Overview CONTROL keeps Refresh scan, Clear log, and WoW Challenges; alert tests and profile edits stay in Rules & Settings." },
			{ kind = "changed", text = "Chat is quiet by default. Banners, sounds, the status dashboard and Activity Log carry feedback. Rules & Settings has a Chat alerts switch for warnings and achievement lines." },
			{ kind = "changed", text = "Status dashboard rebuilt: challenge badge and name, level, green/yellow/red status stripe, and up to three live warning lines. Click opens the hub; right-click opens settings." },
			{ kind = "changed", text = "Achievements tab rebuilt: flat list shell, sticky selected filter highlights, My challenge filter, section headers, and a showing count." },
			{ kind = "changed", text = "The hub portrait shows the active ruleset badge (same circular icons as the mini-HUD and minimap). Custom still uses the brand mark." },
			{ kind = "changed", text = "Weakest-slot orange highlight only shows when no slot filter is active. Hover and the Slot Overview hint explain Orange = weakest." },
			{ kind = "fix", text = "Achievement badges no longer look cut off: removed the portrait mask, rebuilt icons with padding, and gave list rows a larger icon slot." },
			{ kind = "fix", text = "Achievement icons drop white generator plates and load as TGA so the medallion sits on a transparent background in-game." },
			{ kind = "fix", text = "Empty inventory slots no longer crash Gear suggestions: IsItemIDEquipped skips nil before tonumber." },
			{ kind = "fix", text = "Gear suggestions no longer treat required level == item level as fake. Real Requires Level 70/80 items stay gated to the player's level." },
			{ kind = "fix", text = "Gear Slot Overview rows clear the scrollbar so ilvl text is not covered." },
			{ kind = "fix", text = "Gear tab Scan / History buttons no longer overlap; Test toast was removed from that row (it stays in Rules & Settings)." },
			{ kind = "fix", text = "Settings Custom Rules Clear log / Test alert buttons no longer overlap Allow Healthstones." },
			{ kind = "fix", text = "Blizzard theme inset panels tile their marble fill instead of stretching it into horizontal streaks, and use the border-only nine-slice so stock Center art cannot smear." },
			{ kind = "fix", text = "Switching away from the Blizzard theme strips leftover nine-slice atlases so GW2UI and other painted themes no longer show vertical border ribs or invisible hubs." },
			{ kind = "fix", text = "Required-level checks no longer fall back after a zeroed value and resurrect item level as Requires level N. Equipped copies also suppress the level gate." },
			{ kind = "fix", text = "Weapon proficiency uses a class table instead of CanUseItem. Paladins keep their two-hand swords; cache misses no longer mark Main Hand as disallowed." },
			{ kind = "fix", text = "Scrollbars sit inside their panels, and mouse-wheel scrolling works on the activity and achievement lists." },
			{ kind = "fix", text = "Settings checkboxes use UICheckButtonTemplate. The old UICheckBoxTemplate name crashed BuildSettings on Retail." },
			{ kind = "fix", text = "Achievements no longer error on open: SetTextColor was fed a single channel from an and/or around T()." },
			{ kind = "fix", text = "Addon failures use the Lua error handler (BugGrabber, Bugsack, or the stock error frame) instead of printing errors to chat." },
		},
	},
	{
		version = "1.2.2",
		date = "2026-12-06",
		title = "Live themes and EllesmereUI",
		notes = {
			{ kind = "new", text = "EllesmereUI theme preset: warm near-black panels, a teal accent, muted white text and bronze highlights. Auto also detects a loaded EllesmereUI." },
			{ kind = "changed", text = "UI themes now apply immediately. The hub, panels, rows, buttons, mini-HUD, banner and achievement toast restyle in place, and no /reload is needed." },
			{ kind = "fix", text = "Removed the scrollbar groove from the right edge of the Blizzard inset panels. Panels now use a mirrored copy of the left border on the right, so there is no stray vertical bar beside the content." },
		},
	},
	{
		version = "1.2.1",
		date = "2026-12-06",
		title = "Interface 12.2.0 and upgrade level checks",
		notes = {
			{ kind = "new", text = "UI themes: the hub uses the standard Blizzard Dragonflight look by default, drawn with Blizzard's own panel art (metal border, rock background, top highlight, recessed panels). Ironward, ElvUI, RealUI and GW2UI palettes are under Rules & Settings, and Auto matches a loaded ElvUI, RealUI or GW2UI. Applying a theme needs a /reload, and the hub header is laid out to clear the new title bar and inset border." },
			{ kind = "changed", text = "The TOC now supports Interface 120107 and 120200." },
			{ kind = "changed", text = "Upgrade suggestions check the live bag, Auction House, or tooltip link, so a scaled item's real required level is used instead of its base item's." },
			{ kind = "changed", text = "Wishlist records keep the required level and item link, and upgrade history marks entries above the character's level." },
			{ kind = "fix", text = "Thrifty Survivor now counts green upgrades bought at the Auction House or a vendor: the purchase itself is recorded, so the Gear tab's Track button is no longer required." },
			{ kind = "changed", text = "The Gear tab names where suggestions come from (item catalog, bags, open Auction House page, item links) and the button now reads Scan bags & AH. TSM auction data is not read." },
		},
	},
	{
		version = "1.2.0",
		date = "2026-12-06",
		title = "Account-wide achievements and characters dashboard",
		notes = {
			{ kind = "new", text = "Every ruleset now has its own level 10-90 ladder, 63 level achievements in total." },
			{ kind = "changed", text = "Ladder credit starts at the level a ruleset is first played on a character, so switching rulesets at high level does not backfill tiers. On the first load after 1.2.0, tiers already reached on your current ruleset are credited once." },
			{ kind = "new", text = "Achievements are account-wide: characters on different rulesets fill one list while each character keeps its own ruleset." },
			{ kind = "new", text = "Characters tab lists every Ironward character with level, rested XP, ruleset and last seen time." },
			{ kind = "fix", text = "Gear tab no longer errors on open; slot rows use a left-click filter instead of an unsupported frame script." },
			{ kind = "changed", text = "Earned achievement cards show which character earned them." },
		},
	},
	{
		version = "1.1.0",
		date = "2026-12-06",
		title = "Changes page and challenge badges",
		notes = {
			{ kind = "new", text = "Changes tab: version history with new features, changes, fixes and hotfixes." },
			{ kind = "new", text = "Each challenge profile has its own badge on the minimap button and the mini-HUD." },
			{ kind = "new", text = "Achievements can be reset or rescanned, and the leveling ladder now runs to level 90." },
			{ kind = "changed", text = "Gear slot rows name their slot and can be clicked to filter safe upgrades for that slot." },
			{ kind = "changed", text = "Source files moved into Lua\\ and challenge badges into Media\\Logos\\." },
		},
	},
	{
		version = "1.0.0",
		date = "2026-12-05",
		title = "First release",
		notes = {
			{ kind = "new", text = "Seven challenge profiles: Iron Man, Green Man, Tin Man, Bloodthirsty, Working Man, Pacifist and Custom." },
			{ kind = "new", text = "Gear, buff and activity scanning with warnings, a violation log and banner alerts." },
			{ kind = "new", text = "Safe upgrade tooltips with class, level, quality, socket and enchant checks." },
			{ kind = "new", text = "Control hub with Overview, Gear, Achievements and Rules & Settings tabs." },
			{ kind = "new", text = "Draggable mini-HUD with profile status, weakest slot and quick hub access." },
		},
	},
}

function Changelog:All()
	return self.entries
end

function Changelog:Latest()
	return self.entries[1]
end

function Changelog:Recent(limit)
	limit = math.max(1, math.floor(tonumber(limit) or self.MAX_SHOWN))
	local out = {}
	for index = 1, math.min(limit, #self.entries) do
		out[index] = self.entries[index]
	end
	return out
end

function Changelog:CountKinds(entry)
	local counts = { new = 0, changed = 0, fix = 0, hotfix = 0 }
	for _, note in ipairs((entry and entry.notes) or {}) do
		local key = note.kind
		if counts[key] ~= nil then
			counts[key] = counts[key] + 1
		else
			counts.changed = counts.changed + 1
		end
	end
	return counts
end

function Changelog:UpdateLabel(entry)
	local counts = self:CountKinds(entry)
	local total = counts.new + counts.changed + counts.fix + counts.hotfix
	if counts.hotfix > 0 and counts.hotfix >= math.max(counts.new, counts.fix, counts.changed) then
		return "Hotfix"
	elseif counts.new >= 2 or (counts.new >= 1 and total >= 6) then
		return "Major Update"
	elseif counts.new >= 1 then
		return "Feature Update"
	elseif (counts.fix + counts.hotfix) > 0 and counts.changed == 0 then
		return "Bugfix"
	end
	return "Update"
end

function Changelog:Summary(entry)
	local counts = self:CountKinds(entry)
	local parts = { self:UpdateLabel(entry) }
	if counts.new > 0 then
		parts[#parts + 1] = "Additional Features: " .. tostring(counts.new)
	end
	if counts.changed > 0 then
		parts[#parts + 1] = "Changes: " .. tostring(counts.changed)
	end
	local fixes = counts.fix + counts.hotfix
	if fixes > 0 then
		parts[#parts + 1] = "Bug Fixes: " .. tostring(fixes)
	end
	return table.concat(parts, " · ")
end

function Changelog:NotesForKind(entry, kind)
	local notes = {}
	for _, note in ipairs((entry and entry.notes) or {}) do
		if note.kind == kind then
			notes[#notes + 1] = note
		end
	end
	return notes
end
