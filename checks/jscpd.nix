{ fetchzip, stdenv }:
let
  version = "5.4.4";
  release =
    {
      x86_64-linux = {
        target = "linux-x64-musl";
        hash = "sha256-vtFzJD3M7cdPp/wlKjpmEuTYqp0mUo0fPxKnrBc3m2g=";
      };
      aarch64-darwin = {
        target = "darwin-arm64";
        hash = "sha256-KH1bOm9XROtZ/UsvSmBlVYiJcnLLT+JeSHSCAJhPESM=";
      };
    }
    .${stdenv.hostPlatform.system};
in
fetchzip {
  name = "jscpd-${version}";
  url = "https://github.com/kucherenko/jscpd/releases/download/v${version}/jscpd-${release.target}.tar.gz";
  inherit (release) hash;
  stripRoot = false;
}
