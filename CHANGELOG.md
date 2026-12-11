# Changelog

All notable changes to Ironward. The in-game **Changes** tab carries the same release highlights.

## [1.2.7] - 2026-12-06

Hub chrome matches the site mockups.

### Changed

- **Ironward (Emerald)** theme retuned to the charcoal + emerald mockup palette with flat 1px panels. New installs default to this theme; other presets unchanged.
- Overview layout: Active Challenge and Character side by side, Activity Log and Control below. Challenge badge on the Active panel; warnings under Character stats.
- Challenge picker rows show ruleset logos; **Lock challenge** uses a gold accent CTA.
- Status HUD and achievement toast restyled to match the site cards.
- Green Man (require green by 20) yellow-flags from level 10 with no Uncommon equipped — the wowchallenges leaderboard level — instead of waiting until 15. Still red at 20+.
- **Clad in Emerald:** fill every gear slot with Uncommon in Green Man (shirt and tabard excluded; 2H/ranged waives off-hand).
- **Potion of Shrouding** (Westfall quest potion) no longer red-flags potion bans — allowed by wowchallenges.
- Green-by-20 yellow no longer false-fires when Uncommons are equipped (inventory quality API + stable caution text).
- Tooltip upgrade lines compare the `Item Level` the tooltip shows, not a second API read. Bare item links no longer produce a false upgrade (a +303 ilvl upgrade on a 71 vs 59 helm).
- Bag/compare tooltips mark Rare/Epic as **DISALLOWED** on Green Man. Quality takes the highest of link color, `GetItemQualityByID`, GetItemInfo, and painted name color (early white defaults no longer hide blues as Common upgrades). Bag UI hooks `SetBagItem` and annotates next frame.
- Removed milestone Emote/Say announce (and `/iw probechat`). Outdoor chat needs a hardware click Blizzard will not let addons fake; toast-only unlocks stay.
- Rules & Settings retiled: Challenge | Alerts | Interface on top, Custom Rules + Reset below (Display and Appearance merged after Announce left a hole).
- Performance tune-up: single CheckAll owner on login/level-up, targeted UI refresh for bag/AH/item-info/money, ItemFromLink cache, catalog suggestion memo, cheaper healthstone bag scan.
- Green-by-20 no longer logs a false red when equipped item links or inventory quality are not ready yet (login/reload/zone). Warning reason no longer embeds the current level.
- **Minimalist Challenger** only unlocks when inventory quality is live (login greenCount race). A one-time migrate clears a false unlock on this character when a live scan shows more than 3 greens — no Rescan revoke path, no full reset.
- XP-buff scan no longer flags **Grand Expedition Yak** (and similar): the old `"xp"` substring matched inside “Expedition”.
- **Journey** tab: locked-run zone path, level marks, and /played for Spotlight exports (no loot/gold clutter). **Minimalist Challenger** still uses greens stamped on level milestones.
- Site **Spotlight** page: paste Journey JSON for a wowchallenges-style interview draft (names, /played, race/class, path, close calls, advice prompts).
- Journey records **Chromie Time** timeline changes (campaign on/off, current timeline) and notes the forced move to Midnight at level 81, which the Spotlight draft and site include.
- Custom forged-iron + emerald UI art pack (`Ironward/Media/UI/`): beveled borders with riveted corners, hammered-iron window/panel fills, riveted emerald header bar, styled buttons, active/inactive tabs, and an emerald achievement toast border, wired into the Ironward theme.

## [1.2.6] - 2026-12-06

Lock gate at 20 and clean mid-level ladder credit.

### Hotfix

