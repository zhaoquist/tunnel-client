{
  description = "OpenAI Secure MCP Tunnel client";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/1a679097240bd2402722c2ee3340320ee9b770c5";
  outputs = { self, nixpkgs }:
    let
      systems = [ "aarch64-darwin" "x86_64-darwin" "aarch64-linux" "x86_64-linux" ];
      overlay = final: prev: { tunnel-client = final.callPackage ./nix/package.nix {}; };
    in {
      overlays.default = overlay;
      packages = nixpkgs.lib.genAttrs systems (system:
        let pkgs = import nixpkgs { inherit system; overlays = [ overlay ]; };
        in { inherit (pkgs) tunnel-client; default = pkgs.tunnel-client; });
    };
}
