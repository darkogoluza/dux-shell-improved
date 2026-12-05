# Island plugins

Optional island activities built on the plugin API. Install one by linking it into the plugin folder, then enable it in Settings → Plugins:

```bash
ln -s "$PWD/plugins/islandTimer" ~/.config/dms/plugins/
```

| Plugin | Shows | Needs |
|---|---|---|
| islandTimer | Pomodoro focus and break timer with start, pause, skip, reset | |
| islandSysmon | CPU, memory and temperature rings when opened | |
| islandWallpaper | Previous, next and pause for wallpaper rotation | |
| islandDocker | Containers with status, problems, CPU and memory; stop, restart, logs | `docker`, user in the `docker` group |
| islandCi | Latest GitHub Actions run of a repository | `gh`, logged in |

Open any of them with `dms ipc call island open <plugin id>`.
