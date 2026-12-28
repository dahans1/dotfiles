local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.audible_bell = "Disabled"
-- Absent until the first rebuild links it.
local font_file = io.open(wezterm.config_dir .. "/../font.json")
if font_file then
  config.font = wezterm.font(wezterm.json_parse(font_file:read("*a")).family)
  font_file:close()
end

if wezterm.target_triple:find("windows") then
  config.default_domain = "WSL:NixOS"
end

return config
