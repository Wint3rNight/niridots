# Shortcuts

Every key bound in `.config/niri/config.kdl`. `Mod` is the Super/Windows key.

`Mod+Slash` opens the same list live (DMS reads the niri config); `Mod+Shift+Slash`
is niri's own built-in overlay. This file is the copy that still works when the shell
is down, and the one that ships with the repo.

**Keep this in sync when you touch the `binds` block in `config.kdl`.**

---

## DankMaterialShell — panels

| Key | Does |
|---|---|
| `Mod+D` | Spotlight (everything: apps, files, folders, plugins) |
| `Mod+Shift+V` | Spotlight, **apps only** — no files mixed in |
| `Mod+S` | Spotlight, **files only** |
| `Mod+C` | Clipboard history |
| `Mod+N` | Control centre |
| `Mod+Shift+N` | Notification centre |
| `Mod+Shift+D` | Dashboard — overview tab |
| `Mod+M` | Dashboard — media tab |
| `Mod+Shift+W` | Dashboard — wallpaper browser |
| `Mod+Shift+P` | Process list (task manager) |
| `Mod+Y` | Notepad |
| `Mod+Z` | Mux (session/tmux switcher) |
| `Mod+X` | Power menu |
| `Mod+Shift+O` | DMS settings |
| `Mod+Slash` | Keybind cheatsheet |
| `Mod+B` | Show/hide the bar |
| `Mod+Shift+B` | Bar frame style |
| `Mod+W` | Next wallpaper |

Spotlight takes a mode argument: `dms ipc call spotlight toggleWith <mode>`, where mode
is one of **`all`, `apps`, `files`, `plugins`** — and nothing else. `setMode()` does not
validate, so an unknown mode is accepted silently and then behaves like `all`. That is
why `clipboard` and `calc` look like they work from the CLI but do nothing useful.

Inside spotlight: `Ctrl+J` / `Ctrl+K` or `Ctrl+N` / `Ctrl+P` move the selection,
`Tab` cycles mode, `Enter` opens, `Esc` closes.

## System toggles

| Key | Does |
|---|---|
| `Mod+Shift+A` | Audio output toggle, **system-wide** — speaker ⇄ earphones |
| `Mod+Shift+Y` | Per-app audio output picker — for apps with no MPRIS (mpv, games) |
| `Mod+Shift+U` | Cycle power profile (power-saver / balanced / performance) |
| `Mod+Shift+M` | Night light — manual only, no schedule |
| `Mod+Shift+Z` | Do not disturb |
| `Mod+Shift+I` | Keep awake — no lock, no blanking, no suspend (see Notes) |
| `Mod+Ctrl+R` | Rename this workspace |
| `Mod+Ctrl+W` | Window rules for the focused window |
| `Mod+Ctrl+T` | Next theme |
| `Mod+Ctrl+Shift+T` | Reset theme |
| `Mod+Shift+X` | Lock now (qylock) |
| `Mod+Shift+E` | **Quit niri** — sits next to `Mod+E` (yazi), mind the Shift |

## Windows

| Key | Does |
|---|---|
| `Mod+H` `J` `K` `L` | Focus left / down / up / right (arrows work too) |
| `Mod+Ctrl+H/J/K/L` | Move the window (also `Mod+Shift+H/J/K/L`) |
| `Mod+Q` | Close window |
| `Mod+F` | Maximise column |
| `Mod+Shift+F` | Fullscreen |
| `Mod+Alt+F` | Maximise to screen edges |
| `Mod+R` | Cycle preset column widths |
| `Mod+Minus` / `Mod+Equal` | Column narrower / wider |
| `Mod+Shift+Minus` / `Mod+Shift+Equal` | Window shorter / taller |
| `Mod+Shift+R` | Reset window height |
| `Mod+[` / `Mod+]` | Pull a window into / push it out of this column |
| `Mod+Shift+T` | Tabbed column display |
| `Mod+O` | Overview |
| `Mod+Tab` | Window switcher (rofi) |
| `Mod+Shift+Space` | Float / unfloat |
| `Mod+Alt+arrows` | Nudge a floating window 50 px (also `Mod+Ctrl+Alt+H/J/K/L`) |
| `Mod+0` / `Mod+Shift+0` | First / last column |

