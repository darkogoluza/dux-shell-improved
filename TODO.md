# Fork TODO

Base: v2.2-beta. Prefer plugins on the 2.2 API over fork code, so rebases onto upstream stay small.

## 1. Island order and noise

- [ ] Drag-to-reorder list for source priority (today: a Priority dropdown per source)

## 2. Quick fixes

- [x] Docker plugin: refresh the container list when the face opens (now it lags up to one check interval)
- [x] Payload: keep `icon` on actions so chips can show icons

## 3. Notifications

- [ ] Burst limit and time window (plugin interceptor, or built-in setting)
- [ ] Calls as a live island takeover with answer / decline chips
- [ ] Decide: should interceptors run when a user rule matches (today user rules win)

## 4. Config

- [ ] Global animation multiplier on `Anims` durations
- [ ] Island and satellites: fade time, "satellites restart island timer"
- [ ] Global paddings

## 5. Icons

- [ ] Fork `dux-qml-common` and point the submodule at the fork (needed before changing `DIcon`)
- [ ] Icon override folder: `~/.config/dms/icons/<name>.svg` replaces that `DIcon` glyph everywhere, recolored to the theme; folder read once and watched, no per-icon file checks
- [ ] Optional `<name>-filled.svg` for the filled state, cross-faded like the font
- [ ] List the icon names in use (IPC or a small Settings page) so users know what to name their files

## 6. Polish

- [ ] System monitor history chart (rings only for now)
- [ ] Glass for an island embedded in the bar band (the bar paints that strip)
- [ ] Per-activity spring, corners and glow (the island has one shape, so this needs a design first)
- [ ] Docs for the new payload fields and plugin surfaces

## Notes

- Docker plugin: the shell needs the `docker` group; a shell started from a session before `usermod -aG docker` sees nothing
- Decided against: push to reveal (Rest to reveal covers it), full-screen pointer tracking (idle CPU, evdev needs the `input` group), mic and calendar plugins (built in already), timer plugin (can't start itself), album art tint (built in already), Docker actions

## Already in 2.2 (reuse)

- Island push: `dms ipc call islandActivity publish <source> <id> <json>`
- Plugin island renderers: `IslandActivityService.registerRenderer`
- Notification interceptors: `NotificationInterceptorService.register` (can drop, mute popup, hide, publish activity)
- Island spring, corners, colors, per-source overrides, hover delays, home layout, satellites
- Dock magnify (scale, profile), widget `attachedContent` panels
- `BackdropBlur`, blur layers, outline opacity

## Done

- [x] Plugin manifest `islandCompact` / `islandExpanded` faces; `island open <plugin-id>`
- [x] Shared island designs in `Widgets/`: `IslandHeroValue` (shrinks to fit), `IslandProgress`, `IslandActionChips`, `IslandRing(s)`; payload `progressStart`, `progressEnd`, `rings`
- [x] Island plugins in `plugins/` that show only with news: Docker (recent crashes, unhealthy), CI (recent runs), system monitor (under strain), wallpaper (after a change); opened alerts stay hidden until they change; One at a time on by default
- [x] Per-source "Show for" and "Background" overrides; live face without close button
- [x] Island order: per-source Show mode (always, quietly, only problems, never) and Priority, problems jump to the front and announce once, first activity keeps its label, plugin defaults; `island cycle` is already a keybind action
- [x] One at a time: a single activity slot, newest wins ties, problems first, "+N" badge and `dms ipc call islandActivity next` to step through
- [x] Dock: plugin `dockHover` effects (offset, scale, rotation, highlight) with a per-dock picker
- [x] Dock: hide delay, shadow, hover reach, reveal strip, rest to reveal, open on fast approach, calmer magnification on fast moves
- [x] Island and bar hover popouts: "Ignore quick passes"; `PointerIntent.js` with tests; `DMS_POINTER_INTENT_LOG=1`
- [x] Glass look: `GlassSurface` + `glass.frag` on dock, island, satellites, popups, connected mode, light themes (Interface style → Glass look)
