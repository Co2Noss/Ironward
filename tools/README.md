# Tools (not shipped with the addon)

Dev helpers for icons and site mockups. Safe to ignore when installing Ironward in `Interface\AddOns\`.

| Script | Purpose |
| --- | --- |
| `render_site_shots.py` | Pillow mockups of the hub / picker / HUD / toast → `screenshots/` and `site/assets/` |
| `clean_curseforge_logo.py` | Knock out studio plate from Gemini logo sources |
| `extract_achievement_icons.py` | Crop badge sheets into `Ironward/Media/Achievements/` |
| `finalize_achievement_icons.py` | Pad / knock out backdrop on regenerated badges |
| `fix_achievement_alpha.py` | Circular alpha cleanup on achievement badges |

## Site screenshots method

Reuse this for another addon:

1. Define palette + layout sizes (panel, text, accents).
2. Draw rounded panels / rows / buttons with `ImageDraw`.
3. Composite real addon art (logo, ruleset badges, achievement icons) with `alpha_composite`.
4. Use demo names/copy only.
5. Export PNG to `screenshots/` and/or `site/assets/`.

```sh
python tools/render_site_shots.py
```
