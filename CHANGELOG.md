# Changelog

Numbers like #2 are [issues](https://github.com/juiceybgg/GhostView/issues). Every version is tagged (`v1.0.0`, `v1.0.1`, ...); older downloads are on the releases page.

## 1.6.1 (2026-12-21)

No change in the game.

- Installer: if the record of what is installed goes missing, the installer now recognises every one of my mods in the game file, so it can no longer save an already modded file as the original. It also knows the original file of the current VHOLUME version (Steam build 27527208).

## 1.6.0 (2026-12-19)

- New setting, Camera movement (lean into sideways movement, a wider view at speed, a dip on landing, a lower eye in a slide). It is off by default, so the watch camera is steady unless you turn it on.
- A black watch picture on some setups is now fixed automatically. If the picture comes out transparent, GhostView notices a moment after a watch starts and draws the camera onto an opaque picture from then on. Nothing to switch on. If you still get a black picture, please report it.
- The Settings window is a little taller to fit the new line, and the Theme line moved down by one.

Works on VHOLUME 1.0.1.359.

## 1.5.0 (2026-12-19)

- Each kept ghost in the F5 list has a small x. Click it once (it asks "sure?"), click again within 3 seconds to delete that kept ghost. Ghosts that are not kept never get the button.
- Ghost files are read once and remembered, so the ghost list and the keep button no longer re-read the same files every time a menu opens. The memory is shared with Routebook, so the two mods do not read the same files twice.

Works on VHOLUME 1.0.1.359.

## 1.4.1 (2026-12-17)

- The Mods button on the main menu only appears when an installed mod has a menu entry that lives in it. With GhostView on its own there is no button.

Works on VHOLUME 1.0.1.359.

## 1.4.0 (2026-12-17)

- A small Mods button (a juice-box icon) sits at the bottom left of the main menu. It opens a list of the VHOLUME mods you have installed, with their version, a short description and a switch to turn each one off until the next start. If you use more of my mods, they appear in the same list.
- The movement word under each ghost's speed now also says COYOTE (a jump made just after running off an edge or leaving a wall) and WALLRUN for a quick wall jump. LAUNCH shows for a launch pad or vault launch. The word only shows while the input display is on; the speed always shows.
- The speed text glints yellow for a moment when a ghost lands a perfect bunny hop, or a graded hop that keeps its speed.

Works on VHOLUME 1.0.1.359.

## 1.3.0 (2026-12-17)

- The two-ghost view is cleaner. The game's own big timer, speedometer and "Watching ..." line are hidden while you watch and come back when you leave. Each half shows the ghost's name, its final time and its own running clock.
- Each half shows that ghost's ground speed under the picture, with a word for what it is doing: STAND, RUN, AIR, SLIDE, CROUCH, WALLRUN, CLIMB, LEDGE or VAULT. Speed is horizontal only, so it no longer jumps when a ghost jumps or falls.
- Each half has its own input display in the game's own look, centred above the speed. It follows the I key.
- The camera feel in the watch (a lean into sideways movement, a wider view at speed, a dip on landing, a lower eye in a slide) is now always on, for one ghost and for two. The on/off setting is gone.
- Fill mode no longer stretches the picture.
- Compare in the F5 list no longer reloads the ghosts you just picked into the watch that is running. New picks apply on the next Watch.
- Keeping a ghost now keeps the one you are looking at, with its exact time. Two ghosts with the same name and time no longer overwrite each other's file.
- Exact times in the list and on the finish line come from the right leaderboard and the right map.
- A leftover file in the watch folder can no longer be played instead of the ghost you picked.
- Watching a ghost on a big level is lighter on the frame rate.
- Notes you type are no longer lost if their row scrolls out of view, and Esc while typing a note no longer opens the pause menu.

Works on VHOLUME 1.0.1.359.

## 1.2.1 (2026-12-12)

- Keeping a ghost from the leaderboard now uses the exact time of its leaderboard row (46.187), not the time rounded to 0.05 s (46.150). Ghosts you kept before stay as they were; keep them again to get the exact time.

Works on VHOLUME 1.0.1.359.

## 1.2.0 (2026-12-12)

- Picture settings for the watch view. New sliders in Settings: brightness, gamma, contrast and colour. They change the picture live, are saved between restarts, and come with a default that is close to the game's own look (it still depends on your screen, so adjust to taste). A Reset picture button puts them back.
- F5 while watching now pauses the ghost and opens the list over the picture, so you can see what you are changing. Press F5 again to play on. Watch in that list switches to the ghosts you pick.
- Move the list and the Settings window out of the way: press Move in the window, use the arrow keys, then Save (or Cancel). Where you put them is remembered.
- Field of view now goes up to 140, like the game.

Works on VHOLUME 1.0.1.359.

## 1.1.1 (2026-12-12)

- The ghost list and the keep button now show the exact time of a ghost (26.417), not a time rounded to the nearest 0.05 s (26.400). Ghosts you have already kept keep their rounded name; new ones get the exact time.

Works on VHOLUME 1.0.1.359.

## 1.1.0 (2026-12-10)

- Watch one ghost: pick just one in the list and press Watch. It fills the screen with GhostView's own camera and field of view.
- Workshop maps: your own ghost and ghosts from the leaderboard can now be listed and kept on workshop maps (the keep ghost button was missing there).
- Cinematic mode (work in progress): a button in the list that hides everything on screen except the picture. Space, pause and the timeline work as normal. For one ghost the camera has a little movement (leans into sideways movement, wider view at speed, dip on a landing). There is no body, legs or sound yet, the ghost files do not store them.

Known issues: speed readouts during Watch (#1), install record sometimes not saved (#6).

## 1.0.5 (2026-12-07)

- Download re-uploaded: INSTALL.cmd now says which version you are installing, which you have and which is newest, and can fetch the newest one for you.
- Fixed: after watching two ghosts, leaderboard ghosts could stop loading and in-game buttons and text could go missing (#10). After a watch your own best ghost is back, as normal.
- Fixed: the leaderboard and menus could get slow once ghosts had been downloaded.

Known issues: speed readouts during Watch (#1), install record sometimes not saved (#6), Esc while typing a note can open the pause menu (#7).

## 1.0.4 (2026-12-07)

- Works with the 2026-12-07 VHOLUME update.

- Fixed: the installer could take a game file changed by another mod (for example InfiniRace) for the original (#8). It now tells you, and lets you keep that file and continue from the original game file (Steam verifies it for you), or cancel. When you later run RESTORE it asks whether to put your old file back, so your other mod comes back as it was.
- The installer now also works alongside Shuffle% installed separately: each install adds to the others.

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


