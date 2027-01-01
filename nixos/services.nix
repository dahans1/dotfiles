{ config, pkgs, ... }:
{
  imports = [ ./pirc ];

  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    # Ubuntu may be running on the same WSL network.
    port = 11435;
  };
  services.pirc = {
    enable = true;
    hostname = "san-4090rtx.taild10eca.ts.net";
  };

  environment.sessionVariables.OLLAMA_HOST = "http://${config.services.ollama.host}:${toString config.services.ollama.port}";
}
