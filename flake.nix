{
  description = "Nix flake for AionCore — local runtime backend powering AionUi";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    std = {
      url = "github:Daaboulex/nix-packaging-standard/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.git-hooks.follows = "git-hooks";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      imports = [ inputs.std.flakeModules.base ];

      perSystem =
        {
          pkgs,
          self',
          ...
        }:
        {
          packages = {
            aioncore = pkgs.callPackage ./package.nix { };
            default = self'.packages.aioncore;
          };

          checks.smoke = pkgs.runCommand "aioncore-smoke" { } ''
            ${pkgs.lib.getExe self'.packages.default} --version
            ${pkgs.lib.getExe self'.packages.default} capabilities >/dev/null
            touch "$out"
          '';
        };

      flake.overlays.default = final: _prev: {
        aioncore = final.callPackage ./package.nix { };
      };
    };
}
