local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.audible_bell = "Disabled"

-- From WSL, point Windows WezTerm at this same file once:
-- setx.exe WEZTERM_CONFIG_FILE "$(wslpath -w "$HOME/.dotfiles/home/.config/wezterm/wezterm.lua")"
if wezterm.target_triple:find("windows") then
  config.default_domain = "WSL:NixOS"
end

return config
