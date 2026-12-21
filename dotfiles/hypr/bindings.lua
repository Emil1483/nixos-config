-- Omarchy default keybindings, adapted to the apps installed on this machine.
-- Every bind has a description so it shows up in the SUPER + K menu.

local scripts  = os.getenv("HOME") .. "/.config/hypr/scripts"
local terminal = "terminator"
local browser  = "google-chrome-stable"

local function bind(keys, dispatcher, description, opts)
    opts = opts or {}
    opts.description = description
    return hl.bind(keys, dispatcher, opts)
end

local function exec(cmd) return hl.dsp.exec_cmd(cmd) end
local function webapp(url) return exec(browser .. " --app=" .. url) end

---------------------
---- APPLICATIONS ---
---------------------

bind("SUPER + RETURN",            exec(terminal),                          "Terminal")
bind("SUPER + SHIFT + F",         exec("nautilus --new-window"),           "File manager")
bind("SUPER + SHIFT + RETURN",    exec(browser),                           "Browser")
bind("SUPER + SHIFT + B",         exec(browser),                           "Browser")
bind("SUPER + SHIFT + ALT + B",   exec(browser .. " --incognito"),         "Browser (private)")
bind("SUPER + SHIFT + M",         exec("spotify"),                         "Music")
bind("SUPER + SHIFT + N",         exec("code"),                            "Editor")
bind("SUPER + SHIFT + T",         exec(terminal .. " -T Activity -x btop"),            "Activity")
bind("SUPER + SHIFT + D",         exec(terminal .. " -x lazydocker"),      "Docker")
bind("SUPER + SHIFT + G",         exec("signal-desktop"),                  "Signal")
bind("SUPER + SHIFT + O",         exec("obsidian"),                        "Obsidian")
bind("SUPER + SHIFT + SLASH",     exec("1password"),                       "Passwords")

bind("SUPER + SHIFT + A",         webapp("https://chatgpt.com"),           "ChatGPT")
bind("SUPER + SHIFT + ALT + A",   webapp("https://grok.com"),              "Grok")
bind("SUPER + SHIFT + C",         webapp("https://app.hey.com/calendar/weeks/"), "Calendar")
bind("SUPER + SHIFT + E",         webapp("https://app.hey.com"),           "Email")
bind("SUPER + SHIFT + Y",         webapp("https://youtube.com/"),          "YouTube")
bind("SUPER + SHIFT + ALT + G",   webapp("https://web.whatsapp.com/"),     "WhatsApp")
bind("SUPER + SHIFT + CTRL + G",  webapp("https://messages.google.com/web/conversations"), "Google Messages")
bind("SUPER + SHIFT + X",         webapp("https://x.com/"),                "X")
bind("SUPER + SHIFT + ALT + X",   webapp("https://x.com/compose/post"),    "X Post")

---------------------
----   MENUS     ----
---------------------

bind("SUPER + SPACE",             exec("kill $(pidof rofi) || rofi -show drun"), "Launch apps")
bind("SUPER + ALT + SPACE",       exec(scripts .. "/menu.sh"),             "Omarchy menu")
-- Copilot key (right of AltGr): it sends SUPER + SHIFT + F23, which is keycode 201.
bind("SUPER + SHIFT + code:201",  exec(scripts .. "/menu.sh"),             "Omarchy menu (Copilot key)")
bind("SUPER + ESCAPE",            exec(scripts .. "/menu.sh system"),      "System menu")
bind("XF86PowerOff",              exec(scripts .. "/menu.sh system"),      "Power menu", { locked = true })
bind("SUPER + K",                 exec(scripts .. "/keybindings.sh"),      "Show keybindings")
bind("SUPER + CTRL + E",          exec("rofi -show emoji -modi emoji"),    "Emoji picker")
bind("SUPER + CTRL + SHIFT + SPACE", exec(scripts .. "/theme-menu.sh"),    "Theme menu")
bind("SUPER + CTRL + SPACE",      exec(scripts .. "/background.sh next"),  "Next background")

---------------------
----  CLIPBOARD  ----
---------------------

bind("SUPER + C",                 hl.dsp.send_shortcut({ mods = "CTRL",  key = "Insert" }), "Universal copy")
bind("SUPER + V",                 hl.dsp.send_shortcut({ mods = "SHIFT", key = "Insert" }), "Universal paste")
bind("SUPER + X",                 hl.dsp.send_shortcut({ mods = "CTRL",  key = "X" }),      "Universal cut")
bind("SUPER + CTRL + V",          exec("cliphist list | rofi -dmenu -p Clipboard -display-columns 2 | cliphist decode | wl-copy"), "Clipboard manager")

---------------------
----   WINDOWS   ----
---------------------

bind("SUPER + W",                 hl.dsp.window.close(),                   "Close window")
bind("CTRL + ALT + DELETE", function()
    for _, w in ipairs(hl.get_windows()) do
        hl.dispatch(hl.dsp.window.close({ window = "address:" .. w.address }))
    end
end, "Close all windows")

bind("SUPER + J",                 hl.dsp.layout("togglesplit"),            "Toggle split")
bind("SUPER + P",                 hl.dsp.window.pseudo(),                  "Pseudo window")
bind("SUPER + T",                 hl.dsp.window.float({ action = "toggle" }), "Toggle floating/tiling")
bind("SUPER + F",                 hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }), "Full screen")
bind("SUPER + CTRL + F",          hl.dsp.window.fullscreen_state({ internal = 0, client = 2 }), "Tiled full screen")
bind("SUPER + ALT + F",           hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }), "Full width")
bind("SUPER + O", function()
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    hl.dispatch(hl.dsp.window.pin({ action = "toggle" }))
end, "Pop window out (float & pin)")
bind("SUPER + BACKSPACE",         hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }), "Toggle window transparency")

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    bind("SUPER + " .. dir,         hl.dsp.focus({ direction = dir }),       "Move focus " .. dir)
    bind("SUPER + SHIFT + " .. dir, hl.dsp.window.swap({ direction = dir }), "Swap window " .. dir)
