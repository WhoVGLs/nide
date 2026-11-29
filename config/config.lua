-- NIDE configuration
-- Copy this file to ~/.config/nide/config.lua and adjust it.
--
-- Binding format:
--   nide.bind("modifier+key", "action", "argument")
--
-- Modifiers: shift, ctrl, alt, super (can be combined with +).
-- Actions  : spawn (run a command), close, maximize, fullscreen, launcher,
--            switcher, quit.
--
-- nide.maximize_margin sets the gap in pixels around maximized and snapped
-- windows. Fullscreen always fills the output. Default: 8.
nide.maximize_margin = 8

-- Wallpaper. The default is a solid dark blue. Use a color, a PNG image, or
-- a table with both (the color fills letterboxed areas and acts as fallback).
--
-- nide.wallpaper = "#101b2d"
-- nide.wallpaper = "/home/me/Pictures/wallpaper.png"
-- nide.wallpaper = {
--     image = "~/Pictures/wallpaper.png",
--     color = "#101b2d",
--     fit = "cover", -- cover, contain, stretch, center, or tile
-- }

-- Replace with your favorite Wayland terminal: foot, kitty, alacritty, etc.
local terminal = "dolphin"
local file = "dolphin"

-- Super+W opens a terminal.
nide.bind("super+w", "spawn", terminal)

-- Super+F opens the file manager.
nide.bind("super+f", "spawn", file)

-- Super+C closes the focused application/window.
nide.bind("super+c", "close")

-- Super+M maximizes; Super+S toggles fullscreen.
nide.bind("super+m", "maximize")
nide.bind("super+s", "fullscreen")

-- Super+Tab opens the built-in launcher. Search applications, or switch
-- between open windows using the tabs.
nide.bind("super+tab", "launcher")

-- Alt+Tab opens the launcher on Open Windows and cycles through windows.
-- Release Alt to focus the selected window; Alt+Shift+Tab cycles backwards.
nide.bind("alt+tab", "switcher")
nide.bind("alt+shift+tab", "switcher")

-- Optional: quit the compositor.
nide.bind("super+shift+q", "quit")

-- You can add more bindings, for example:
-- nide.bind("super+Return", "spawn", terminal)
-- nide.bind("super+d", "spawn", "fuzzel")
