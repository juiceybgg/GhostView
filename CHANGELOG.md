# Changelog

Numbers like #2 are [issues](https://github.com/juiceybgg/GhostView/issues). Every version is tagged (`v1.0.0`, `v1.0.1`, ...); the releases page only keeps the latest download.

## 1.0.5 (2026-12-07)

- Download re-uploaded: INSTALL.cmd now says which version you are installing, which you have and which is newest, and can fetch the newest one for you.
- Fixed: after watching two ghosts, leaderboard ghosts could stop loading and in-game buttons and text could go missing (#10). After a watch your own best ghost is back, as normal.
- Fixed: the leaderboard and menus could get slow once ghosts had been downloaded.

Known issues: speed readouts during Watch (#1), install record sometimes not saved (#6), Esc while typing a note can open the pause menu (#7).

## 1.0.4 (2026-12-07)

- Works with the 2026-12-07 VHOLUME update.

- Fixed: the installer could take a game file changed by another mod (for example InfiniRace) for the original (#8). It now tells you, and lets you keep that file and continue from the original game file (Steam verifies it for you), or cancel. When you later run RESTORE it asks whether to put your old file back, so your other mod comes back as it was.
- The installer now also works alongside Shuffle% and Party Play installed separately: each install adds to the others.

Known issues: speed readouts during Watch (#1), install record sometimes not saved (#6), Esc while typing a note can open the pause menu (#7).

## 1.0.3 (2026-12-03)

- Fixed: kept ghosts were saved as `Name.gz` and never showed up in the list, which also made Watch fail (#2). Files kept with older versions: rename `Name_12345.gz` to `Name_12345.json.gz` in `Saved\GhostView\<map>`.
- Fixed: `RESTORE.cmd` refused to uninstall when the install record was missing (#5).
- Watch waits longer for the game's ghost viewer, retries once, and shows a message in the list if it can't start.
- Sort the list by name, time or date (newest first). Click again to flip.
- Notes work with one or two ghosts picked, on the one you clicked last.
- README: Steam > Verify integrity of game files always gets the normal game back.

## 1.0.2 (2026-12-03)

- Watch clears the game's loaded ghosts first, so a leaderboard ghost no longer blocks it (#4, partly; the cause was #2).

## 1.0.1 (2026-12-03)

- The watch view stays black until the ghosts move (no flash of the start spot), and retries a stuck start (#3).

## 1.0.0 (2026-12-03)

First release: keep leaderboard ghosts, watch two side by side in the game's own ghost viewer, live compare, notes, settings and ten themes. The F5 list pauses the game.
