agent-sandbox:
{
  config,
  lib,
  pkgs,
  windowsHome,
  ...
}:
let
  user = config.wsl.defaultUser;
  hm = config.home-manager.users.${user};
  state = command: "${hm.xdg.stateHome}/${command}-sandbox";
  agents = import ./agents.nix {
    inherit (config.home-manager.extraSpecialArgs) pkgsUnstable;
    inherit
      config
      hm
      lib
      pkgs
      state
      windowsHome
      ;
  };
  mkAgent = import ./mk-agent.nix {
    sandbox = agent-sandbox.lib.${pkgs.stdenv.hostPlatform.system};
    inherit
      config
      hm
      lib
      pkgs
      state
      ;
  };
  unsandboxed = lib.filter (package: agents ? ${package.meta.mainProgram or ""}) hm.home.packages;
in
{
  environment.systemPackages = lib.mapAttrsToList mkAgent agents;

  assertions = [
    {
      assertion = unsandboxed == [ ];
      message = "Remove ${
        lib.concatMapStringsSep ", " lib.getName unsandboxed
      } from Home Manager's home.packages. The per-user profile comes first on PATH, so it would run without the sandbox.";
    }
  ];

  # The sandbox gives an agent this user's Nix access, and a trusted user is as good as root.
  nix.settings.trusted-users = lib.mkForce [ "root" ];

  home-manager.users.${user} = import ./home.nix { inherit agents state; };
}
