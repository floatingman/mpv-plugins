-- auto_delete.lua
-- Delete the played file when playback ends, if AT LEAST `percent` of it was
-- actually watched (accumulated playback time; seeks excluded), and only while
-- the feature is enabled. Toggle at runtime with Alt+x (OSD feedback).
-- Config: ~/.config/mpv/script-opts/auto_delete.conf

local mp    = require 'mp'
local msg   = require 'mp.msg'
local opt   = require 'mp.options'
local utils = require 'mp.utils'

local opts = { enabled = false, percent = 75 }
opt.read_options(opts, "auto_delete")

local watched  = 0.0  -- seconds actually played (seeks excluded)
local last_pos = nil  -- last observed time-pos
local cur_path = nil  -- path of the file currently loaded
local duration = nil  -- seconds, cached at file-loaded

local function on_start_file()
    watched  = 0.0
    last_pos = nil
    duration = nil
    local p = mp.get_property("path")
    if p == nil or p:match("^[%a][%w+.-]*://") then
        cur_path = nil
    else
        local wd = mp.get_property("working-directory") or utils.getcwd()
        cur_path = wd and utils.join_path(wd, p) or p
    end
end

local function on_file_loaded()
    duration = mp.get_property_number("duration")
end

mp.register_event("start-file", on_start_file)
mp.register_event("file-loaded", on_file_loaded)

-- time-pos advances < 1s per observer callback during normal playback, even at
-- high --speed (deltas are media-time, not wall-time). A larger jump either
-- direction is a seek and counts as nothing watched. Paused time never fires
-- the observer, so it accumulates nothing.
mp.observe_property("time-pos", "number", function(_, pos)
    if pos == nil then return end
    if last_pos ~= nil then
        local delta = pos - last_pos
        if delta > 0 and delta <= 1.0 then
            watched = watched + delta
        end
    end
    last_pos = pos
end)

local function toggle()
    opts.enabled = not opts.enabled
    mp.osd_message("auto-delete: " .. (opts.enabled and "ON" or "OFF"))
    msg.info("toggled: enabled=" .. tostring(opts.enabled))
end

mp.add_key_binding("alt+x", "toggle-auto-delete", toggle)

mp.register_event("end-file", function(ev)
    if not opts.enabled then return end
    if ev.reason ~= "eof" and ev.reason ~= "stop" and ev.reason ~= "quit" then
        return  -- never delete on load errors or playlist redirects
    end
    if cur_path == nil then
        return  -- URLs/streams are not local files
    end
    if duration == nil or duration <= 0 then return end
    local pct = math.min(100, watched / duration * 100)
    msg.info(string.format("end-file (%s): watched %.1f%% of %s", ev.reason, pct, cur_path))
    if pct >= opts.percent then
        local ok, err = os.remove(cur_path)
        if ok then
            msg.info("deleted: " .. cur_path)
            mp.osd_message("auto-delete: deleted " .. (cur_path:match("([^/\\]+)$") or cur_path))
        else
            msg.error("delete failed for " .. cur_path .. ": " .. tostring(err))
            mp.osd_message("auto-delete: delete failed", 3)
        end
    end
end)
