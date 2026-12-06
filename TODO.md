# Fork TODO

## 3. Dock

- [ ] Dock: show on an empty workspace, then fade out after its own independent timer (separate from the normal auto-hide delay). Partial: Smart auto-hide (`dockSmartAutoHide`) already shows it when no window overlaps, but never hides on a timer

## 4. Upstream

- [ ] Sync fork with upstream DankMaterialShell (AvengeMedia/DankMaterialShell) and resolve merge conflicts (fork point: upstream `f23d5ada`, 2026-11-28)

## Notes

- Decided against: push to reveal (Rest to reveal covers it), full-screen pointer tracking (idle CPU, evdev needs the `input` group), global animation multiplier (upstream has motion speed), global paddings (upstream has compositor gaps)
- Reverted: island plugins, island plugin faces and shared designs, per-source show mode / priority / order, one at a time mode, island "Ignore quick passes"; back to upstream's island
- Wallrotate deps (Fedora): awww + mpvpaper via `sudo dnf copr enable pm4rcin/Hyprland && sudo dnf install awww mpvpaper` (that COPR also ships Hyprland). Natural blend needs full ffmpeg with libx264 from RPM Fusion, not ffmpeg-free: `sudo dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm && sudo dnf swap ffmpeg-free ffmpeg --allowerasing`. Check: `ffmpeg -hide_banner -encoders | grep libx264rgb`; without it the blend falls back to a plain awww fade

## Already in 2.2 (reuse)

- Island push: `dms ipc call islandActivity publish <source> <id> <json>`
- Plugin island renderers: `IslandActivityService.registerRenderer`
- Notification interceptors: `NotificationInterceptorService.register` (can drop, mute popup, hide, publish activity)
- Island spring, corners, colors, per-source overrides, hover delays, home layout, satellites
- Dock magnify (scale, profile), widget `attachedContent` panels
- `BackdropBlur`, blur layers, outline opacity