- Locking a challenge on a clean mid-level character (legal gear for the ruleset) now credits ladder tiers already reached. A level-80 Iron Team in whites gets the Iron Team ladder and shared level milestones instead of staying at 0 earned.
- Achievements **Rescan** and login migrate repair characters stranded by the 1.2.5 empty-ladder lock. Illegal gear still starts with no backfill until the kit is legal.
- Milestone unlocks no longer call `SendChatMessage` from login/scan (`ADDON_ACTION_BLOCKED`). Toast still shows; Emote/Say only post from **Test announce**. Guild announce removed — Blizzard does not allow addon guild chat here.
- Above level 20, **Lock challenge** is hard-blocked until the selected preset’s live rules pass (gear, buffs, professions, activities, healthstones). The picker lists blockers and has **Rescan**. Level 20 and below may still lock with soft warnings.

## [1.2.5] - 2026-12-06

No achievements without a locked challenge.

### Hotfix

- Logging into a character without a locked challenge no longer awards ladder or milestone achievements. Unlocked alts also clear provisional backfill and revoke those false awards for that character.
- Level milestones only count tiers crossed after the challenge is locked. Locking Iron Man on a level-90 alt will not instantly grant the full ladder.

## [1.2.4] - 2026-12-06

wowchallenges rules and team presets.

### New

- **Iron Team**, **Green Team**, and **Blood Team** presets (with their own `Media\Logos` badges on the hub and challenge picker): party of 2–5 and dungeons allowed; raids, delves, and BGs still blocked. Healthstones are allowed while a Warlock is in the party.
- **Blood Team** uses white/grey gear only (stricter than solo Bloodthirsty), with the same minimal-quest soft/hard flags after lock.
- Characters tab **Remove** button drops a deleted or unused alt from the tracked list. The character you are logged into cannot be removed.
- Rules & Settings **Full reset** (two-step confirm) clears tracked characters, earned achievements, and this character's challenge progress. Theme and window layout stay; the challenge picker opens again.
- **Milestone announcements:** earning an Ironward achievement can emote (on by default), say, or guild a short line naming the challenge and achievement. Toggle under Rules & Settings → Announce.

### Changed

