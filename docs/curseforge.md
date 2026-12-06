# Ironward

**Ironward** is a World of Warcraft **Retail** addon for self-imposed challenge runs. Pick a ruleset and Ironward watches the gear you equip, the buffs and consumables you use, and the content you enter. Warnings land on the banner, status dashboard, and Activity Log by default (optional chat alerts in **Rules & Settings**), and one hub keeps the rules, upgrades, achievements, and history together.

Ironward exists because of the community at [wowchallenges.com](https://wowchallenges.com/) — not a sponsor or affiliate. From **level 10**, register your character there to join the public challenge leaderboard.

## Highlights

- **Seven rulesets:** Iron Man, Green Man, Tin Man, Pacifist, Working Man, Bloodthirsty, and a fully configurable Custom ruleset.
- **Challenge lock:** new characters pick a ruleset on login and lock it for that character. Custom switches still work when Custom is locked in; the account shares the achievements.
- **Account-wide achievements** with custom art for the named milestones, plus a nine-step level 10-90 ladder for each ruleset (81 achievements total).
- **Characters dashboard** with level, level cap, rested XP, ruleset, class, realm, and last-seen time for every Ironward character.
- **Gear guidance:** slot-by-slot scanning, hover tooltips with equipped compare, Chromie Time / War Within / Midnight vendor packs, live merchant scans, bags & AH suggestions, a wishlist, and a filter for the slots that need attention.
- **Status dashboard and minimap button** showing the active ruleset, level, green/yellow/red status, and live warnings.
- **UI themes:** Blizzard Dragonflight by default, with Ironward, ElvUI, RealUI, GW2UI and EllesmereUI palettes and an Auto option that follows a loaded UI addon. Themes apply instantly.
- **Changes tab** with collapsible version cards.
- **Auctionator support** is optional; nothing else is required.

## Rulesets

| Ruleset | Gear | Allowed | Blocked |
| --- | --- | --- | --- |
| **Iron Man** | White and grey only | Soloing and questing | Groups, dungeons, raids, scenarios, PvP, professions, food, potions |
| **Green Man** | Green (Uncommon) or lower; no gems, sockets, or enchants | Soloing and questing; a green item must be equipped before level 20 | Groups, dungeons, raids, scenarios, PvP, professions, food, potions |
| **Tin Man** | White and grey only; no sockets, gems, or enchants | Soloing and questing | Groups, dungeons, raids, scenarios, PvP, professions, food, potions |
| **Pacifist** | White and grey only | Professions, soloing and questing | Killing blows, groups, dungeons, raids, scenarios, PvP, food, potions |
| **Working Man** | Green or lower | Professions, food, potions, soloing and questing | Groups, dungeons, raids, scenarios, PvP |
| **Bloodthirsty** | Green or lower | PvP, groups, dungeons, professions, food, potions, healthstones | Raids, scenarios |
| **Custom** | Configurable quality cap | Configurable activities | Configurable activities |

Rulesets lock per character after confirm. Custom still lets you tweak its switches; you cannot switch to a different preset on that character. Ladder credit starts at the level the ruleset was first played.

## Installation

**CurseForge app:** search for **Ironward** and install it, or use the **Install** button on this project.

**Manual:**

1. Download the latest file for Ironward.
2. Extract it so the addon lives at `World of Warcraft\_retail_\Interface\AddOns\Ironward\`.
3. The folder must contain `Ironward.toc` directly. Restart the client or type `/reload`.

## Quick start

1. On first login with a new character, pick a challenge and click **Lock challenge**. That ruleset stays fixed for the character.
2. Type `/iw` (or `/ironward`) to open the hub.
3. Play normally. Ironward scans equipment, buffs, and activities and warns you about violations.
4. From **level 10**, register on [wowchallenges.com](https://wowchallenges.com/) so your character appears on the community leaderboard (Overview → **WoW Challenges** copies the link).
5. Use **Gear Upgrades** to see what each slot needs and **Achievements** to follow the run.
6. If the window ends up off screen, `/iw reset` restores its position and scale.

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

- [GitHub repository](https://github.com/Co2Noss/Ironward)
- [Changelog](https://github.com/Co2Noss/Ironward/blob/main/CHANGELOG.md)
