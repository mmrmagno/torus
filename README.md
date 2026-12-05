# torus

My own Arch + Hyprland setup: Catppuccin everywhere, Mocha by default.

![The torus desktop with the spinning ASCII donut](screenshots/desktop.webp)

## Gallery

| | |
|:---:|:---:|
| ![Dashboard with weather, system stats, sound mixer and calendar](screenshots/dashboard.webp) | ![Command palette on SUPER+Space](screenshots/palette.webp) |
| The dashboard: weather, stats, a sound mixer per app, calendar | SUPER+Space: apps, windows, actions, calc, files, notes, passwords |
| ![Grouped notifications with media controls](screenshots/notifications.webp) | ![Lock screen with the donut and now playing](screenshots/lock.webp) |
| Notifications, grouped per app and per conversation, repeats folded into one | The lock screen, with what is playing right under the password |
| ![An ASCII X-wing as the wallpaper](screenshots/xwing.webp) | ![fastfetch with the donut logo](screenshots/fetch.webp) |
| An X-wing, because why not | fastfetch, with a donut that spins for a second |
| ![Alt-tab with live previews](screenshots/alttab.webp) | ![Keybind cheat sheet with search](screenshots/cheatsheet.webp) |
| Alt-tab with live previews | A cheat sheet of every bind, searchable |
| ![Update centre with Arch news](screenshots/updates.webp) | ![The login screen](screenshots/login.webp) |
| Updates, with the Arch news that matters before you upgrade | The login screen, same donut |

The small things:

![The island showing the song and the current lyric line](screenshots/island.webp)
![After a screenshot, the island offers edit, text, folder and delete](screenshots/screenshot-island.webp)

| | |
|:---:|:---:|
| ![CPU card on hover](screenshots/hover-card.webp) | ![Wi-Fi and Bluetooth panel](screenshots/network.webp) |
| Hover the bar for the details | Wi-Fi and Bluetooth without leaving the bar |

## Why

