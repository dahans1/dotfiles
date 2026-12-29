local wezterm = require("wezterm")
local font = require("font")
local config = wezterm.config_builder()

config.audible_bell = "Disabled"
config.font = wezterm.font(font)

if wezterm.target_triple:find("windows") then
  config.default_domain = "WSL:NixOS"
end

return config