- Built-in presets realigned to [wowchallenges.com](https://wowchallenges.com/): **Working Man** is white/grey with a profession required by 21; **Bloodthirsty** is solo kill-leveling (no groups/dungeons/professions); **Tin Man** allows food buffs, healing/mana potions, and healthstones but still bans flasks/elixirs.
- **War Mode** is allowed on every listed challenge. Allow PvP now means battlegrounds and arenas only.
- Enchants are banned on the iron-style presets. Shirt and tabard quality is checked (Worgen Hunter/Rogue/Warrior starter shirt excepted).
- Pacifist killing blows escalate yellow then red to match wowchallenges KB thresholds. Bloodthirsty quest turn-ins warn at 5 and 10 after lock.
- Flasks/elixirs are gated separately from potions so Tin Man can allow potions without opening flasks.
- Announce lines use a raid marker for the active challenge: Green triangle, Iron skull, Working star, Bloodthirsty/Blood cross, Tin moon (Pacifist diamond, Custom square).
- Achievement toast follows the UI theme (Blizzard gets recessed panel chrome). The separate Gold/Emerald popup option is removed.
- Rules & Settings rebuilt into Challenge, Alerts, Announce, Display, Appearance, Custom Rules, and Reset. Removed the duplicate Clear log; Full reset sits in its own Reset panel.
- Changes tab section colors follow the active UI theme.

### Fixed

- Challenge picker fills the PortraitFrame badge, offsets the title clear of the metal ring, packs the footer, and is draggable.
- Settings checkboxes no longer steal clicks from neighbors: labels size to their text, and settings panels use fixed columns.

## [1.2.3] - 2026-12-06

Challenge lock, vendors, and achievement art.

### New

- **Challenge lock:** new characters pick a ruleset on login and lock it for that character. Switching presets afterward is blocked; Custom rule switches still work when Custom is locked in. Characters that already have Ironward history keep their current ruleset and lock automatically.
- Encourages registering on [wowchallenges.com](https://wowchallenges.com/) from **level 10** for the community leaderboard (**not a sponsor** — that site is why Ironward exists). Overview → **WoW Challenges** copies the link; a one-time banner nudges at level 10.
- **Custom achievement art** for all 18 named milestones (`Media\Achievements\{id}.tga`). The Achievements tab and toast use them; ladder tiers reuse the ruleset badge. White generator plates are stripped so badges sit on a transparent background.
- **Chromie Time vendor packs (1–90):** every Chromie campaign through Dragonflight, plus War Within and Midnight hub vendors. Detects Chromie Time, filters to your challenge, and scans live merchant stock (open-vendor upgrades sort first on Gear).

### Changed

- Gear upgrade rows show item tooltips with equipped compare on hover; source lines name the vendor/zone, bags, open AH page, or AH/world drop instead of "Catalog".
- **Changes** tab uses collapsible version cards (latest open by default), capped at the last 10 releases, with Additional Features / Changes / Bug Fixes sections.
- Achievements tab rebuilt with a flat list shell, sticky selected filter highlights, **My challenge**, section headers, and a showing count.
- Overview **Violation Log** renamed to **Activity Log** (warnings, challenge changes and achievements).
- Overview **CONTROL** keeps only Refresh scan, Clear log, and WoW Challenges. Test alert, Test toast, and Change profile live under Rules & Settings.
- Chat output is quiet by default: banners, sounds, the status dashboard, and Activity Log carry routine feedback. **Rules & Settings → Chat alerts** opts warnings and achievement toasts back into chat.
- Status dashboard rebuilt: challenge badge and name, level, green/yellow/red status, and live warning lines.

### Fixed

- Empty inventory slots no longer crash Gear suggestions (`tonumber` on nil from `GetInventoryItemID`).
- Gear suggestions keep real **Requires Level** gates even when that number matches item level (so level-70/80 greens are not offered to low-level characters).
- Gear Slot Overview rows clear the scrollbar so ilvl text is not covered; weakest-slot orange only shows when no filter is active, with hover/hint text explaining it.
- Gear tab Scan / History buttons no longer overlap; Test toast was removed from that row (it stays in Rules & Settings).
- Settings **Custom Rules** Clear log / Test alert buttons no longer overlap Allow Healthstones.
- Blizzard theme inset panels tile their marble fill instead of stretching it into horizontal streaks; stock Center art is suppressed so it cannot smear.
- Switching away from the Blizzard theme strips leftover nine-slice atlases so GW2UI and other painted themes no longer show vertical border ribs or an invisible hub.
- Required-level checks no longer fall back after a zeroed value and resurrect item level as **Requires level N**. Equipped copies also suppress that gate.
- Weapon checks use a class proficiency table instead of `CanUseItem`, so Paladin two-hand swords are no longer marked disallowed on cache misses.
- Scrollbars sit inside their panels; mouse-wheel scrolling works on activity and achievement lists.
- Hub portrait shows the active ruleset badge (same circular icons as the mini-HUD and minimap). Custom still uses the brand mark.
- Settings checkboxes use `UICheckButtonTemplate` so Retail no longer crash `BuildSettings` on the missing `UICheckBoxTemplate` name.
- Achievements no longer error on open from `SetTextColor` getting a single color channel.
- Selected filters keep their highlight after mouse-out instead of snapping back to idle colors.
- Addon failures route through the Lua error handler (BugGrabber/Bugsack or the stock error frame) instead of red chat lines.

## [1.2.2] - 2026-12-06

### New

- **EllesmereUI** theme preset: warm near-black panels, a teal accent, muted white text and bronze highlights. **Auto** also detects a loaded EllesmereUI.

### Changed

- UI themes now apply immediately. The hub, panels, rows, buttons, mini-HUD, banner and achievement toast restyle in place, and no `/reload` is needed.

### Fixed

- Removed the scrollbar groove from the right edge of the Blizzard inset panels. Panels now use a mirrored copy of the left border on the right, so there is no stray vertical bar beside the content.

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