I ran [HyDE](https://github.com/HyDE-Project/HyDE) for a long time. It is good, but most of my desktop
lived in files that get overwritten on every update, and one migration quietly took my window rules
with it. I want a setup I own end to end.

## What it does

- A Quickshell shell: bar, dashboard, notifications, a dynamic island for music and alerts, lock screen.
- SUPER+Space: one box for apps, windows, math, paths and links, no prefixes to remember. Tab steps through the scopes, `?` lists them, and Proton Pass only answers in its own.
- `d` in SUPER+Space: every git repo under `~/dev` with its branch and how much is dirty. Enter opens a terminal there, Ctrl+Enter nvim, Alt+Enter the repo page.
- Alt+Shift+Enter on a project in SUPER+Space opens its whole workspace: nvim, a terminal and the repo page side by side (or what the repo's `.torus-layout` lists: `nvim`, `term`, `lazygit`, `repo`, `url ...`, nothing else runs). Containers group by compose project, with a restart for the whole project.
- `s` in SUPER+Space: the hosts from `~/.ssh/config`, Enter connects in kitty, the ones I use most come first.
- A dev pill in the bar that only shows up when it has something: my dev servers (hover for port, folder and command, click opens, the square stops), running Docker or podman containers (logs, restart, stop, also `c` in SUPER+Space) and GitHub.
- A controller pill with its battery, only while a controller is connected.
- On the couch the PS button opens the game hub: the D-pad moves, Cross starts the game, Circle backs out. In a game the button is left alone.
- The controller's light bar takes my accent color (after `sudo ./install.sh --system` once). The pill shows a bolt while it charges, the island tells me once when it is full, and clicking the pill turns the controller off. Left alone outside a game it turns itself off after 15 minutes (Feel has 30 minutes or never).
- SUPER+Shift+G: my Steam games as covers, last played first, with playtime; type to filter, Enter plays.
- Games get their own replay buffer: it starts with the game on its screen, SUPER+Alt+R files a clip under `~/Videos/Clips/<Game>` and the island says so. Each game in SUPER+Shift+G has a cog (or Ctrl+Enter) that opens its settings as plain switches: FPS overlay, power profile, held notifications, the replay buffer and its length, what clips record, and for CS2 which moments become auto clips. When the game closes, the island sums up the session: time, average FPS, 1 % low, GPU heat, clips.
- The replay buffer stays with the game: alt-tabbing or leaving fullscreen keeps the session and the last minute of footage (only closing the game ends it), a buffer that dies mid-game starts again by itself, a plain buffer from SUPER+Alt+R never takes the game's place, and an auto clip with no buffer running leaves no label on my next save.
- A 3K, 4K or ace is clipped the moment I die after it, not lost because the round ended while I was spectating.
- Counter-Strike 2 clips itself: through Valve's Game State Integration (127.0.0.1 only, with a token) torus saves the replay buffer on an ace, a 4K, a 3K or a clutch, names the clip after it with an AUTO badge in the clip strip, and the recap after the match has the map, score, K/D, MVPs and best round. Nothing shows during a round. Each event can be switched off in the game's settings, and `torus-gsi uninstall` removes the cfg.
- The pencil on a clip (or Ctrl+E) opens a cutter: the clip with a filmstrip, `[` and `]` (or a drag on the strip) mark the part, Space plays it, Enter saves it next to the original in an instant (cut on keyframes, no re-encode), Ctrl+Enter twice keeps only that part and trashes the rest. Each game picks what its clips record: everything, the game and my mic, or just the game.
- When Steam processes Vulkan shaders before a game, the island shows a ring with the game, the percent and how long is left (from the speed over the last minute), the game's cover in SUPER+Shift+G shows it too, and the island says when the game is ready to play. It follows Steam's own log, so nothing runs or polls while Steam is idle.
- My two monitors' brightness over DDC in the dashboard and on the brightness keys: the OSD shows the new level at once while the slow monitor catches up, a drag makes one write, "Both together" moves them as one, and night light can dim them a few steps too.
- Tab in SUPER+Shift+G (or the Clips switch) shows every game's clips in one grid, newest first: a click or Enter plays one, chips per game, Ctrl+S stars a clip and Ctrl+F shows only the starred ones, and a starred clip can never be deleted.
- My own music player, `torus-music`: it plays my local library (`~/Music`) and any Subsonic server, mine is the StreamFin plugin on Jellyfin. mpv does the playing as its own user service, so music keeps going when the shell restarts, and it shows up like any player: island, bar, lock screen, lyrics and media keys. The server password lives in the keyring and never in a file, a log or the process list; plays count on the server after half the track. Lists and search come out of the running player, not a new process: my files answer right away, a list I have seen shows at once and refreshes quietly, and covers fill in as they land.
- SUPER+M opens the music panel: shelves of recent, starred and random albums, my albums, artists and playlists, and one search over the local files and every server. Enter plays, Shift+Enter queues, Ctrl+Enter plays next, Shift+Space looks inside an album, Ctrl+S stars it on the server, Tab walks to the queue (Del removes, Ctrl+Up and Down move). The strip at the bottom has the volume of the music itself (scroll on it too), the same row as in SUPER+D, and it keeps its level for the next song. The cog adds a server; the app password goes straight to the keyring. `m` in SUPER+Space finds and plays a song without opening the panel, and a click on the island while torus music plays opens it. A ring around the cover on the island and around the play button shows how far the song is.
- Headphones and controllers show their battery on the island when they connect, and warn me once when they drop under 20 %.
- Browser downloads get a spinning ring on the island with size and speed, and when one finishes a notification offers Open and Show in folder.
- On the laptop the dashboard shows the battery's health and cycles, and a switch to stop charging at 80 % when the firmware has one (`sudo ./install.sh --system` once allows it; torus never flips it by itself).
- Update in the updates panel shows me new Arch news first and waits for my OK, then runs the upgrade and `torus doctor`, and the island tells me how it went.
- SUPER+Shift+C shows everything I captured in one place: screenshots, recordings and game clips, with small cached previews so it opens instantly. The pencil on a clip opens the same cutter.
- `torus doctor` on the laptop checks this boot for panel self refresh freezes and prints the exact kernel parameter that fixes them.
- An optional disk budget for my clips (off, 25, 50 or 100 GB, under Clips): over it, the oldest clips that are not starred go to the trash after each new clip and the island says how much. Off unless I turn it on.
- The clip budget never touches a clip from the last ten minutes, and when my favorites alone fill it, it removes nothing and says so once a day. Two clips saved in the same second both stay, and a cut that fails leaves nothing behind.
- Steam downloads and updates get the same ring on the island with the speed and time left, read from Steam's own log and the game's manifest. While a game runs fullscreen nothing shows; "updated" waits until the game is closed.
- When several Steam jobs finish during a fullscreen game, the island lists all of them in one line once I am back, not just the last one.
- SUPER+Shift+M freezes the screen into a ruler: drag a box for its size, Shift+drag for a distance and its angle (add Ctrl and it snaps to straight lines and 45° diagonals), and the color under the cursor shows as hex and rgb (C copies it). Every measurement lands in the clipboard.
- SUPER+P still takes an area when I drag, and a single click takes the whole window under the cursor. While I choose, every window on screen is tinted and the one under the cursor gets an outline, so I know what a click takes. A window hanging off the screen is cut at the edge.
- SUPER+Ctrl+scroll zooms the screen around the cursor (1.5x, 2x, 3x, 4x) and SUPER+Ctrl+Z flips 2x on and off. It is Hyprland's own zoom, so it costs nothing when it is off. While it is on, the island says how far in I am and how to leave (a click on it works too), and a config reload or locking the screen always puts it back to 1x.
- Shift+Space on a file or folder in SUPER+Space shows it big right in the palette: a picture, a clip that plays, the start of a text file, the first page of a PDF, what is inside a folder, or the size and date for anything else. Up and Down move through the results and the preview follows, Esc puts it away and leaves the palette open. Hovering a file shows an eye button that does the same.
- Ctrl+Q in SUPER+V turns the selected entry into a QR code right in the preview, so a link or a bit of text gets to my phone through its camera. In the Wi-Fi panel, Ctrl+Q (or the QR button on the network I am on) shows the code that joins it, with the password only inside the code. It is made on this computer with qrencode and nothing is sent anywhere.
- Shift+Enter in SUPER+V copies the entry as plain text: no formatting, curly quotes and apostrophes straight, non-breaking and zero-width characters gone, Windows line ends fixed, trailing spaces and blank edges trimmed, and the indentation of code left alone. Enter still copies exactly what is there.
- SUPER+Shift+D lets me draw on the screen I am on, over whatever is running: drag draws in my accent color, Shift+drag an arrow, Ctrl+drag a box, 1 to 4 switch between accent, red, yellow and green, Ctrl+Z takes a stroke back, Esc wipes it all. People in a call see it, so I can point at the exact line. Locking the screen wipes it too.
- Alt+Enter on a link in SUPER+Space makes it an app: it gets its name and icon from the page, shows up in SUPER+Space like any app, and opens in its own window without the browser bar, with its own place in alt-tab and window rules. That is how I run Linear, Notion, GitHub and Slack instead of their Electron apps. They all share one Chromium profile, so they run as one Chromium and I log in once. Ctrl+Del twice on one of them removes it again.
- I can drag a screenshot straight off the island, a capture out of SUPER+Shift+C, or a clip out of the game hub into Discord, a browser upload or a file manager. A small picture of what I am dragging follows the cursor, the app gets the real file, and nothing is moved or deleted.
- Pin on the screenshot island, the pin button on a picture in SUPER+Shift+C, or Ctrl+P there floats the picture on top of everything on that screen, a third of it at most. I drag it where I want, scroll to make it bigger or smaller, and Esc or a double click closes it. It never steals focus, and it stays over a fullscreen game, so a CS2 lineup or an error message stays in view while I work elsewhere.
- Optional UI sounds (off unless I turn them on in SUPER+Space): a soft click for panels, chimes on lock and unlock, a shutter for screenshots, start and stop for recordings, a trash sound when I delete something, a chime for a game recap, a tick for volume, brightness and mic, network, charger and USB device chimes (the island names the keyboard, mouse or drive), an error tone for a wrong password, and a ding for notifications from apps that have no sound of their own.
- Display layouts per set of screens: arrange them once, "Save display layout" in SUPER+Space (type "display" to see the saved ones), and they come back that way whenever that set is plugged in (desk at work, desk at home, laptop alone).
- Face unlock on the laptop (Howdy, IR camera): the lock looks for me as soon as it locks, a key retries, the password always works. `sudo torus-howdy setup --sudo` turns it on for sudo too, `off` puts everything back.
- When Howdy looks for my face (the lock, or sudo in a terminal) the island shows a scanning ring, draws a check when it knows me and turns red when it does not.
- Touchpad: three fingers sideways switch workspaces, four fingers up open the overview, down the dashboard.
- SUPER+Shift+Alt+Left or Right moves the whole workspace, windows and all, to the screen on that side, and SUPER+Shift+Alt+S swaps what the two screens show. The island says where it went for a second. With one screen, or no screen on that side, nothing happens.
- kitty tells me when a command over 30 s finishes while I am in another window, with its exit status.
- A GitHub chip that only shows up when something wants me: review requests, my pull requests with red CI, a failing main branch. `gh ` in SUPER+Space lists them all.
- After a `git push` in the terminal, torus follows the Actions run for that commit and tells me when CI passed or failed (green or red on the island, Open goes to the run), quiet during DND and games like every notification.
- SUPER+` drops down a terminal in the project of the window I am in, one per project, kept around when hidden.
- Meeting mode: when an app has my mic and my camera or a screen share, notifications wait and the slideshow pauses until the call ends.
- Calendar events with a Meet, Teams or Zoom link offer Join two minutes before; joining opens the call and holds my notifications at once, until the call lets go of the mic.
- A performance overlay for games (MangoHud in my colors), on and off from SUPER+Space; the GPU chip shows load and heat while I play.
- The donut drawn on the GPU, tinted by the time of day and the album art. Or an X-wing.
- With "living donut" on, the donut spins faster when the CPU works, wobbles when a notification lands and breathes when the machine idles; the X-wing banks toward the workspace I switch to.
- The moments that matter get one small detail each: the lock melts into the desktop, a finished timer, focus session or download closes its ring into a check on the island, the first song of the day spins its disk up, and a game recap shows the game's cover, with its own sound if sounds are on. A refused password shakes the field it was typed into.
- A panel grows out of what I opened it with: the bar icon, the island, a notification, or the screen edge when I used a key. It can turn around halfway, so pressing the key again while it closes opens it from where it is. The cover on the island flies into the music panel and back, a game cover becomes the header of its settings, and tiles arrive one after the other.
- Panels grow and shrink inside a window that never moves, so nothing jumps when their content loads, and a click next to a panel or between notification cards reaches whatever is underneath.
- Long choices are one list I can type in: the sound output and input on SUPER+D, the microphone of the replay buffer, and the games in the clip library once there are more than four. Enter picks, Esc closes only the list.
- While a sheet is open (game, clip, capture or music settings, a file preview, the Wi-Fi QR code), what it covers takes no clicks.
- Everything I can click shows it: a hand, a hover state, and it goes down a little while I press, the same few pixels on a small button and on a wide row. Small icons have a bigger area than they look.
- The window title on the island waits until it settles, so a new prompt (which sets the title twice) doesn't make it jump.
- The quiet text is readable in all four flavors, text size reaches all the text, and with animations off nothing loops. The rules behind the look are tests (`tests/test_ui_*.sh`), so they stay true.
- Every panel works from the keyboard: Tab walks the buttons, switches and sliders with a focus ring, Enter or Space presses, arrows move sliders. Cards that wait on data say so (loading, nothing here, or what failed with a Retry), and a shell reload or waking the screens keeps the bar exactly as it was, no reset values, no toast.
- SUPER+V opens the clipboard instantly even with a thousand entries: fuzzy search with the matched letters lit, pins on top and the rest grouped by today, yesterday and older, a preview of the whole entry on the right (text, image, color with hex, rgb and hsl, link). Enter only copies. Copying something again moves it up instead of adding a second row, a pin asks twice before it goes, and SUPER+Shift+V (or a right click on the clipboard chip) opens the same list to select and delete in bulk or clear everything but my pins. Screenshots are cut to preview size the moment I take them, so they are there when it opens, and a copy I make while it is open shows up.
- The dashboard mixer only lists apps that really play: notification and UI blips never show up, anything else joins after a second, and rows slide in and out instead of popping.
- The island always takes clicks, also after a fullscreen game hid it: Undo, pausing a timer, opening the dashboard. The bar leaves a gap for it where they overlap on a wide screen.
- Numbers in the bar keep their place: the clock, CPU, memory, temperatures and volume have fixed slots and tabular digits, so nothing shifts when 9 becomes 10. Every bar icon takes clicks over the full height of the bar and at least 28 px wide.
- The island cross-fades: when music gives way to the volume, a notification or a recording, the old face slides out while the new one fades in and the pill morphs to its new size.
- One-time codes in notifications get a Copy button on the card and a row in SUPER+Space for two minutes; the copy is marked sensitive so it never lands in the clipboard history, clears itself after 90 s, and the notification history keeps the code masked.
- `!` in SUPER+Space with nothing typed explains the text I selected, or the last command that failed in my terminal, with the local model; after being away it offers to summarize what I missed. The model is picked to fit the machine, and the laptop can use the desktop's ollama (`"remote"` in `~/.config/torus/ai.json`).
- A clipboard with pins (Tab steps through text, links, images, colors and code, Del removes, Ctrl+P pins), a mixer per app, Wi-Fi and Bluetooth, updates with Arch news and what is new in torus since my installed commit (Update torus pulls and reinstalls), my calendar.
- On workday mornings and evenings the island warns me when rain starts within the hour, with how much (Open-Meteo, once per window).
- My next trains home or to work at the bottom of the dashboard, and a heads-up at 18:30 on workdays. Two addresses in `~/.config/torus/commute.json` (`"evening"` and `"morning"` set or turn off the heads-ups), timetable from [transport.opendata.ch](https://transport.opendata.ch).
- When transport.opendata.ch is down, the trains still come, from the official OJP timetable (a free key from opentransportdata.swiss in `~/.config/torus/ojp.key`, mode 600); the card says "backup timetable".
- Window rules from SUPER+Space, and my apps back on their workspaces after a reboot.
- The dashboard and the notification center close the way they open: the same key, Esc, or a click anywhere outside, also when the touchpad pointer has wandered off. `torus doctor --parity` proves a machine runs torus cleanly (panels, keys, Esc, a sound reaching PipeWire, no QML warnings) with the same checks the VM suite uses, and the VM suite prints how long each check took.
- On battery the laptop calms down by itself: the wallpaper rests, a fast panel drops to 60 Hz, blur gets lighter and the clock stops ticking seconds (a leaf in the bar says so). `"full"` in `~/.local/state/torus/battery-mode` keeps it at full power.
- The theme studio's Feel section sets everything that moves or makes noise: animation speed and reduce motion, which panels follow focus and how fast, every UI sound on its own with a play button and one volume, what the island shows and for how long, text size, corners and glass.
- One slider in the Feel section, Windows see-through, sets how much the desktop shows through every window: 1 is the torus look, 0 makes every window solid, 1.5 is glassier. It moves the per-app values (kitty, Code, browsers) and my own palette rules along with it, applies live, and each machine keeps its own setting. kitty and Zen are a bit more solid than the rest by default, and on battery, where the blur gets lighter to save power, every window gets more solid too, so the clock behind never shows through.
- The dev VM can run the whole parity suite every night at 04:00 when I am not gaming (`systemctl --user enable --now torus-parity-nightly.timer`), and `torus doctor` tells me how it went.
- SUPER+H: my homelab at a glance, read only: nodes with their load, Flux, unhealthy pods, every app by its route, the Tailscale routers, whether AMT answers (Remote KVM starts MeshCommander if it is not running and opens it, AMT web opens the node's own page; no console, the nodes run Talos, and no passwords in torus), the last etcd backup. A red chip shows up in the bar only when something is wrong.
- `torus doctor` checks the whole setup (`--fix` repairs the safe things, `--snapshot` saves evidence from a TTY), `torus ipc` lists and calls every shell action, and a small safe-mode bar takes over if the shell keeps crashing. A crash leaves its log in `~/.cache/torus/crashes` (also when Quickshell catches a segfault and restarts the shell by itself), starting with the QML warnings of the run that crashed, and tells me on the next start (`torus-crash last` opens it in nvim).
- Every panel shows its keys as a row of keycaps at the bottom, the way the game hub does: processes, overview, alt-tab, notifications, network, session, homelab, updates, text from a picture, AI, the password prompt, capture, dashboard and the cheat sheet.
- Tab also reaches what used to need the mouse: the calendar arrows, the commute buttons, Wi-Fi networks and the network switches. It starts at the top every time a panel opens, and the focus ring is never cut off at a panel edge.
- Pictures never poke past a rounded corner: window previews in the overview, alt-tab and the workspace peek, clipboard thumbnails, wallpaper tiles and the album art are clipped to their shape, with the selection border drawn on top.
- The cheat sheet on SUPER+/ reads like a keyboard: every bind as keycaps, `/` and `` ` `` instead of slash and grave, arrows as arrows, and each line says what it does ("resize: left", "theme studio: wallpaper").
- The logout menu shows its letter keys as keycaps.
- A notification popup steps aside while the network, updates, session or AI panel is open on its corner, and comes back when I close it.
- SUPER+N dismisses the newest notification popup, SUPER+Shift+N every popup on screen, and SUPER+Alt+N presses the newest one's first button (Join, Open, Copy code). Dismissed popups stay in the notification center, like ones that timed out.
- SUPER+Shift+C works without the mouse: arrows pick a capture, Enter opens it, Ctrl+C copies, Ctrl+E edits or cuts, Del twice moves it to the trash.
- Empty states say what is going on: text from a picture with no text says so, and the AI panel has a Retry button instead of asking me to reopen it.
- SUPER+Ctrl+S also reads QR codes in the area I pick. A link gets Open and Copy, a Wi-Fi code gets Join (it asks once more before connecting) and Copy password (kept out of the clipboard history), anything else gets Copy. Only http and https links ever open, and the code is shown as plain text, so a 2FA setup or a login code on a web page works without my phone.
- On Latte the tray icons are darkened so they stay visible on the light bar.
- A panel that scrolls fades at the edge where there is more.
- Everything the shell starts goes through its own launcher, so pavucontrol, the network editor, the wallpapers folder and the timetable link survive a shell restart.
- Apps the shell starts get the same session variables as Hyprland, so Discord and other Electron apps run on Wayland and screen sharing goes through the portal (every window and both screens, not black frames).
- `torus update` installs what I signed in torus-dev: fast-forward only, it refuses commits without a good signature, runs the install and restarts the shell only when new shell files came with it. On a machine without torus-dev it follows the Git remote the same way.
- Once a week torus drops cached previews whose screenshot, clip or clipboard entry is gone (`torus-prune --dry-run` shows what would go).
- Options live behind a cog: the capture studio and the clips view open a small settings sheet (Ctrl+Enter) with the same switches as a game's settings, instead of option rows in the panel.
- Clips part two: F2 renames a clip (a favorite keeps its star), Ctrl+M selects several with Space and Del twice trashes them, Ctrl+O sorts by size.
- The updates panel lists what `torus update` would install, with a lock on every signed commit, and holds the button back while something is still unsigned.
- The donut's spin follows the CPU only while it is drawn: paused (a fullscreen game, the lock, game mode) it does nothing at all.
- Text size in the theme studio has three one-click steps (Compact, Normal, Large) next to the slider, for the laptop.
- Every delete can be undone: the island says what went to the trash with an Undo button, and Ctrl+Z in the capture studio or the clips brings it back.
- Undo right after a delete brings back exactly that file, even when I hit it at once on a busy machine, never an older one.
- Holding Del, Enter or Ctrl+S in the game hub, the capture studio or the cutter never counts as the second press, closing a panel ends quick look and any armed delete, a rename or a fresh thumbnail keeps the same clip selected, and a double click starts a game once.
- Space on a capture or a clip shows it big right there (a clip plays), arrows step to the next one, Space or Esc puts it away.
- The settings sheets show how much torus has put in the trash and empty just that (Del twice), never what other apps trashed.
- When the GPU freezes and the driver resets it, one notification says in plain words what froze it (a game, the clip recorder) and that clips are off until a reboot, with Reboot now (the logout menu) and Later. If the reset took the session down, it says so once after the restart. It follows the kernel log, so it costs nothing while all is well.
- If the GPU reset earlier in this boot, torus stops starting the replay buffer with a game until I reboot (recording then hung the GPU again and took the session down) and says so; `torus doctor` reports GPU resets and a running kernel whose modules are gone.
- Nothing I delete in the shell is gone for good: screenshots, recordings and clips go to the trash, from the island after a screenshot and from SUPER+Shift+C.
- Panels remember where I was: SUPER+Shift+G comes back on the same view, game, clip chip, sort and clip, SUPER+Shift+C on the same kind and capture (`[` and `]` switch kinds), SUPER+V on the same kind filter. After ten minutes closed they open fresh, and nothing runs while they are closed.
- The donut wallpaper's gradient is dithered, so it no longer splits into flat stripes on my OLED.
- Pictures over 5 MB reach SUPER+V too. cliphist drops those without a word, so torus keeps a JPEG of them in the history; the clipboard itself still holds the full picture.
- A GIF I copy in the browser moves in the SUPER+V preview. The browser only hands over one still frame, so torus fetches the original from the link in the copy (https and public addresses only, never from a private window); if the site refuses, I get the still.
- No helper takes a server address, a program to run or the password clear time from an environment variable, so nothing set in my session can send my OJP key, my addresses or my prompts somewhere else.
- One flavor (Mocha, Macchiato, Frappe, Latte) and one accent color that every app follows: `torus flavor latte`, `torus accent blue`.

## Keys I use the most

| Keys | What |
|---|---|
| SUPER+Space | command palette |
| SUPER+A | apps |
| SUPER+V | clipboard |
| SUPER+` | terminal in this project |
| SUPER+O | overview, then a number to jump |
| SUPER+/ | cheat sheet |
| SUPER+F12 | focus timer |
| SUPER+P | screenshot an area, or click a window |
| SUPER+Ctrl+scroll | zoom around the cursor |
| SUPER+Shift+D | draw on the screen |
| SUPER+L | lock |

## Install

Make a fresh backup first, then cut over from HyDE:

```sh
sudo backup/backup.sh
./cutover.sh
```

`cutover.sh` refuses to run without a verified backup from the last 24 hours, and checks that the repo
packages download and every EFI file is signed before it touches anything. It moves HyDE's files into
`~/.local/share/torus/attic` instead of deleting them, links this repo into my home, and themes the boot
chain without ever running `grub-install`. Reboot when it says so.

## Rollback

```sh
./rollback.sh
```

It puts the original GRUB, mkinitcpio and SDDM files back byte for byte, then restores the backup the
cutover recorded: files, packages and services. Anything it overwrites in my home goes to
`~/.local/share/torus/attic` first, so nothing I changed on torus is lost. Reboot and HyDE is back.

## Tests

`tests/run.sh` runs the script tests. `vm/rice-test.sh` installs everything on a fresh VM and checks it,
`vm/parity.sh` checks every feature in a running session, and `vm/cutover-test.sh` does the cutover and the
rollback on a copy of my HyDE setup, with Secure Boot on.
