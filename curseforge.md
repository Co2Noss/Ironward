# Ironward

**Ironward** is a World of Warcraft **Retail** addon for self-imposed challenge runs. Pick a ruleset and Ironward watches the gear you equip, the buffs and consumables you use, and the content you enter. Warnings reach you in chat and on screen before a shortcut turns into a broken run, and one hub keeps the rules, upgrades, achievements, and history together.

## Highlights

- **Seven rulesets:** Iron Man, Green Man, Tin Man, Pacifist, Working Man, Bloodthirsty, and a fully configurable Custom ruleset.
- **Rulesets are per character.** Each character chooses its own challenge; the account shares the achievements.
- **Account-wide achievements.** Every character on every realm fills one list, and earned cards show which character earned them.
- **81 achievements**, including a nine-step level 10-90 ladder for each of the seven rulesets (63 ladder achievements).
- **Characters dashboard** with level, level cap, rested XP, ruleset, class, realm, and last-seen time for every Ironward character.
- **Gear guidance:** slot-by-slot scanning, safe-upgrade tooltips with live item-link required-level checks, a wishlist, and a filter for the slots that need attention.
- **Mini-HUD and minimap button** showing the active ruleset, weakest slot, and warning count.
- **UI themes:** Blizzard Dragonflight by default, with Ironward, ElvUI, RealUI, and GW2UI palettes, plus an Auto option that follows a loaded UI addon.
- **Changes tab** with the version history.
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

Switching rulesets on a character is allowed, but ladder credit starts at the level the new ruleset was first played. Tiers reached on the old ruleset do not backfill the new one.

## Installation

**CurseForge app:** search for **Ironward** and install it, or use the **Install** button on this project.

**Manual:**

1. Download the latest file for Ironward.
2. Extract it so the addon lives at `World of Warcraft\_retail_\Interface\AddOns\Ironward\`.
3. The folder must contain `Ironward.toc` directly. Restart the client or type `/reload`.

## Quick start

1. Type `/iw` (or `/ironward`) to open the hub.
2. Open **Rules & Settings**, choose a ruleset, and confirm it for this character.
3. Play normally. Ironward scans equipment, buffs, and activities and warns you about violations.
4. Use **Gear Upgrades** to see what each slot needs and **Achievements** to follow the run.
5. If the window ends up off screen, `/iw reset` restores its position and scale.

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
- [Ironward Discord](https://discord.gg/wyGwzUSb6k)