## Workspaces

| Key | Does |
|---|---|
| `Mod+1`…`9` | Go to workspace |
| `Mod+Ctrl+1`…`9` | Send the **column** there |
| `Mod+Shift+1`…`9` | Send the **window** there |
| `Mod+Alt+J` / `Mod+Alt+K` | Next / previous workspace |
| `Mod+Alt+Shift+J` / `Mod+Alt+Shift+K` | Send the **column** to the next / previous workspace |
| `Mod+Escape` | Back to the previous workspace |
| `Mod+scroll` | Switch workspace |
| `Mod+Shift+scroll` | Switch column |

## Apps and tools

| Key | Does |
|---|---|
| `Mod+T` | kitty (plain, no zellij) |
| `Mod+E` | yazi file manager |
| `Mod+V` | Stats dashboard (zellij) |
| `Mod+G` / `Mod+Shift+G` | ChatGPT / Gemini panel |
| `Mod+A` | Calculator (rofi) |
| `Mod+Period` | Emoji picker (rofi) |
| `Mod+Shift+C` | Config switcher (rofi) |
| `Mod+P` | Colour picker (hyprpicker, copies hex) |
| `Mod+Space` | Click with the keyboard (wl-kbptr): type a label, narrow it down, then `g` / `h` / `b` for left / right / middle click |

## Screenshots and media

Captures go through the DMS **quickCapture** plugin, except `Shift+Print`, which is niri's
own screenshot UI. The old slurp/grim/swappy script is gone. `copyAndSave` puts the image on
the clipboard *and* writes it to `~/Pictures/Screenshots`, which is what the old keys
did; `edit` opens the annotation editor instead, which is what swappy did.

| Key | Does |
|---|---|
| `Print` | Region select → clipboard + file |
| `Shift+Print` | Region select **without the mouse**: `Mod+Shift+H/J/K/L` moves it, `Mod+Minus` / `Mod+Equal` sets the width (add Shift for height), `Space` saves, `Esc` cancels |
| `Ctrl+Print` | Whole screen → clipboard + file |
| `Alt+Print` | Focused window → clipboard + file |
| `Mod+Print` | **Scrolling capture** — pick a region, scroll, get one tall stitched image → annotate |
| `Mod+Shift+Print` | Region → **annotate** (plain `Print` already covers region-to-clipboard) |
| `Mod+I` | Annotate the image already on the clipboard |
| `Mod+U` | Capture history |
| `F2` / `F3` | Volume down / up |
| `F6` / `F7` | Brightness down / up |
| Media keys | Play-pause, next, previous, mute, mic-mute — all work while locked |

---

## Notes

**Idle is handled by DMS, not swayidle.** `IdleService` drives the chain and locks with
**qylock** all the same: `customPowerActionLock` points at `lock.sh`, and
`Modules/Lock/Lock.qml`'s `lock()` spawns that instead of DMS's own lock screen.

Timings live in DMS settings (`Mod+Shift+O`), split by power source:

| | AC | Battery |
|---|---|---|
| Lock | 5 min | 5 min |
| Monitors off | 10 min | 10 min |
| Suspend | never | 15 min |

A 5-second fade warns before the lock lands and any input cancels it
(`fadeToLockEnabled`). `lockBeforeSuspend` is on, so a lid close or a manual suspend
locks first — DMS holds a systemd sleep inhibitor named "Lock before suspend".

`Mod+Shift+I` is the real toggle now: `IdleService` gates its own monitors on that flag
internally, so unlike a bar-surface `zwp_idle_inhibit` it holds under a fullscreen
window. Indicators, all driven by it: the "Keep Awake" control-centre tile, an icon on
the control-centre bar button (`controlCenterShowIdleInhibitorIcon`, currently off), an
`idleInhibitor` bar pill (not in any bar list), and an OSD on toggle
(`osdIdleInhibitorEnabled`, on).

