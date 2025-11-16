-- These are the basic's for using wezterm.
-- Mux is the mutliplexes for windows etc inside of the terminal
-- Action is to perform actions on the terminal
local wezterm = require 'wezterm'
local mux = wezterm.mux
local act = wezterm.action

-- These are vars to put things in later (i dont use em all yet)
local config = {}
local keys = {}
local mouse_bindings = {}
local launch_menu = {}

-- This is for newer wezterm versions to use the config builder 
if wezterm.config_builder then
  config = wezterm.config_builder()
end

-----------------------------------------------------------
-- 🧱 DEFAULT CONFIG SETTINGS
-----------------------------------------------------------

-- Color scheme, Wezterm has 100s of them you can see here:
-- https://wezfurlong.org/wezterm/colorschemes/index.html
config.color_scheme = 'Apple System Colors'

-- This is my chosen font, we will get into installing fonts on windows later
config.font = wezterm.font {
  family = 'Hack Nerd Font',
  harfbuzz_features = { 'calt=1', 'clig=0', 'liga=0' },
}
config.font_size = 10
config.initial_cols = 160
config.initial_rows = 45
config.launch_menu = launch_menu

-- Makes my cursor blink 
config.default_cursor_style = 'SteadyBlock'

-- Disable built-in key bindings so we can customize fully
config.disable_default_key_bindings = true

-- Allow Ctrl+V to paste from clipboard
config.keys = {
  { key = 'V', mods = 'CTRL', action = act.PasteFrom 'Clipboard' },
  { key = '=', mods = 'CTRL', action = act.IncreaseFontSize },
  { key = '-', mods = 'CTRL', action = act.DecreaseFontSize },
  { key = '0', mods = 'CTRL', action = act.ResetFontSize },
}

-----------------------------------------------------------
-- 🖱️ MOUSE BINDINGS
-----------------------------------------------------------
-- There are mouse binding to mimic Windows Terminal and let you copy
-- To copy just highlight something and right click. Simple
mouse_bindings = {
  {
    event = { Down = { streak = 3, button = 'Left' } },
    action = wezterm.action.SelectTextAtMouseCursor 'SemanticZone',
    mods = 'NONE',
  },
  {
    event = { Down = { streak = 1, button = "Right" } },
    mods = "NONE",
    action = wezterm.action_callback(function(window, pane)
      local has_selection = window:get_selection_text_for_pane(pane) ~= ""
      if has_selection then
        window:perform_action(act.CopyTo("ClipboardAndPrimarySelection"), pane)
        window:perform_action(act.ClearSelection, pane)
      else
        window:perform_action(act({ PasteFrom = "Clipboard" }), pane)
      end
    end),
  },
}
config.mouse_bindings = mouse_bindings

-----------------------------------------------------------
-- 🌈 VISUAL TWEAKS
-----------------------------------------------------------

-- Make my foreground (text, etc.) brighter than my background
config.foreground_text_hsb = {
  hue = 1.0,
  saturation = 1.2,
  brightness = 1.5,
}

-- Optional: background image example
-- config.background = {
--   {
--     source = { File = {path = 'C:/Users/someuserboi/Pictures/Backgrounds/theone.gif', speed = 0.2}},
--     opacity = 1,
--     width = "100%",
--     hsb = {brightness = 0.5},
--   }
-- }

-- IMPORTANT: Sets WSL2 UBUNTU-22.04 as the default when opening Wezterm
config.default_domain = 'WSL:Ubuntu'

-----------------------------------------------------------
-- 💚 TMUX-LIKE BEHAVIOR AND THEME
-----------------------------------------------------------

-- Terminal behavior
config.term = "xterm-256color"
config.enable_tab_bar = true
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = false
config.tab_bar_at_bottom = true
config.window_decorations = "TITLE | RESIZE"
config.audible_bell = "Disabled"
config.check_for_updates = false

 --Colors inspired by your tmux.conf
config.colors = {
  tab_bar = {
    background = "#1c1c1c",
    active_tab = {
      bg_color = "#98fb98", -- pale green
      fg_color = "black",
      intensity = "Bold",
    },
    inactive_tab = {
      bg_color = "#1c1c1c",
      fg_color = "#777777",
    },
    inactive_tab_hover = {
      bg_color = "#2a2a2a",
      fg_color = "#aaaaaa",
    },
    new_tab = {
      bg_color = "#1c1c1c",
      fg_color = "#777777",
    },
    new_tab_hover = {
      bg_color = "#555555",
      fg_color = "black",
    },
  },
  split = "#98fb98", -- active pane border color
}

config.window_frame = {
  inactive_titlebar_bg = "#1c1c1c",
  active_titlebar_bg = "#1c1c1c",
  inactive_titlebar_fg = "#777777",
  active_titlebar_fg = "#98fb98",
}

-- Pane border visibility and tone
config.inactive_pane_hsb = {
  saturation = 0.9,
  brightness = 0.6,
}

-----------------------------------------------------------
-- 🎹 KEY BINDINGS (TMUX STYLE)
-----------------------------------------------------------

config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 1000 }

-- Add tmux-like key bindings
for _, b in ipairs({
  { key = "r", mods = "LEADER", action = act.ReloadConfiguration }, -- reload config
  { key = "-", mods = "LEADER", action = act.SplitVertical { domain = "CurrentPaneDomain" } },
  { key = "|", mods = "LEADER|SHIFT", action = act.SplitHorizontal { domain = "CurrentPaneDomain" } },
  { key = "h", mods = "LEADER", action = act.ActivatePaneDirection "Left" },
  { key = "j", mods = "LEADER", action = act.ActivatePaneDirection "Down" },
  { key = "k", mods = "LEADER", action = act.ActivatePaneDirection "Up" },
  { key = "l", mods = "LEADER", action = act.ActivatePaneDirection "Right" },
  { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
  { key = "c", mods = "LEADER", action = act.SpawnTab "CurrentPaneDomain" },
  { key = "x", mods = "LEADER", action = act.CloseCurrentPane { confirm = true } },
  { key = "n", mods = "LEADER", action = act.ActivateTabRelative(1) },  -- next tab
  { key = "p", mods = "LEADER", action = act.ActivateTabRelative(-1) }, -- previous tab
}) do
  table.insert(config.keys, b)
end

-----------------------------------------------------------
-- 🕓 STATUS LINE (bottom-right like tmux)
-----------------------------------------------------------

config.status_update_interval = 1000
wezterm.on("update-status", function(window, pane)
  local time = wezterm.strftime("%H:%M")
  local date = wezterm.strftime("%d-%b")
  local zoomed = pane:is_zoomed() and "ZOOM " or ""
  local leader = window:leader_is_active() and "CMD " or ""
  local right_status = string.format(" %s%s%s %s ", leader, zoomed, time, date)
  window:set_right_status(wezterm.format({
    { Background = { Color = "#1c1c1c" } },
    { Foreground = { Color = "#777777" } },
    { Text = right_status },
  }))
end)

-----------------------------------------------------------
-- ✅ RETURN CONFIG
-----------------------------------------------------------
return config
