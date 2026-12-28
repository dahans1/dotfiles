local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.audible_bell = "Disabled"
local font_path = wezterm.config_dir .. "/../font.json"
wezterm.add_to_config_reload_watch_list(font_path)
local font_file = assert(io.open(font_path))
config.font = wezterm.font(wezterm.json_parse(font_file:read("*a")).family)
font_file:close()

if wezterm.target_triple:find("windows") then
  config.default_domain = "WSL:NixOS"
end

return config
