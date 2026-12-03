# Changelog

Numbers like #2 are [issues](https://github.com/juiceybgg/GhostView/issues). Every version is tagged (`v1.0.0`, `v1.0.1`, ...); the releases page only keeps the latest download.

## Unreleased

- Fixed: the installer could take a game file changed by another mod (for example InfiniRace) for the original. It now stops and tells you to uninstall that mod or verify the game files first (#8).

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
