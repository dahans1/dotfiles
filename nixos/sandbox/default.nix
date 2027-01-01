{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:
let
  sessionDir = "/home/agent/pi-sessions";
  zedDatabase = "/mnt/c/Users/San/AppData/Local/Zed/db/0-stable";

  # Docker builds this kit when it creates a sandbox.
  # https://docs.docker.com/sandboxes/kits/author/
  kit = pkgs.writeTextDir "pi.yaml" (
    "# syntax=docker/sandbox-kit:3\n"
    + builtins.toJSON {
      schemaVersion = "3";
      kind = "mixin";
      displayName = "Pi from the dotfiles";
      capabilities = [
        {
          type = "com.docker.sandbox/git-identity@1";
          optional = true;
        }
        {
          type = "com.docker.sandbox/network-policy@1";
          config.runtime.allow = [
            "api.anthropic.com"
            "cache.nixos.org"
            "mcp.context7.com"
          ];
        }
        (bearerToken "claude-subscription" "CLAUDE_CODE_OAUTH_TOKEN" "api.anthropic.com")
        (bearerToken "context7" "CONTEXT7_API_KEY" "mcp.context7.com")
        # Deleting a sandbox keeps only this, so an extension that Pi added is gone.
        {
          type = "com.docker.sandbox/volume@1";
          config.path = sessionDir;
        }
        {
          type = "com.docker.sandbox/lifecycle@1";
          config.files = lib.mapAttrsToList (name: content: {
            path = "/home/agent/.pi/agent/${name}";
            inherit content;
          }) agentFiles;
        }
      ];
    }
  );

  # The proxy outside the sandbox adds the token. Pi sees a placeholder.
  bearerToken = service: name: domain: {
    type = "com.docker.sandbox/credential@1";
    optional = true;
    config = {
      inherit service;
      phase = "runtime";
      apiKey = {
        inherit name;
        proxyManaged = true;
        inject = [
          {
            inherit domain;
            header = "Authorization";
            format = "Bearer %s";
          }
        ];
      };
    };
  };

  sharedFiles = lib.genAttrs [
    "pistatusline/settings.json"
    "pstack-models.md"
  ] (name: builtins.readFile config.home.file.".pi/agent/${name}".source);

  agentFiles = sharedFiles // {
    "AGENTS.md" = builtins.readFile config.programs.pi-coding-agent.context;
    "claude-bridge.json" = config.home.file.".pi/agent/claude-bridge.json".text;
    # The link to the extensions is outside the sandbox, but its target is not.
    "settings.json" =
      builtins.replaceStrings
        [ "${config.xdg.dataHome}/pi-extensions" ]
        [ "${config.xdg.dataFile."pi-extensions".source}" ]
        (builtins.toJSON config.programs.pi-coding-agent.settings);
    "mcp.json" = builtins.toJSON {
      mcpServers.context7 = {
        type = "http";
        url = "https://mcp.context7.com/mcp";
        headers.Authorization = "Bearer \${CONTEXT7_API_KEY}";
        exposure = "direct";
      };
    };
    # Only this extension should act as if it runs in WSL.
    "extensions/pi-x-ide.json" = builtins.toJSON {
      env = {
        WSL_DISTRO_NAME = "NixOS";
        PI_X_IDE_ZED_DB = "${zedDatabase}/db.sqlite";
      };
    };
  };

  readOnly = path: {
    inherit path;
    readOnly = true;
  };
in
{
  home = {
    packages = [ pkgsUnstable.docker-sbx ];

    # Defaults for `sbx env run` in any project.
    file.".sbxenv.yaml".text = builtins.toJSON {
      schemaVersion = "1";
      agent = "shell";
      kits = [ "${kit}" ];
      bindings = {
        claude-subscription.apiKey.domains = [ "api.anthropic.com" ];
        context7.apiKey.domains = [ "mcp.context7.com" ];
      };
      # With a shared folder, Pi could add a Git hook that runs outside the sandbox.
      workspace = {
        path = "\${{ env.projectDir }}";
        clone = true;
      };
      additionalWorkspaces = [
        (readOnly "/nix/store")
        (readOnly "${config.xdg.dataHome}/mise/installs/npm-open-pstack")
        (readOnly zedDatabase)
      ];
      entrypoint = [ (lib.getExe config.programs.pi-coding-agent.package) ];
      cmd = [ ];
      env = config.home.sessionVariables // {
        PATH = lib.concatStringsSep ":" [
          "${config.home.path}/bin"
          "${pkgs.nix}/bin"
          "/home/agent/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
        ];
        PI_CODING_AGENT_SESSION_DIR = sessionDir;
        # The shared store is read-only, so builds use their own.
        NIX_CONFIG = ''
          experimental-features = nix-command flakes
          sandbox = false
          store = /home/agent/nix
        '';
      };
      sandboxOptions.skills = "off";
    };
  };
}