end

bind("ALT + TAB",                 hl.dsp.window.cycle_next(),              "Cycle to next window")
bind("ALT + SHIFT + TAB",         hl.dsp.window.cycle_next({ next = false }), "Cycle to previous window")

bind("SUPER + minus",             hl.dsp.window.resize({ x = -100, y = 0,    relative = true }), "Shrink window width",  { repeating = true })
bind("SUPER + equal",             hl.dsp.window.resize({ x = 100,  y = 0,    relative = true }), "Expand window width",  { repeating = true })
bind("SUPER + SHIFT + minus",     hl.dsp.window.resize({ x = 0,    y = -100, relative = true }), "Shrink window height", { repeating = true })
bind("SUPER + SHIFT + equal",     hl.dsp.window.resize({ x = 0,    y = 100,  relative = true }), "Expand window height", { repeating = true })

bind("SUPER + mouse:272",         hl.dsp.window.drag(),                    "Move window",   { mouse = true })
bind("SUPER + mouse:273",         hl.dsp.window.resize(),                  "Resize window", { mouse = true })

---------------------
----  WORKSPACES ----
---------------------

for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    bind("SUPER + " .. key,         hl.dsp.focus({ workspace = i }),         "Switch to workspace " .. i)
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }),   "Move window to workspace " .. i)
end

bind("SUPER + TAB",               hl.dsp.focus({ workspace = "e+1" }),     "Next workspace")
bind("SUPER + SHIFT + TAB",       hl.dsp.focus({ workspace = "e-1" }),     "Previous workspace")
bind("SUPER + CTRL + TAB",        hl.dsp.focus({ workspace = "previous" }), "Former workspace")
bind("SUPER + mouse_down",        hl.dsp.focus({ workspace = "e+1" }),     "Scroll to next workspace")
bind("SUPER + mouse_up",          hl.dsp.focus({ workspace = "e-1" }),     "Scroll to previous workspace")

bind("SUPER + S",                 hl.dsp.workspace.toggle_special("scratchpad"), "Toggle scratchpad")
bind("SUPER + ALT + S",           hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }), "Move window to scratchpad")

---------------------
----   GROUPS    ----
---------------------

bind("SUPER + G",                 hl.dsp.group.toggle(),                   "Toggle window grouping")
bind("SUPER + ALT + G",           hl.dsp.window.move({ out_of_group = true }), "Move window out of group")
bind("SUPER + ALT + TAB",         hl.dsp.group.next(),                     "Next window in group")
bind("SUPER + ALT + SHIFT + TAB", hl.dsp.group.prev(),                     "Previous window in group")
bind("SUPER + CTRL + left",       hl.dsp.group.prev(),                     "Previous window in group")
bind("SUPER + CTRL + right",      hl.dsp.group.next(),                     "Next window in group")
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    bind("SUPER + ALT + " .. dir,   hl.dsp.window.move({ into_group = dir }), "Move window into group " .. dir)
end

---------------------
----  UTILITIES  ----
---------------------

bind("SUPER + SHIFT + SPACE",     exec("wayle panel toggle"),              "Toggle top bar")
bind("SUPER + COMMA",             exec("wayle notify dismiss-all"),        "Dismiss notifications")
bind("SUPER + CTRL + COMMA",      exec("wayle notify dnd"),                "Toggle silencing notifications")
bind("SUPER + CTRL + I",          exec(scripts .. "/toggle.sh hypridle"),  "Toggle idle locking")
bind("SUPER + CTRL + N",          exec(scripts .. "/toggle.sh hyprsunset"), "Toggle nightlight")
bind("SUPER + CTRL + L",          exec("hyprlock"),                        "Lock screen")

bind("PRINT",                     exec(scripts .. "/screenshot.sh region"), "Screenshot of region")
bind("SHIFT + PRINT",             exec(scripts .. "/screenshot.sh window"), "Screenshot of window")
bind("CTRL + PRINT",              exec(scripts .. "/screenshot.sh output"), "Screenshot of display")
bind("ALT + PRINT",               exec(scripts .. "/screenrecord.sh"),      "Toggle screen recording")
bind("SUPER + PRINT",             exec("hyprpicker -a"),                    "Color picker")

---------------------
----    MEDIA    ----
---------------------

local media = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume",  exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), "Volume up",       media)
bind("XF86AudioLowerVolume",  exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      "Volume down",     media)
bind("XF86AudioMute",         exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     "Mute",            { locked = true })
bind("XF86AudioMicMute",      exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   "Mute microphone", { locked = true })
bind("XF86MonBrightnessUp",   exec("brightnessctl -e4 -n2 set 5%+"),                  "Brightness up",   media)
bind("XF86MonBrightnessDown", exec("brightnessctl -e4 -n2 set 5%-"),                  "Brightness down", media)
bind("XF86AudioNext",         exec("playerctl next"),                                 "Next track",      { locked = true })
bind("XF86AudioPrev",         exec("playerctl previous"),                             "Previous track",  { locked = true })
bind("XF86AudioPlay",         exec("playerctl play-pause"),                           "Play/pause",      { locked = true })
bind("XF86AudioPause",        exec("playerctl play-pause"),                           "Play/pause",      { locked = true })
