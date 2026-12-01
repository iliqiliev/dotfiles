local wezterm = require("wezterm")
local config = wezterm.config_builder()
local gui = wezterm.gui
local mux = wezterm.mux

---@return string
local function detect_color_scheme()
   local theme = "Catppuccin Mocha"
   local fgbg = "15;0"

   if gui and gui.get_appearance():find("Light") then
      theme = "Catppuccin Latte"
      fgbg = "0;15"
   end

   config.set_environment_variables = {
      BAT_THEME = theme,
      COLORFGBG = fgbg,
   }

   return theme
end

config.color_scheme = detect_color_scheme()
config.default_prog = {
   "brush",
   "--rcfile",
   wezterm.home_dir .. "/.config/bash/bashrc",
}
config.enable_scroll_bar = true
config.font = wezterm.font("AdwaitaMono Nerd Font Mono")
config.font_dirs = { wezterm.home_dir .. "/AppData/Local/Microsoft/Windows/Fonts" }
config.mouse_bindings = {
   {
      event = { Up = { streak = 1, button = "Left" } },
      action = "OpenLinkAtMouseCursor",
   },
   {
      event = { Up = { streak = 2, button = "Left" } },
      action = "Nop",
   },
   {
      event = { Up = { streak = 3, button = "Left" } },
      action = "Nop",
   },
   {
      event = { Up = { streak = 1, button = "Left" } },
      mods = "ALT",
      action = "Nop",
   },
   {
      event = { Up = { streak = 1, button = "Left" } },
      mods = "SHIFT",
      action = "Nop",
   },
   {
      event = { Up = { streak = 1, button = "Left" } },
      mods = "ALT|SHIFT",
      action = "Nop",
   },
}
-- Draw with Direct3D (through ANGLE) instead of OpenGL.
config.prefer_egl = true
config.scrollback_lines = 20000
config.window_decorations = "INTEGRATED_BUTTONS"

wezterm.on("gui-startup", function(cmd)
   local _, _, window = mux.spawn_window(cmd or {})
   window:gui_window():maximize()
end)

return config
