{
  lib,
  buildNpmPackage,
  nodejs,
  autoPatchelfHook,
  stdenv,
  makeWrapper,
}:

buildNpmPackage {
  pname = "dotfiles-cli";
  version = "1.0.0";
  src = ./.;
  inherit nodejs;
  npmDepsHash = "sha256-GuaE2JXmTpaU6wcH+lBaJnZ0hT8qUQGApqyhjb3hCos=";
  autoPatchelfIgnoreMissingDeps = [ "libc.musl-x86_64.so.1" ];
  npmFlags = [
    "--legacy-peer-deps"
    "--ignore-scripts"
  ];
  dontNpmBuild = true;
  nativeBuildInputs = [ makeWrapper ] ++ lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook;
  buildInputs = [ stdenv.cc.cc.lib ];
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib" "$out/bin"
    cp -r node_modules "$out/lib/"
    # Under WSL, Varlock invokes the Windows helper for local encryption.
    helper="$out/lib/node_modules/@varlock/native-helper-win32-x64/varlock-local-encrypt.exe"
    if [ -f "$helper" ]; then chmod +x "$helper"; fi

    for tool in vp vpr vpx rulesync varlock; do
      makeWrapper "$out/lib/node_modules/.bin/$tool" "$out/bin/$tool" \
        --prefix PATH : "${lib.makeBinPath [ nodejs ]}"
    done
    runHook postInstall
  '';
}
