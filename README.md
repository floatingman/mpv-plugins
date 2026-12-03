# mpv-plugins

A collection of Lua plugins for [mpv](https://mpv.io/).

The repository mirrors mpv's configuration directory layout (`scripts/` and `script-opts/`).

## Installation

Copy or symlink the files for any plugin you want into your mpv config directory (`~/.config/mpv/` on Linux/macOS, `%APPDATA%/mpv/` on Windows):

```bash
cp scripts/auto_delete.lua ~/.config/mpv/scripts/
cp script-opts/auto_delete.conf ~/.config/mpv/script-opts/
```

## Plugins

### `auto_delete`

Deletes the played local file when playback ends (`eof`, `stop`, or `quit`), if **at least** a configurable percentage of the video was actually watched and the feature is enabled.

- **Watched time vs. seek position:** Tracks accumulated playback time by summing `time-pos` deltas (`0 < delta <= 1s`). Seeking forward/backward and paused time do not count as watched.
- **Safe by default:** Starts disabled on each launch and never deletes URLs/streams or files that end due to `error` or `redirect`. Deletion uses `os.remove` (permanent, not moved to trash).
- **Cross-platform:** Works on Linux, macOS (`Option+x`), and Windows (uses standard mpv Lua APIs and `os.remove`; modern Windows 10/11 mpv builds ship a UTF-8 manifest for Unicode paths).
- **Runtime toggle:** Press `Alt+x` to toggle on/off with OSD feedback. Rebind in `input.conf` with:
  ```
  F8 script-binding auto_delete/toggle-auto-delete
  ```

#### Configuration (`script-opts/auto_delete.conf`)

| Option | Default | Description |
|---|---|---|
| `enabled` | `no` | Enable auto-delete at startup (`yes` or `no`). |
| `percent` | `75` | Delete the file when at least this percentage (`0-100`) was watched. |

Per-launch override example:

```bash
mpv --script-opts=auto_delete-enabled=yes,auto_delete-percent=50 video.mp4
```
