GhostView for VHOLUME

Keep ghosts from the leaderboard and watch one, or two side by side.

Install
  Close VHOLUME, then run INSTALL.cmd. It builds the mod with the game's own script compiler
  and starts the game when it is done. RESTORE.cmd takes it out again. After a game update run UPDATE.cmd.
  If anything goes wrong: Steam > right-click VHOLUME > Properties > Installed Files >
  Verify integrity of game files puts the normal game back (your ghosts and settings stay).

Keeping a ghost
  Open the leaderboard and load someone's ghost with the eye button (your own ghost too). A small
  "keep ghost" button appears under SHARE / IMPORT on the left. This works on workshop maps as well. Click it and the ghost is saved to
  %LOCALAPPDATA%\VHOLUME\Saved\GhostView\<map>\
  The game deletes downloaded ghosts the next time it starts, so keep the ones you want.
  You can also drop ghost files you got from someone else into that folder.

Watching
  Press F5 in a level. The list shows your kept ghosts, your own saved ghosts and any ghost
  you have loaded from the leaderboard. Click two (click again to unselect) and press Watch.
  They play side by side on the same in-game clock, using the game's own ghost viewer: its timeline,
  pause, rewind and precision mode work as usual. The faster one holds its time at the finish, and when
  both are done you are put back at the start of the level with the list open again.

  Compare (button in the list) shows a live + / - on each side: how far ahead or behind that run is
  at the spot it is on, even on different routes.

  Notes: click a ghost and a small box appears at the end of its row (with two picked, it is on
  the one you clicked last). Click the box, type a short note (like "new route"), Enter. It is
  saved and shown after the name.

  Sort: Name, Time and Date buttons at the top. Click again to flip the order. Date is when
  GhostView first listed that ghost (newest first).

  The game is paused while the list is open. F5 closes it; Esc closes it and opens the
  game's pause menu as usual.

  F5 or Esc    back to the list

Cinematic (button in the list, work in progress)
  Cinematic: on shows just the picture: no names, times or help text, and no game HUD. Space, the arrow keys
  and pause still work as normal; a thin timeline shows while it is paused. With one ghost the camera also
  gets a little life: it leans into sideways movement, widens the view at speed and dips on a landing.
  There is no body, legs or sound yet: the ghost files do not store them. It is only a moving camera for now.

Settings (button in the list)
  Picture: whole view like the game, or cropped to fill the screen. Field of view.
  Which side the first ghost is on. Names and times on or off. Compare checkpoints shown or not.
  Cinematic on or off, and its camera feel on or off.

  Theme: ten colour themes for the windows and labels. Reset all settings puts everything back.

Your data
  Settings:     %LOCALAPPDATA%\VHOLUME\Saved\SaveGames\GhostViewSettings.sav
  Kept ghosts:  %LOCALAPPDATA%\VHOLUME\Saved\GhostView\<map>\
  RESTORE.cmd removes the mod but keeps these. DELETE-DATA.cmd deletes both (it asks first).
  To drop a single kept ghost, delete its file in that folder.

The mod only reads. It never changes your times, the leaderboard or the game's own ghost files.
