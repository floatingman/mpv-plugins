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

### `cleanmedia_timeline`

Marks the sections a [cleanmedia](https://github.com/MikeBlom/cleanmedia) scan flagged (profanity, nudity, violence) on the OSC timeline, one color per category.

- **Input:** the scan sidecar `<video stem>.cleanmedia.json` next to the playing file (written by `cleanmedia scan`). When playing a rendered `<stem> (Clean).<ext>`, the original's `<stem>.cleanmedia.json` is used (`clean_fallback=yes`). URLs/streams are ignored.
- **Display:** the script publishes the sections and the OSC draws them. On every file load and toggle it broadcasts `script-message cleanmedia-ranges <json>` with `{"alpha": 0-255, "ranges": [{"start": <sec>, "end": <sec>, "color": "<BBGGRR>", "label": "<ASS-escaped text>"}]}`, and re-sends it when any script sends `script-message cleanmedia-ranges-request`. An OSC must handle that message to draw the bands and may show a section's `label` while the pointer is over it (the author's ModernX build does both, via `render_cleanmedia_ranges` and `cleanmedia_hover_label`); an unmodified OSC shows nothing.
- **Labels:** the matched words of a section, e.g. `Profanity: fuck, shit`, or `Nudity: female breast exposed` (detector labels are written as words, a label that only repeats the category is left out, and a long word list is cut after 80 characters).
- **Jump:** `Alt+→` and `Alt+←` seek to the next / previous visible section and caption it at the top of the video for 4 seconds: position among the sections, category, time range and the words. `Alt+←` first rewinds to the start of the section under the playhead, so leaving a section backwards takes two presses.
- **Toggles:** `c` shows/hides all sections; `Alt+p`, `Alt+n`, `Alt+v` show/hide profanity, nudity, violence, each with an OSD summary. Hidden sections are skipped by the jump keys. Rebind in `input.conf` with:
  ```
  c         script-binding cleanmedia_timeline/toggle-timeline
  alt+p     script-binding cleanmedia_timeline/toggle-profanity
  alt+n     script-binding cleanmedia_timeline/toggle-nudity
  alt+v     script-binding cleanmedia_timeline/toggle-violence
  alt+left  script-binding cleanmedia_timeline/prev-section
  alt+right script-binding cleanmedia_timeline/next-section
  ```

#### Configuration (`script-opts/cleanmedia_timeline.conf`)

| Option | Default | Description |
|---|---|---|
| `enabled` | `yes` | Show sections when a sidecar is found (`c` toggles at runtime). |
| `show_profanity` | `yes` | Show profanity sections (`Alt+p`). |
| `show_nudity` | `yes` | Show nudity sections (`Alt+n`). |
| `show_violence` | `yes` | Show violence sections (`Alt+v`). |
| `color_profanity` | `FFC107` | Band color, `RRGGBB` hex (leading `#` optional). |
| `color_nudity` | `FF4FD8` | Band color, `RRGGBB` hex. |
| `color_violence` | `FF3B30` | Band color, `RRGGBB` hex. |
| `alpha` | `48` | Band transparency, `0` (opaque) to `255` (invisible). |
| `clean_fallback` | `yes` | For `<stem> (Clean).<ext>`, also use `<stem>.cleanmedia.json`. |

Per-launch override example:

```bash
mpv --script-opts=cleanmedia_timeline-show_nudity=no,cleanmedia_timeline-alpha=96 video.mkv
```
