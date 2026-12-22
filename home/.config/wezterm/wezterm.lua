local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.audible_bell = "Disabled"
local family = os.getenv("DEFAULT_MONOSPACE_FONT")
if family and family ~= "" then
  config.font = wezterm.font(family)
end

if wezterm.target_triple:find("windows") then
  config.default_domain = "WSL:NixOS"
end

return config