**The trade-off:** idle handling now lives inside quickshell. If DMS is not running,
there is no auto-lock.

Boot is separate: **SDDM** greets you, themed `pixel-night-city` — which is itself a
qylock theme, so it matches. qylock proper only runs for locking.

**`Mod+Shift+E` quits niri** and is one Shift away from `Mod+E` (yazi). Left as-is
because it is the niri default, but it is the one dangerous key on this list.

**Free keys**, if you want to bind something: `Mod+Shift+Q`, `Mod+Shift+S`.

**quickCapture was installed but disabled**, which is the whole reason the original
`Mod+Shift+S` → `quickCapture fromClipboard edit` did nothing: the binding was correct,
the plugin was off, so the IPC target did not exist. Enabling it also lit up the
`quickCapture` widget that had been sitting inert in the bar's `rightWidgets`.
Modes are `region window full output all last scroll`; actions are
`copy save copyAndSave float`, and anything else (we pass `edit`) opens the annotator.
Neither is validated by the IPC — a wrong value fails silently.

`Mod+S` was a rofi file search before it was a spotlight one. The rofi version shelled
out to `fd --type f . $HOME` on every press — re-walking the whole home directory with
no index — and then opened the result with `xdg-open`. Spotlight's file mode uses the
dsearch index instead. `rofi-find.sh` and its `find)` case in `rofi-toggle.sh` are gone.

**Panels stay on top of fullscreen windows** through the `fullscreen-overlay` patch in
`dms-run.sh`, not through env vars. Popouts, spotlight and connected modals go on the wlr
overlay layer only while a fullscreen window is on their screen's current workspace, and
on the top layer otherwise.

Both fixed choices are wrong, which is why it has to switch:

- **Always top** — niri draws fullscreen windows above the top layer, so `Mod+D` and
  friends open *behind* a fullscreen window.
- **Always overlay** (the old `DMS_MODAL_LAYER` / `DMS_POPOUT_LAYER=overlay` in the niri
  `environment` block) — in 1.6.1 a connected popout only merges into the frame when it
  is on the top layer (`frameOwnsConnectedChrome` requires `WlrLayer.Top`). On overlay it
  becomes a separate window beside the frame, which showed up as a bright strip between
  the frame and the panel. Those env vars are gone for that reason.

Upstream's `CompositorService.fullscreenToplevelOnScreen` can't be used as-is: it also
requires the fullscreen window to be focused, and opening a panel takes focus away, so the
panel flipped straight back underneath. The patch adds `dotfilesFullscreenOnScreen`, which
ignores focus but only counts the current workspace.

Check with `niri msg layers`: with a fullscreen window up, an open `dms:dash` /
`dms:spotlight` must be under *Overlay*; with none, they draw inside `dms:frame` (Top).

**Since 1.6.1 the bar has no surface of its own in connected-frame mode** — it is drawn
inside `dms:frame`. Anything that waits for `dms:bar` must accept `dms:frame` too
(`dms-bar-frame-toggle.sh` used to hang on its 30s timeout because of this).

**`Mod+Shift+B` switches frame/bar live in ~0.5s** instead of restarting DMS. DMS 1.6 can
change `frameEnabled` at runtime, but it waits for niri to reload after it rewrites
`~/.config/niri/dms/layout.kdl`. That file is not included in our config (it would
override `gaps 3`), so the script reloads niri itself with
`niri msg action load-config-file` — only *after* the file is rewritten, since an earlier
reload is ignored and leaves DMS stuck. It falls back to a full restart if the swap
doesn't land within 3s.

**DMS runs through `.config/niri/dms-run.sh`, not plain `dms run`.** Since 1.6 the QML is
embedded in `/usr/bin/dms` and unpacked to `$XDG_RUNTIME_DIR/dms-shell/<hash>` on
each launch, so the old approach of editing `/usr/share/quickshell/dms` no longer
exists. The script keeps a patched copy in `~/.local/share/dms-patched-ui`, tagged with
`dms version`, and runs `dms run -c` on it.

