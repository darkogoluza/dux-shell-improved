# Island plugins

Optional island activities built on the plugin API. Install one by linking it into the plugin folder, then enable it in Settings → Plugins:

```bash
ln -s "$PWD/plugins/islandDocker" ~/.config/dms/plugins/
```

| Plugin | Shows | Needs |
|---|---|---|
| islandSysmon | Appears only under strain: CPU above 90% for 30 s, memory above 90%, CPU above 85° | |
| islandWallpaper | A few seconds after the wallpaper changes, with previous and next | |
| islandDocker | Appears when a container crashed in the last 10 minutes or is unhealthy; opening lists all containers with CPU and memory | `docker`, user in the `docker` group |
| islandCi | A run started in the last 30 minutes: running, a short pass, or a failure that stays until opened | `gh`, logged in |

Each one shows itself only when it has news. Opening an alert marks it seen, and it stays hidden until it changes.
