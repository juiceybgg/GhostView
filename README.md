# GhostView

A VHOLUME mod to keep leaderboard ghosts and watch them back, one at a time or two side by side.

[Download 1.6.1](https://github.com/juiceybgg/GhostView/releases/download/v1.6.1/GhostView-1.6.1.zip)

[Watch the video](https://www.youtube.com/watch?v=wmOX39o_W3o) (install, what it does, uninstall).

For VHOLUME Steam build <!-- build -->27527208<!-- /build -->, Windows. [Older versions](https://github.com/juiceybgg/GhostView/releases)

This is a beta. It works for me, but there may still be issues. If something breaks, open an issue and say what you did. What changed in each version: [CHANGELOG](CHANGELOG.md). Known issues: [issues](https://github.com/juiceybgg/GhostView/issues).

## What it does

- Keep ghosts. Load a ghost from the leaderboard and click "keep ghost" (under SHARE / IMPORT). The game deletes downloaded ghosts when it starts, kept ones stay. Works on workshop maps too.
- Watch one ghost, or two at once. Press F5 in a level, pick one or two ghosts and press Watch. One fills the screen; two play side by side. The game's own ghost viewer drives the clock, so its timeline, pause, rewind and precision mode work.
- Cinematic (work in progress). A button in the list: hides everything but the picture and uses GhostView's own camera and field of view. The camera feel (a lean into turns, a wider view at speed, a dip on landing) is always on in the watch. Space and pause still work. For now it is only a moving camera, the ghost files do not hold a body or sounds.
- Compare. Shows a live + / - on each side, how far ahead or behind that run is, even when the routes differ.
- Notes. Click a ghost and type a short note next to it, like "new route".
- Sort the list by name, time or date (newest first), either way round.
- Settings. Picture fit or fill, field of view, sides, labels, ten colour themes, and picture sliders (brightness, gamma, contrast, colour) to match the watch view to how the game looks for you.

## Install

Want this together with my other mods? Use the [VHOLUME Mod Loader](https://github.com/juiceybgg/VHOLUME-Mod-Loader): it installs, updates and removes them for you.

1. Unzip it somewhere like your Desktop (not the game folder).
2. Close VHOLUME and run `INSTALL.cmd`.
3. The game starts when it's done. Press F5 in a level.

Python is used for one install step. If your PC does not have it, the installer asks before downloading a portable copy.

To uninstall, run `RESTORE.cmd`. Your kept ghosts and settings stay; `DELETE-DATA.cmd` removes them too.

Updating from an older version: just run `INSTALL.cmd` from the new download. Your kept ghosts and settings stay.

If anything goes wrong, you can always get the normal game back with Steam: right-click VHOLUME > Properties > Installed Files > Verify integrity of game files. That puts the game's own files back (your ghosts and settings are not touched).

## How it works

GhostView is internal: it runs inside the game as a script, the same way the game's own features do. There's no injector, DLL or program running next to the game.

VHOLUME is built with a scripting language it compiles itself. The installer puts GhostView's script files in the game's `Script` folder, lets the game compile them once, adds the result to the game's compiled script file, then removes its files again. A copy of the original file is kept so `RESTORE.cmd` can put it back exactly.

That means it uses the game's own ghost viewer, timeline and controls instead of copying them. The installer only touches its own files: if another mod has files there, it leaves them alone, and if something else has changed the game's script file, it stops without changing anything.

## Game updated?

Run `UPDATE.cmd`. If that doesn't fix it, check [releases](https://github.com/juiceybgg/GhostView/releases) for a new version.

<details>
<summary>No new version yet? Go back to the matching game version</summary>

1. Press Win+R, enter `steam://open/console`.
2. Run the command for your GhostView version from the table and wait for *Depot download complete*. The download lands in `steamapps\content\app_4131730\depot_4131731` inside your Steam folder.
3. Copy the downloaded files over your VHOLUME folder, then run `INSTALL.cmd`.

Steam can update the game again later. Verify integrity of game files gets you back to the latest version.

<!-- versions -->
| GhostView | VHOLUME Steam build | Game updated | Steam console command for that game version |
|---|---|---|---|
| [1.6.1](https://github.com/juiceybgg/GhostView/releases/tag/v1.6.1) | 27527208 | 2026-12-19 | `download_depot 4131730 4131731 6880566466159715338` |
| [1.6.0](https://github.com/juiceybgg/GhostView/releases/tag/v1.6.0) | 27527208 | 2026-12-19 | `download_depot 4131730 4131731 6880566466159715338` |
| [1.5.0](https://github.com/juiceybgg/GhostView/releases/tag/v1.5.0) | 27509230 | 2026-12-18 | `download_depot 4131730 4131731 845407865333854520` |
| [1.4.1](https://github.com/juiceybgg/GhostView/releases/tag/v1.4.1) | 27509230 | 2026-12-18 | `download_depot 4131730 4131731 845407865333854520` |
| [1.4.0](https://github.com/juiceybgg/GhostView/releases/tag/v1.4.0) | 27325765 | 2026-12-11 | `download_depot 4131730 4131731 5022810199269099972` |
| [1.3.0](https://github.com/juiceybgg/GhostView/releases/tag/v1.3.0) | 27325765 | 2026-12-11 | `download_depot 4131730 4131731 5022810199269099972` |
| [1.2.1](https://github.com/juiceybgg/GhostView/releases/tag/v1.2.1) | 27325765 | 2026-12-11 | `download_depot 4131730 4131731 5022810199269099972` |
| [1.2.0](https://github.com/juiceybgg/GhostView/releases/tag/v1.2.0) | 27325765 | 2026-12-11 | `download_depot 4131730 4131731 5022810199269099972` |
| [1.1.1](https://github.com/juiceybgg/GhostView/releases/tag/v1.1.1) | 27325765 | 2026-12-11 | `download_depot 4131730 4131731 5022810199269099972` |
| [1.1.0](https://github.com/juiceybgg/GhostView/releases/tag/v1.1.0) | 27187938 | 2026-12-07 | `download_depot 4131730 4131731 2985679059996029881` |
| [1.0.5](https://github.com/juiceybgg/GhostView/releases/tag/v1.0.5) | 27187938 | 2026-12-07 | `download_depot 4131730 4131731 2985679059996029881` |
| [1.0.4](https://github.com/juiceybgg/GhostView/releases/tag/v1.0.4) | 27187938 | 2026-12-07 | `download_depot 4131730 4131731 2985679059996029881` |
| [1.0.3](https://github.com/juiceybgg/GhostView/releases/tag/v1.0.3) | 26877153 | 2026-11-25 | `download_depot 4131730 4131731 3802526547632874139` |
| [1.0.2](https://github.com/juiceybgg/GhostView/releases/tag/v1.0.2) | 26877153 | 2026-11-25 | `download_depot 4131730 4131731 3802526547632874139` |
| [1.0.1](https://github.com/juiceybgg/GhostView/releases/tag/v1.0.1) | 26877153 | 2026-11-25 | `download_depot 4131730 4131731 3802526547632874139` |
| [1.0.0](https://github.com/juiceybgg/GhostView/releases/tag/v1.0.0) | 26877153 | 2026-11-25 | `download_depot 4131730 4131731 3802526547632874139` |

<!-- /versions -->

</details>

## Notes

GhostView only reads. It never changes your times, the leaderboard or the game's own ghost files.

Unofficial, not affiliated with the VHOLUME devs.

