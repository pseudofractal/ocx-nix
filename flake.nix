{
  description = "OCX - Your OpenCode config, anywhere";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    let
      version = "1.4.6";

      # Map nix systems to OCX binary names
      # OCX releases: darwin-{arm64,x64,x64-baseline}, linux-{x64,arm64,x64-baseline}-{musl}, windows-{x64,x64-baseline}
      ocxSystem = {
        # Linux glibc
        x86_64-linux = "linux-x64";
        aarch64-linux = "linux-arm64";
        # Linux musl
        x86_64-linux-musl = "linux-x64-musl";
        aarch64-linux-musl = "linux-arm64-musl";
        # Darwin/macOS
        x86_64-darwin = "darwin-x64";
        aarch64-darwin = "darwin-arm64";
        # Windows
        x86_64-windows = "windows-x64";
      };
    in
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        systemName = ocxSystem.${system};
      in
      if systemName == null then
        pkgs.lib.warn "OCX: No binary available for ${system}, skipping."
          { }
      else
        {
          packages.ocx = pkgs.stdenvNoCC.mkDerivation {
            pname = "ocx";
            inherit version;
            dontUnpack = true;

            buildInputs = [ pkgs.cacert ];

            src = pkgs.fetchurl {
              url = "https://github.com/kdcokenny/ocx/releases/download/v${version}/ocx-${systemName}";
              hash = "sha256-VT+jBXmfRD280lCX+nUizGtdtjW3WKmkNjAT6w9va0c=";
            };

            installPhase = ''
              mkdir -p $out/bin
              cp $src $out/bin/ocx
              chmod +x $out/bin/ocx
            '';

            meta = {
              description = "Your OpenCode config, anywhere - manage profiles, registries, and components";
              homepage = "https://ocx.kdco.dev";
              platforms = pkgs.lib.systems.flakeExposed;
            };
          };

          defaultPackage = self.packages.${system}.ocx;

          devShells.default = pkgs.mkShell {
            packages = [
              self.packages.${system}.ocx
            ];
          };
        }
    );
}
