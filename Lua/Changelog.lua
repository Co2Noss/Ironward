-- Ironward changelog.
-- Version history shown in the hub's Changes tab. Entries are newest first and
-- are data only; the UI renders them. Kinds: new, changed, fix, hotfix.

local _, IW = ...

local Changelog = {}
IW.Changelog = Changelog

Changelog.kinds = {
	new = { label = "NEW", color = "7dffb0" },
	changed = { label = "CHANGED", color = "8fbf8f" },
	fix = { label = "FIX", color = "ffd76a" },
	hotfix = { label = "HOTFIX", color = "ff9a6a" },
}

Changelog.entries = {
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
