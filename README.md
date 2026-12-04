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

Moves to trash (or permanently deletes) the played local file when playback ends (`eof`, `stop`, or `quit`), if **at least** a configurable percentage of the video was actually watched and the feature is enabled.

- **Watched time vs. seek position:** Tracks accumulated playback time by summing `time-pos` deltas (`0 < delta <= 1s`). Seeking forward/backward and paused time do not count as watched.
- **Safe by default:** Starts disabled on each launch, moves files to the OS trash/Recycle Bin by default (`trash=yes`), never silently falls back to permanent deletion if trash fails (an unusable OS trash moves the file to a same-filesystem fallback trash folder instead; only when that fails too is the error reported and the file kept), and ignores URLs/streams or `error`/`redirect` endings.
- **Cross-platform:** Works on Linux (`gio trash`, falling back to `trash-put`, then to a fallback `.Trash-<uid>` folder on the same filesystem when the OS trash is unusable, e.g. network mounts whose trash folder exists but belongs to another uid; the standard `info`/`files` layout with a `.trashinfo` recording the original path is used, and the log line records where the file went), macOS (`/usr/bin/trash` on macOS 14+, falling back to Finder via `osascript`; hotkey `Option+x`), and Windows (PowerShell `FileSystem.DeleteFile` with `SendToRecycleBin` over UTF-8 stdin). With `trash=no`, uses Lua `os.remove` on all platforms.
- **Runtime toggle:** Press `Alt+x` to toggle on/off with OSD feedback. Rebind in `input.conf` with:
  ```
  F8 script-binding auto_delete/toggle-auto-delete
  ```

#### Configuration (`script-opts/auto_delete.conf`)

| Option | Default | Description |
|---|---|---|
| `enabled` | `no` | Enable auto-delete at startup (`yes` or `no`). |
| `percent` | `75` | Delete the file when at least this percentage (`0-100`) was watched. |
| `trash` | `yes` | Move files to the OS trash/Recycle Bin (`yes`) or permanently delete with `os.remove` (`no`). |

Per-launch override example:

```bash
mpv --script-opts=auto_delete-enabled=yes,auto_delete-percent=50 video.mp4
```
