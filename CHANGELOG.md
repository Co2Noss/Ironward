# Changelog

All notable changes to Ironward. The in-game **Changes** tab carries the same release highlights.

## [1.2.1] - 2026-12-06

### New

- UI themes: the hub now uses the standard Blizzard Dragonflight look by default, drawn with Blizzard's own panel art (metal window border, rock background, top highlight, recessed content panels) instead of a tinted tooltip border. **Rules & Settings** also offers Ironward, ElvUI, RealUI and GW2UI palettes, plus an Auto option that matches a loaded ElvUI, RealUI or GW2UI. Applying a theme needs a `/reload`. The hub header and panel titles are laid out to clear the new title bar and inset border.

### Changed

- The TOC now supports Interface `120107` and `120200`.
- Upgrade suggestions check the live bag, Auction House, or tooltip link, so a scaled item's real required level is used instead of its base item's.
- Wishlist records keep the required level and item link, and upgrade history marks entries above the character's level.
- The Gear tab names where its suggestions come from (item catalog, bags, the open Auction House page, item links) and the button now reads **Scan bags & AH**. TSM auction data is not read.

### Fixed

- Thrifty Survivor now counts green upgrades bought at the Auction House or a vendor. The purchase itself is recorded, so the Gear tab's **Track AH** button is no longer required.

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
