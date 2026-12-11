{ lib, stdenvNoCC, fetchurl, unzip }:
let
  release = builtins.fromJSON (builtins.readFile ./release.json);
  platform = {
    aarch64-darwin = "darwin-arm64";
    x86_64-darwin = "darwin-amd64";
    aarch64-linux = "linux-arm64";
    x86_64-linux = "linux-amd64";
  }.${stdenvNoCC.hostPlatform.system};
in stdenvNoCC.mkDerivation {
  pname = "tunnel-client";
  version = lib.removePrefix "v" release.tag;
  src = fetchurl {
    url = "https://github.com/openai/tunnel-client/releases/download/${release.tag}/tunnel-client-${release.tag}-${platform}.zip";
    sha256 = release.hashes.${platform};
  };
  nativeBuildInputs = [ unzip ];
  dontUnpack = true;
  dontStrip = true;
  dontFixup = true;
  installPhase = ''
    runHook preInstall
    unzip -q "$src" -d extracted
    binary="$(find extracted -type f -name tunnel-client -print)"
    test -f "$binary"
    install -Dm755 "$binary" "$out/bin/tunnel-client"
    install -Dm755 extracted/cloudflared "$out/bin/cloudflared"
    install -Dm644 extracted/cloudflared-manifest.json "$out/bin/cloudflared-manifest.json"
    mkdir -p "$out/share/doc/tunnel-client"
    cp extracted/LICENSE extracted/NOTICE extracted/*-licenses.txt extracted/*.spdx.json "$out/share/doc/tunnel-client/"
    runHook postInstall
  '';
  doInstallCheck = true;
  installCheckPhase = ''
    "$out/bin/tunnel-client" --version
  '';
  meta = {
    description = "OpenAI Secure MCP Tunnel client";
    homepage = "https://github.com/openai/tunnel-client";
    mainProgram = "tunnel-client";
    platforms = [ "aarch64-darwin" "x86_64-darwin" "aarch64-linux" "x86_64-linux" ];
  };
}
