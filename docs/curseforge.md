# Ironward

**Ironward** is a World of Warcraft **Retail** addon for self-imposed challenge runs. Pick a ruleset, lock it to the character, and Ironward watches the gear you equip, the buffs and consumables you use, and the content you enter. Warnings land on the banner, status dashboard, and Activity Log by default (optional chat alerts in **Rules & Settings**), and one hub keeps the rules, upgrades, achievements, and history together.

Above **level 20**, **Lock challenge** stays disabled until the selected preset’s live rules pass — strip illegal gear, clear forbidden buffs, leave a blocked group/instance, then **Rescan**. Level 20 and below may still lock with soft warnings.

Ironward exists because of the community at [wowchallenges.com](https://wowchallenges.com/) — not a sponsor or affiliate. From **level 10**, register your character there to join the public challenge leaderboard.

## Screenshots

Hub, challenge picker, achievements, status dashboard, and achievement toast (demo names):

![Hub overview](https://raw.githubusercontent.com/Co2Noss/Ironward/main/site/assets/hub-overview.png)

![Challenge picker](https://raw.githubusercontent.com/Co2Noss/Ironward/main/site/assets/challenge-picker.png)

![Achievements](https://raw.githubusercontent.com/Co2Noss/Ironward/main/site/assets/achievements.png)

![Status dashboard](https://raw.githubusercontent.com/Co2Noss/Ironward/main/site/assets/status-hud.png)

![Achievement toast](https://raw.githubusercontent.com/Co2Noss/Ironward/main/site/assets/toast.png)

More on the [project site](https://co2noss.github.io/Ironward/#screens).

## Highlights

- **Ten rulesets:** Iron Man, Iron Team, Green Man, Green Team, Tin Man, Pacifist, Working Man, Bloodthirsty, Blood Team, and Custom.
- **Challenge lock:** new characters pick a ruleset on login and lock it for that character. Above level 20, Lock needs a clean rules check; Custom switches still work when Custom is locked in; the account shares the achievements.
- **Account-wide achievements** with custom art for the named milestones, plus a nine-step level 10–90 ladder for each wowchallenges preset. Clean mid-level locks credit ladder tiers already reached; unlocked alts earn nothing.
- **Characters dashboard** with level, level cap, rested XP, ruleset, class, realm, and last-seen time for every Ironward character.
- **Gear guidance:** slot-by-slot scanning, hover tooltips with equipped compare, Chromie Time / War Within / Midnight vendor packs, live merchant scans, bags & AH suggestions, a wishlist, and a filter for the slots that need attention.
- **Status dashboard and minimap button** showing the active ruleset, level, green/yellow/red status, and live warnings.
- **UI themes:** Ironward (Emerald) charcoal + emerald by default, plus Blizzard Dragonflight, ElvUI, RealUI, GW2UI, and EllesmereUI. Auto follows a loaded UI addon. Themes apply instantly.
- **Changes tab** with collapsible version cards.
- **Auctionator support** is optional; nothing else is required.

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

Presets follow [wowchallenges.com](https://wowchallenges.com/) (including [Iron Team](https://wowchallenges.com/challangeinfo/iron-team/), [Green Team](https://wowchallenges.com/challangeinfo/green-team/), and [Blood Team](https://wowchallenges.com/challangeinfo/blood-team/)). Team healthstones are allowed while a Warlock is in the party. Rulesets lock per character after confirm. Custom still lets you tweak its switches; you cannot switch to a different preset on that character.

## Installation

**CurseForge app:** search for **Ironward** and install it, or use the **Install** button on this project.

**Manual:**

1. Download the latest file for Ironward.
2. Extract it so the addon lives at `World of Warcraft\_retail_\Interface\AddOns\Ironward\`.
3. The folder must contain `Ironward.toc` directly. Restart the client or type `/reload`.

## Quick start

1. On first login with a new character, pick a challenge. **Decide later** keeps a provisional ruleset with no achievements.
2. Click **Lock challenge**. Above **level 20**, Lock stays disabled until that preset’s live rules are clean — then **Rescan**. Level 20 and below may lock even with soft warnings.
3. Type `/iw` (or `/ironward`) to open the hub.
4. Play normally. Ironward scans equipment, buffs, and activities and warns you about violations.
5. From **level 10**, register on [wowchallenges.com](https://wowchallenges.com/) so your character appears on the community leaderboard (Overview → **WoW Challenges** copies the link).
6. Use **Gear Upgrades** to see what each slot needs and **Achievements** to follow the run.
7. If the window ends up off screen, `/iw reset` restores its position and scale.

## Commands

| Command | Action |
| --- | --- |
| `/iw` or `/ironward` | Open or close the hub |
| `/iw reset` | Restore the hub's position and scale |

Everything else is a toggle in the hub.

## Requirements

- World of Warcraft Retail, Interface `120107` and `120200` (patch 12.1.7 and 12.2.0).
- No required libraries. Auctionator is an optional dependency for auction price hints.

## Support & feedback

Join the [Ironward Discord](https://discord.gg/wyGwzUSb6k) for support, bug reports, and feedback. You can also [open an issue](https://github.com/Co2Noss/Ironward/issues) on GitHub.

When reporting an addon error, enable `/console scriptErrors 1`, reproduce it, and include the full error and your Interface version.

## Links

- [Project site](https://co2noss.github.io/Ironward/)
- [GitHub repository](https://github.com/Co2Noss/Ironward)
- [Changelog](https://github.com/Co2Noss/Ironward/blob/main/CHANGELOG.md)
