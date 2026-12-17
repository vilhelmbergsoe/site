{
  description = "My personal site";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    ...
  }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import nixpkgs {
        inherit system;
      };

      site = pkgs.rustPlatform.buildRustPackage {
        pname = "site";
        version = "0.1.0";
        src = ./.;
        cargoLock.lockFile = ./Cargo.lock;
        doCheck = false;
      };
    in {
      checks.site = site.overrideAttrs {
        doCheck = true;
      };

      packages = {
        inherit site;
        default = site;
      };

      apps.default = {
        type = "app";
        program = "${site}/bin/site";
      };

      devShells.default = pkgs.mkShell {
        packages = with pkgs; [
          cargo
          rustc
          rust-analyzer
          rustfmt
        ];
      };
    });
}
