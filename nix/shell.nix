{ linkConfig, ... }:
{
  xdg.configFile = linkConfig [ "wezterm/wezterm.lua" ];
}