- After a DMS update the tag mismatches: it starts stock, copies the UI that launch
  unpacked, re-applies the patches and swaps over. One short reload, once per update.
- If a patch anchor has vanished (upstream rewrote that code) it stays stock rather than
  run half-patched, and says so in `$XDG_RUNTIME_DIR/dms-run.log`.
- Force a rebuild: `rm ~/.local/share/dms-patched-ui/.dms-version`, then relaunch.

Current patches:

- **fullscreen-overlay** — see "Panels stay on top of fullscreen windows" above.
- **fullscreen-blur** — panels opened over a fullscreen window skip their own blur. niri
  kept drawing it after the panel closed, which left a blurred square behind.

`no-pause` is gone: since 2.0, picking another player no longer pauses the one you leave.

**Volume and brightness keys go through `dms ipc call audio|brightness`**, so DMS's own
OSD shows. The old `~/.local/bin/volume-notify.sh` / `brightness-notify.sh` sent a
notification with the swaync-only `x-canonical-private-synchronous` hint to replace the
previous one; DMS ignores it, so every press stacked a new popup. swaync itself is masked
(`systemctl --user mask swaync`) — its D-Bus service file let KDE Connect wake it at login
before DMS registered, and it then held `org.freedesktop.Notifications`.

**Two layers of audio routing**, because they do different jobs:

- `Mod+Shift+A` — **system-wide** toggle. Changes the default sink, so every stream
  *without its own pin* follows. This is the "move everything to my headphones" key.
- `Mod+Shift+Y` — per-app picker over raw PipeWire streams
  (`.config/niri/audio-output.sh`). Sees everything that makes noise, MPRIS or not.

**Pins beat the default.** WirePlumber remembers an app's output the moment you move it
by hand (`node.stream.restore-target`), and a pinned app then *ignores* `Mod+Shift+A`
entirely. That is the feature that lets Spotify stay on the speaker while YouTube plays
in your ears — but it also means "the toggle stopped working for this one app" usually
means "that app is pinned". Move it back onto the current default and the pin clears.

Do **not** add a `state.restore-target = "false"` WirePlumber rule to make an app follow
the default. It disables the save path as well as the restore path, so that app can never
be pinned again and everything ends up glued to the default together. That rule existed
here once and this is what it broke.

**Touchpad right-drag is not available.** The pad's physical switch is dead, so
`click-method` (clickfinger or the default button-areas) cannot help — both need the
mechanical press. `drag-lock` was tried as a tap-based substitute and did not work
either. A two-finger tap still gives a plain right *click*; there is simply no gesture
for holding the right button down on this hardware.

Use the keyboard for window sizing instead: `Mod+Minus`/`Mod+Equal` for width,
`Mod+Shift+Minus`/`Mod+Shift+Equal` for height, `Mod+R` to cycle presets.

The log also shows `kernel bug: Touch jump detected and discarded` for this pad
(Synaptics 06CB:CE81), rate-limited to 5 messages/24h — some touch input is being
thrown away at the kernel level, independent of any config here.

**Unbound DMS IPC targets** — see `dms ipc` for the full surface. Checked and not worth
binding here: `systemupdater` (answers "no package manager available"), `outputs`
(single display, "No profiles configured"), `dock` (`showDock` is false), `mpris` and
`color-picker` (hardware media keys and `Mod+P`/hyprpicker already cover them),
`theme` (`Mod+Ctrl+T` cycles themes already). Still possibly useful: `sessions`,
`tray`, `desktopWidget`, `bar toggleAutoHide`.

**Disabled DMS plugins** (`dms ipc call plugins list`) — `calculator`, `webSearch`,
`aiAssistant`, `dmsAgent`, `sathiAi`. `calculator` and `webSearch` would fold `Mod+A`
and the rofi web-search into spotlight if you ever want to drop those rofi paths the
way `rofi-find.sh` went.
