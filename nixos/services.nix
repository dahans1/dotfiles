{ config, pkgs, ... }:
let
  user = config.wsl.defaultUser;
in
{
  imports = [ ./pirc ];

  services = {
    # Ubuntu may be running on the same WSL network.
    postgresql = {
      enable = true;
      package = pkgs.postgresql_19;
      settings.port = 5435;
      ensureDatabases = [ user ];
      ensureUsers = [
        {
          name = user;
          ensureDBOwnership = true;
        }
      ];
    };
    ollama = {
      enable = true;
      package = pkgs.ollama-cuda;
      host = "127.0.0.1";
      port = 11435;
    };
    pirc = {
      enable = true;
      hostname = "san-4090rtx.taild10eca.ts.net";
    };
  };

  environment.sessionVariables = {
    PGPORT = toString config.services.postgresql.settings.port;
    OLLAMA_HOST = "http://${config.services.ollama.host}:${toString config.services.ollama.port}";
  };
}
