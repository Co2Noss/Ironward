<p align="center">
  <img src="site/assets/logo.png" alt="Ironward" width="180">
</p>

<h1 align="center">Ironward</h1>

<p align="center"><strong>Challenge guard for WoW Retail.</strong></p>

<p align="center">Version 1.2.5</p>

> **v1.2.5 — Hotfix.** Achievements no longer award on characters without a locked challenge. Logging a high-level alt with the addon enabled will not dump the ladder into your account. Feedback welcome on [Discord](https://discord.gg/wyGwzUSb6k) or [GitHub issues](https://github.com/Co2Noss/Ironward/issues).

<p align="center">
  Pick a ruleset, lock it to the character, and Ironward watches gear, buffs, consumables, and content.<br>
  Built for the community at <a href="https://wowchallenges.com/">wowchallenges.com</a> — not a sponsor or affiliate.
</p>

<p align="center">
  <a href="https://github.com/Co2Noss/Ironward"><img src="https://img.shields.io/github/stars/Co2Noss/Ironward?style=for-the-badge&label=GitHub%20Stars%20%E2%AD%90&logo=github&color=yellow" alt="GitHub Stars"></a>
  <a href="https://www.curseforge.com/wow/addons/ironward"><img src="https://cf.way2muchnoise.eu/full_1854308_Downloads.svg?badge_style=for_the_badge" alt="CurseForge Downloads"></a>
  <a href="https://github.com/Co2Noss/Ironward/releases"><img src="https://img.shields.io/badge/version-1.2.5-2ecf6a?style=for-the-badge" alt="Version 1.2.5"></a>
  <a href="https://discord.gg/wyGwzUSb6k"><img src="https://img.shields.io/badge/Discord-Join%20Server-5865F2?style=for-the-badge&logo=discord&logoColor=white" alt="Join Discord"></a>
</p>

## What's new in 1.2.5

- **No awards without a lock:** unlocked / “decide later” characters do not earn ladder or milestone achievements.
- **Provisional cleanup:** logging an unlocked alt clears false ladder backfill and revokes those awards for that character.
- **Level milestones after lock only:** locking Iron Man on a level-90 alt will not instantly grant the full ladder.

## Download

[![CurseForge](https://img.shields.io/badge/CurseForge-FF784D?style=for-the-badge&logo=curseforge&logoColor=white)](https://www.curseforge.com/wow/addons/ironward)
[![GitHub](https://img.shields.io/badge/GitHub-121013?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Co2Noss/Ironward)
[![GitHub Release](https://img.shields.io/badge/GitHub%20Release-121013?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Co2Noss/Ironward/releases)

Install from CurseForge, from the GitHub release, or copy this repository root into `World of Warcraft/_retail_/Interface/AddOns/Ironward` so `Ironward.toc` sits in that folder.

Features, rulesets, themes, and commands: **[co2noss.github.io/Ironward](https://co2noss.github.io/Ironward/)**.

## Community

[![Issues](https://img.shields.io/badge/GitHub%20Issues-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Co2Noss/Ironward/issues)
[![Discord](https://img.shields.io/badge/Discord-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/wyGwzUSb6k)

Reproducible bugs go to [GitHub issues](https://github.com/Co2Noss/Ironward/issues). You can also join the [Discord server](https://discord.gg/wyGwzUSb6k) for support and feedback.

## Donate

[![PayPal](https://img.shields.io/badge/PayPal-00457C?style=for-the-badge&logo=paypal&logoColor=white)](http://paypal.me/Co2Noss)
[![Ko-fi](https://img.shields.io/badge/Ko--fi-F16061?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/co2noss)
[![GitHub Sponsors](https://img.shields.io/badge/GitHub%20Sponsors-EA4AAA?style=for-the-badge&logo=githubsponsors&logoColor=white)](https://github.com/sponsors/Co2Noss)

Ironward watches your challenge run so you can focus on playing it.

## AI

Ironward was made with AI. Pull requests on GitHub can use AI too. You own what you send. It still has to be your work, or work you have the right to send, and the license still applies. Every pull request is checked strictly before it is merged.

## Requirements

World of Warcraft Retail, Interface `120107` and `120200`. No required libraries. Auctionator is optional for auction price hints.

## Quick start

1. On first login with a new character, pick a challenge and click **Lock challenge**.
2. Type `/iw` (or `/ironward`) to open the hub.
3. Play normally. Ironward scans equipment, buffs, and activities.
4. From **level 10**, register on [wowchallenges.com](https://wowchallenges.com/) (Overview → **WoW Challenges**).
5. Use **Gear Upgrades** and **Achievements** to follow the run.
6. If a window ends up off screen, `/iw reset` restores position and scale.

## Rulesets

| Ruleset | Gear | Allowed | Blocked |
| --- | --- | --- | --- |
| **Iron Man** | White/grey; no enchants | Solo questing; War Mode | Groups, dungeons, raids, delves, BGs, professions, food, potions |
| **Iron Team** | White/grey; no enchants | Party 2–5, dungeons; War Mode | Raids, delves, BGs, professions, food, potions |
| **Green Man** | Green or lower; ≥1 green by 20 | Solo questing; War Mode | Groups, dungeons, raids, delves, BGs, professions, food, potions |
| **Green Team** | Green or lower | Party 2–5, dungeons; War Mode | Raids, delves, BGs, professions, food, potions |
| **Tin Man** | White/grey | Deaths, food, pots, healthstones; War Mode | Groups, dungeons, raids, delves, BGs, professions, flasks |
| **Pacifist** | White/grey | Professions; War Mode | Killing blows, groups, dungeons, raids, delves, BGs, food, potions |
| **Working Man** | White/grey | All professions (≥1 by 21); War Mode | Groups, dungeons, raids, delves, BGs, food, potions |
| **Bloodthirsty** | Green or lower | Minimal quests; War Mode | Groups, dungeons, raids, delves, BGs, professions, food, potions |
| **Blood Team** | White/grey | Party 2–5, dungeons, minimal quests; War Mode | Raids, delves, BGs, professions, food, potions |
| **Custom** | Configurable | Configurable | Configurable |

Presets follow [wowchallenges.com](https://wowchallenges.com/). Team healthstones are allowed while a Warlock is in the party.

## Commands

| Command | Action |
| --- | --- |
| `/iw` or `/ironward` | Open or close the hub |
| `/iw reset` | Restore hub position and scale |

## Repository layout

This repo root **is** the addon folder (`Interface\AddOns\Ironward`). Only the addon block is packaged for CurseForge.

```
# --- Addon (ships) ---
Ironward.toc
Lua/
Media/

# --- Repo only ---
README.md
CHANGELOG.md
docs/curseforge.md
site/                     GitHub Pages site
.github/workflows/
tools/
```

## Releasing

Releases are automated by [`.github/workflows/release.yml`](.github/workflows/release.yml).

1. Bump the version in `Ironward.toc`, `Lua/Core.lua`, `Lua/Changelog.lua`, and `CHANGELOG.md`.
2. Commit and push `main`.
3. Tag and push:

   ```sh
   version="$(sed -n 's/^## Version: *//p' Ironward.toc | tr -d '\r')"
   git tag -a "v$version" -m "Ironward $version"
   git push origin main --tags
   ```

After CurseForge picks up the file, confirm **Main File** in the author dashboard and paste [`docs/curseforge.md`](docs/curseforge.md) into the project description if needed.

The site deploys from `site/` via [`.github/workflows/pages.yml`](.github/workflows/pages.yml) on pushes to `main`.

## Support & feedback

Join the [Ironward Discord](https://discord.gg/wyGwzUSb6k), or open an issue on [GitHub](https://github.com/Co2Noss/Ironward/issues). When reporting an addon error, enable `/console scriptErrors 1`, reproduce it, and include the full error and your Interface version.
