# Fork TODO

Base: v2.2-beta. Prefer plugins on the 2.2 API over fork code, so rebases onto upstream stay small.

## Already in 2.2 (reuse)

- Island push: `dms ipc call islandActivity publish <source> <id> <json>`
- Plugin island renderers: `IslandActivityService.registerRenderer`
- Notification interceptors: `NotificationInterceptorService.register` (can drop, mute popup, hide, publish activity)
- Island spring, corners, colors, per-source overrides, hover delays, home layout, satellites
- Dock magnify (scale, profile), widget `attachedContent` panels
- `BackdropBlur`, blur layers, outline opacity

## Done

- [x] Plugin manifest `islandCompact` / `islandExpanded` faces, cleaned up on unload
- [x] `island open <plugin-id>` opens that plugin's published activity
- [x] Plugin `dockHover` component replaces the dock hover bounce
- [x] `dockHover` can also set `iconScale`, `iconRotation`, `highlight`
- [x] Dock hide delay and shadow strength settings
- [x] Per-dock hover effect picker (automatic, built-in, or a plugin)
- [x] Dock reveal: rest time (quick passes restart it) and open on fast approach, as separate settings
- [x] Reveal strip size; a fast approach toward the edge opens the dock at once
- [x] Icon hover reach setting
- [x] Magnification calms while the pointer moves fast (setting)
- [x] Shared island designs in `Widgets/`: `IslandHeroValue`, `IslandProgress`, `IslandActionChips`, `IslandRing(s)`
- [x] Payload fields `progressStart`, `progressEnd`, `rings`

## Hooks

- [ ] Payload: keep `icon` on actions so chips can show icons
- [ ] Docs for the new payload fields and plugin surfaces

## Notification interceptors

- [ ] Burst limit and time window (plugin interceptor, or built-in setting)
- [ ] Calls as a live island takeover with answer / decline chips
- [ ] Timer or alarm done as a takeover
- [ ] Decide: should interceptors run when a user rule matches (today user rules win)

## Glass look (`GlassSurface`)

- [x] `GlassSurface` + `glass.frag`: tint gradient, gradient outline, inner glow line, top highlight, inner shadow, noise, static sheen
- [x] Settings: one shared style plus overrides for dock, island, side panels, popups (Interface style → Glass look)
- [x] Applied to dock, island, satellites, popouts
- [x] Glass on connected dock and popups (flat corners where they join the bar)
- [ ] Island embedded in the bar band: no glass (the bar paints that strip)
- [x] Light themes: highlight and shade swap so the highlight stays the lighter one

## Pointer intent

- [x] `PointerIntent.js`: speed, direction, flick and approach checks, with tests; no idle timers
- [x] Dock: rest to reveal, open on fast approach, ignore quick passes
- [x] Island hover and bar hover popouts: "Ignore quick passes" toggles
- [x] Debug log: `DMS_POINTER_INTENT_LOG=1`

## Island

- [x] Plugins in `plugins/`: timer / pomodoro, system monitor rings, wallpaper rotation, Docker, CI (`gh`)
- [x] Custom home view: already in 2.2 (Island widgets list, groups around the clock)
- [x] Per-source "Show for" and "Background" overrides in Live activities
- [x] Hero value shrinks to fit
- [x] Live face has no close button; click away or move the pointer away to close
- [x] System monitor face: sized to its content, title, readable captions
- [ ] Per-activity spring, corners and glow (the island has one shape, so this needs a design first)
- [ ] System monitor history chart (rings only for now)
- [ ] Docker plugin: a row per container (name, image, uptime)
- [ ] Docker plugin: restarting, unhealthy or recently exited containers in a warning color (`docker ps -a`)
- [ ] Docker plugin: CPU and memory per container (`docker stats`, only while the face is open)
- [ ] Docker plugin: action chips (stop all, restart all, open logs or `lazydocker`)
- [ ] Docker plugin: shell needs the `docker` group; started from a session before `usermod -aG docker` it sees nothing

## Config

- [ ] Island and satellites: fade time, "satellites restart island timer"
- [ ] Global animation multiplier on `Anims` durations
- [ ] Global paddings
