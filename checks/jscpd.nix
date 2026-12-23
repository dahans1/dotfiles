{
  fetchurl,
  lib,
  stdenvNoCC,
}:
let
  lock = fromTOML (builtins.readFile ../mise.lock);
  release = builtins.head lock.tools."github:kucherenko/jscpd";
  platform =
    {
      x86_64-linux = "linux-x64-musl";
      aarch64-darwin = "macos-arm64";
    }
    .${stdenvNoCC.hostPlatform.system};
  asset = release."platforms.${platform}";
in
stdenvNoCC.mkDerivation {
  pname = "jscpd";
  inherit (release) version;

  src = fetchurl {
    inherit (asset) url;
    sha256 = lib.removePrefix "sha256:" asset.checksum;
  };
  sourceRoot = ".";
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 jscpd "$out/jscpd"
    install -Dm644 LICENSE "$out/LICENSE"
    runHook postInstall
  '';
}
