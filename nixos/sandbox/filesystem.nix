{ hm, state }:
command:
{ roDirs, rwDirs }:
let
  inherit (hm) home xdg;
  dotfiles = "${home.homeDirectory}/.dotfiles/home";
in
{
  filesystem = {
    allow = [
      "@git:common-dir"
      (state command)
      # Both are private to the session. nono's defaults make /tmp write-only and
      # leave /dev/shm out.
      "/tmp"
      "/dev/shm"
    ]
    ++ rwDirs;
    read = [
      "${xdg.dataHome}/mise"
      # ~/.config/mise can hold tokens too, so agents get only the folder in the checkout.
      "${dotfiles}/.config/mise"
      # Home Manager links files into these. The /home mask drops a link unless
      # its folder is shared.
      "${xdg.configHome}/git"
      "${xdg.configHome}/fontconfig"
    ]
    ++ roDirs;
    read_file = [ "${dotfiles}/.gitconfig" ];
  };
  extra_masks = [
    # WSL's Landlock ABI cannot block connections to Unix socket paths.
    "/home"
    "/mnt"
    # These two start programs outside the sandbox.
    "/run/WSL"
    "/run/docker-cli.sock"
    "/dev/shm"
    "$WORKDIR/.env"
    "$WORKDIR/.env.local"
  ];
}
