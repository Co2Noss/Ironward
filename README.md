# Ironward

[![Release](https://github.com/Co2Noss/Ironward/actions/workflows/release.yml/badge.svg)](https://github.com/Co2Noss/Ironward/actions/workflows/release.yml)
[![Discord](https://img.shields.io/badge/Discord-Join%20the%20Ironward%20Discord-5865F2?logo=discord&logoColor=white)](https://discord.gg/wyGwzUSb6k)

Ironward is a World of Warcraft **Retail** addon for self-imposed challenge runs. Pick a ruleset and Ironward watches the gear you equip, the buffs and consumables you use, and the content you enter. Warnings land on the banner, status dashboard, and Activity Log by default (optional chat alerts in **Rules & Settings**), and one hub keeps the rules, upgrades, achievements, and history together.

Ironward exists because of the community at [wowchallenges.com](https://wowchallenges.com/) — not a sponsor or affiliate. From **level 10**, register your character there to join the public challenge leaderboard.

For support and feedback, join the [Ironward Discord](https://discord.gg/wyGwzUSb6k).

## Highlights

- **Ten rulesets:** Iron Man, Iron Team, Green Man, Green Team, Tin Man, Pacifist, Working Man, Bloodthirsty, Blood Team, and Custom.
- **Challenge lock:** new characters pick a ruleset on login and lock it for that character. Custom switches still work when Custom is locked in; the account shares the achievements.
- **Account-wide achievements** with custom art for the named milestones, plus a nine-step level 10-90 ladder for each wowchallenges preset (99 ladder + named achievements).
- **Characters dashboard** with level, level cap, rested XP, ruleset, class, realm, and last-seen time for every Ironward character.
- **Gear guidance:** slot-by-slot scanning, hover tooltips with equipped compare, Chromie Time / War Within / Midnight vendor packs, live merchant scans, bags & AH suggestions, a wishlist, and a filter for the slots that need attention.
- **Status dashboard and minimap button** showing the active ruleset, level, green/yellow/red status, and live warnings.
- **UI themes:** Blizzard Dragonflight by default, with Ironward, ElvUI, RealUI, GW2UI and EllesmereUI palettes and an Auto option that follows a loaded UI addon. Themes apply instantly.
- **Changes tab** with collapsible version cards, also summarized in [CHANGELOG.md](CHANGELOG.md).
- **Auctionator support** is optional; nothing else is required.

## Requirements

- World of Warcraft Retail, Interface `120107` and `120200`.
- No required libraries. Auctionator is an optional dependency for auction price hints.

## Installation

### CurseForge

Install from [CurseForge](https://www.curseforge.com/wow/addons/ironward), or download the [latest release](https://github.com/Co2Noss/Ironward/releases/latest) from this repository.

### Manual

1. Download the [latest release zip](https://github.com/Co2Noss/Ironward/releases/latest).
2. Extract it so the addon lives at `World of Warcraft\_retail_\Interface\AddOns\Ironward\`.
3. The folder must contain `Ironward.toc` directly. Restart the client or type `/reload`.

## Quick start

1. On first login with a new character, pick a challenge and click **Lock challenge**. That ruleset stays fixed for the character.
2. Type `/iw` (or `/ironward`) to open the hub.
3. Play normally. Ironward scans equipment, buffs, and activities and warns you about violations.
4. From **level 10**, register on [wowchallenges.com](https://wowchallenges.com/) so your character appears on the community leaderboard (Overview → **WoW Challenges** copies the link).
5. Use **Gear Upgrades** to see what each slot needs and **Achievements** to follow the run.
6. If the window ends up off screen, `/iw reset` restores its position and scale.

Rulesets are locked per character after confirm. Custom still lets you tweak its switches; you cannot switch to a different preset on that character. Ladder credit starts at the level the ruleset was first played.

## Rulesets

| Ruleset | Gear | Allowed | Blocked |
| --- | --- | --- | --- |
| **Iron Man** | White and grey only; no enchants | Solo questing; War Mode | Groups, dungeons, raids, delves, BGs/arenas, professions, food buffs, potions/flasks |
| **Iron Team** | White and grey only; no enchants | Party of 2–5, dungeons, team buffs; War Mode | Raids, delves, BGs/arenas, professions, food buffs, potions/flasks |
| **Green Man** | Green or lower; no gems or enchants; ≥1 green by 20 | Solo questing; War Mode | Groups, dungeons, raids, delves, BGs/arenas, professions, food buffs, potions/flasks |
| **Green Team** | Green or lower; no enchants | Party of 2–5, dungeons, team buffs; War Mode | Raids, delves, BGs/arenas, professions, food buffs, potions/flasks |
| **Tin Man** | White and grey only; no enchants | Deaths, food buffs, healing/mana potions, healthstones; War Mode | Groups, dungeons, raids, delves, BGs/arenas, professions, elixirs/flasks |
| **Pacifist** | White and grey only; no enchants | Professions; War Mode | Killing blows, groups, dungeons, raids, delves, BGs/arenas, food buffs, potions/flasks |
| **Working Man** | White and grey only; no enchants | All professions (≥1 by level 21); War Mode | Groups, dungeons, raids, delves, BGs/arenas, food buffs, potions/flasks |
| **Bloodthirsty** | Green or lower; no enchants | Minimal quests (wowchallenges allowlist); War Mode | Groups, dungeons, raids, delves, BGs/arenas, professions, food buffs, potions/flasks |
| **Blood Team** | White and grey only; no enchants | Party of 2–5, dungeons, minimal quests; War Mode | Raids, delves, BGs/arenas, professions, food buffs, potions/flasks |
| **Custom** | Configurable quality cap | Configurable activities | Configurable activities |

Presets follow [wowchallenges.com](https://wowchallenges.com/) (including [Iron Team](https://wowchallenges.com/challangeinfo/iron-team/), [Green Team](https://wowchallenges.com/challangeinfo/green-team/), and [Blood Team](https://wowchallenges.com/challangeinfo/blood-team/)). Team healthstones are allowed while a Warlock is in the party. The Rules & Settings tab explains the active preset and lets Custom set its own quality cap and permissions.

## Achievements

Achievement records are account-wide (`IronwardDB.achievements`), so alts on different realms and rulesets contribute to the same list. The ruleset and its ladder credit stay on the character (`IronwardCharDB`).

- Each wowchallenges preset (solo and team) has level milestones at 10, 20, 30, 40, 50, 60, 70, 80, and 90, worth 5 to 60 points.
- A ladder tier counts only when the character crosses that level while the ruleset is active. Reaching 90 on one ruleset and then switching does not award the other rulesets' ladders.
- On the first load after 1.2.0, tiers already reached on the character's current ruleset are credited once.
- The remaining achievements cover close calls, no-death runs, gold, professions, and other milestones. Four old generic level milestones live in the **Legacy** category.
- **Rescan** re-checks the current character; **Reset all** clears the account's earned history and re-awards anything the current character still qualifies for.

## UI themes

Ironward uses the standard Blizzard Dragonflight look by default: the hub and its panels are drawn with Blizzard's own frame art (the metal window border, rock background, top highlight and recessed content panels used by the Blizzard panel templates), and the status dashboard and achievement toast use the native tooltip chrome. Inset panels use the thin left and right inset edge atlases from Blizzard's panel layout.

**Rules & Settings → UI theme** chooses another palette: Ironward (emerald), ElvUI, RealUI, GW2UI or EllesmereUI (warm near-black with a teal accent). Those presets use painted backdrops instead, so they stay flat and close to their host UI. **Auto** matches whichever of those UI addons is loaded. The setting is account-wide and the open hub, status dashboard, banner and toast restyle immediately; no `/reload` is needed.

## Characters dashboard

The **Characters** tab records every character that has logged in with Ironward loaded. It shows the current character first, then the rest by level, with class colour, level and cap, rested XP, ruleset, and last seen. Level and rested XP are snapshots from each character's last session, so an alt's rested bar updates the next time you log into it. Characters only appear after logging in with this version.

## Saved variables

| Variable | Scope | Contents |
| --- | --- | --- |
| `IronwardDB` | Account | Settings, window position, earned achievements, character records, changelog seen |
| `IronwardCharDB` | Per character | Ruleset, custom rules, ladder credit, log, wishlist, stats, flags, HUD position |

## Commands

| Command | Action |
| --- | --- |
| `/iw` or `/ironward` | Open or close the hub |
| `/iw reset` | Restore the hub's position and scale |

Everything else is a toggle in the hub.

## Repository layout

This repo root **is** the addon folder (`Interface\AddOns\Ironward`). Only the **Addon** block is loaded by WoW and packaged for CurseForge.

```
# --- Addon (ships) ---
Ironward.toc              Manifest + Lua load order
Lua/                      All addon source
Media/                    Logos, brand art, achievement icons

# --- Repo only (not loaded by WoW) ---
README.md                 GitHub readme
CHANGELOG.md              Release notes (also mirrored in-game)
docs/curseforge.md        CurseForge project description
tools/                    Icon rebuild scripts
.github/workflows/        Package + release automation
```

See [`tools/README.md`](tools/README.md) for the icon helpers.

## Development

There is no build step: the Lua files are loaded directly from `Ironward.toc`. For live testing, keep this repository checked out at `Interface\AddOns\Ironward` (a directory junction works too) and use `/reload` after edits.

Before committing, make sure every file parses with Lua 5.1/LuaJIT:

```sh
for f in Lua/*.lua; do luajit -e "assert(loadfile('$f'))" || exit 1; done
```

## Releasing

Releases are automated by [`.github/workflows/release.yml`](.github/workflows/release.yml).

1. Bump the version in `Ironward.toc`, `Lua/Core.lua`, `Lua/Changelog.lua`, and `CHANGELOG.md`.
2. Commit and push `main`.
3. Tag and push the tag, using the version from the TOC:

   ```sh
   version="$(sed -n 's/^## Version: *//p' Ironward.toc | tr -d '\r')"
   git tag -a "v$version" -m "Ironward $version"
   git push origin main --tags
   ```

The workflow:

- checks that the tag matches `## Version:` in `Ironward.toc`;
- packages `Ironward/` with the TOC, `Lua/`, and `Media/`;
- uploads the zip to the CurseForge project named by `## X-Curse-Project-ID` using the `CF_API_KEY` repository secret, tagged with every Interface version in the TOC that CurseForge recognizes;
- creates a GitHub release with the zip attached and the matching changelog section.

Every publication run must be a tag: the workflow refuses to upload or create a release from a branch. Run the workflow manually on `main` for a package-only dry run. To retry a CurseForge upload, dispatch the workflow against the release tag; the API does not deduplicate files, so delete a duplicate in the author dashboard if an earlier attempt actually succeeded. The CurseForge token is an author API token and is never stored in the repository.

The upload API cannot change the project's Main File or description, so finish each release in the CurseForge author dashboard:

1. Confirm the new file is the project's **Main File**; CurseForge promotes the newest approved release automatically.
2. Paste [`docs/curseforge.md`](docs/curseforge.md) into the project **Description** with the dashboard's **Markdown** editor selected.

The description includes the Discord invite for support and feedback.

## Support & feedback

Need help with a run, found a bug, or want to suggest a change? Join the [Ironward Discord](https://discord.gg/wyGwzUSb6k) for support and feedback.

You can also open an issue on [GitHub](https://github.com/Co2Noss/Ironward). When reporting an addon error, enable `/console scriptErrors 1`, reproduce it, and include the full error and your Interface version.
