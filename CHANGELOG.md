# Changelog

All notable changes to Ironward. The in-game **Changes** tab carries the same release highlights.

## [1.2.0] - 2026-12-06

### New

- Every ruleset now has its own level 10-90 ladder: 63 level achievements in total.
- Achievements are account-wide. Characters on different rulesets and realms fill one list while each character keeps its own ruleset.
- Characters tab lists every Ironward character with level, rested XP, ruleset and last seen time.

### Changed

- Ladder credit starts at the level a ruleset is first played on a character, so switching rulesets at high level does not backfill tiers. On the first load after 1.2.0, tiers already reached on your current ruleset are credited once.
- Earned achievement cards show which character earned them.
- Achievement rows are created as they are needed, and the list refreshes once per batch.

### Fixed

- Gear tab no longer errors on open. Slot rows use a left-click filter instead of an unsupported frame script, and a failed build shows a message in the panel.

## [1.1.0] - 2026-12-06

### New

- Changes tab: version history with new features, changes, fixes and hotfixes.
- Each challenge profile has its own badge on the minimap button and the mini-HUD.
- Achievements can be reset or rescanned, and the leveling ladder runs to level 90.

### Changed

- Gear slot rows name their slot and can be clicked to filter safe upgrades for that slot.
- Source files moved into `Lua\` and challenge badges into `Media\Logos\`.

## [1.0.0] - 2026-12-05

### New

- Seven challenge profiles: Iron Man, Green Man, Tin Man, Bloodthirsty, Working Man, Pacifist and Custom.
- Gear, buff and activity scanning with warnings, a violation log and banner alerts.
- Safe upgrade tooltips with class, level, quality, socket and enchant checks.
- Control hub with Overview, Gear, Achievements and Rules & Settings tabs.
- Draggable mini-HUD with profile status, weakest slot and quick hub access.
