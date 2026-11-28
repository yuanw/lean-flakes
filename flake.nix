{
  description = "A flake-parts module and template for Lean 4 projects, with optional prebuilt Mathlib";

  inputs = {
    # flake.lock is the real pin. Mathlib is fetched prebuilt from the caches
    # and only one nixpkgs rev is cached at a time, so before moving this,
    # check that `nix build .#default` still substitutes (see check.sh).
    # Temporary pin to NixOS/nixpkgs#587419 until Lean 4.36.0 is merged.
    nixpkgs.url = "github:alejo7797/nixpkgs/cf03d84939b4c5a963a71212ba2d09b3f10e3f0c";
    flake-parts.url = "github:hercules-ci/flake-parts";
    repl = {
      url = "github:leanprover-community/repl/v4.36.0";
      flake = false;
    };
  };

  outputs = inputs @ { flake-parts, ... }:
    let
      flakeModule = flake-parts.lib.importApply ./nix/module.nix {
        defaultReplSrc = inputs.repl.outPath;
      };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ flakeModule ];

      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-darwin" "x86_64-linux" ];

      # The template doubles as the test: `nix build .#default` and
      # `nix develop` build it with the module in this repo.
      perSystem = { ... }: {
        lean = {
          src = ./example;
          packageName = "Example";
          mathlib = true;
          repl = true;
        };
      };

      flake = {
        inherit flakeModule;
        templates.default = {
          description = "Lean 4 Lake project (flake-parts) with Mathlib from the store";
          path = ./example;
        };
      };
    };
}
