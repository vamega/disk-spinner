{
  nixConfig = {
    extra-substituters = [
      "https://disk-spinner.cachix.org"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "disk-spinner.cachix.org-1:kZjfVwFLafd0w0D2yAPvfKiXZSCy+Y2ittfJ0pwiYKs="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  outputs = inputs @ {
    self,
    flake-parts,
    nixpkgs,
    fenix,
    ...
  }:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [
        inputs.devshell.flakeModule
        inputs.flake-parts.flakeModules.easyOverlay
      ];

      perSystem = {
        config,
        pkgs,
        system,
        ...
      }: let
        fenixStable = fenix.packages.${system}.stable;
        rustModule = "${inputs.devshell}/extra/language/rust.nix";
        mkApp = program: {
          inherit program;
          meta.description = "Stress-test hard drives by overwriting and verifying their contents";
        };
      in {
        formatter = pkgs.alejandra;

        packages = {
          default = config.packages.disk-spinner;
          disk-spinner = pkgs.callPackage ./package.nix {};
          disk-spinner-fenix = config.packages.disk-spinner.override {
            rustPlatform = pkgs.makeRustPlatform {
              inherit (fenixStable) rustc cargo;
            };
          };
        };

        apps = {
          default = config.apps.disk-spinner;
          disk-spinner = mkApp config.packages.disk-spinner;
          disk-spinner-fenix = mkApp config.packages.disk-spinner-fenix;
        };

        devshells = {
          default = {
            imports = [rustModule];
            packages = [pkgs.rust-analyzer];
          };
          fenix = {
            imports = [rustModule];
            language.rust.enableDefaultToolchain = false;
            packages = [
              (fenixStable.withComponents [
                "cargo"
                "clippy"
                "rust-analyzer"
                "rust-src"
                "rustc"
                "rustfmt"
              ])
            ];
          };
        };

        overlayAttrs = {inherit (config.packages) disk-spinner disk-spinner-fenix;};
      };
    };

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    devshell.url = "github:numtide/devshell";
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-compat = {
      url = "github:edolstra/flake-compat";
      flake = false;
    };
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
