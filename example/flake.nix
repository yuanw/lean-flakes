{
  description = "Lean 4 project built by nixpkgs leanPackages (Mathlib prebuilt)";

  inputs = {
    # flake.lock is the real pin. Mathlib comes prebuilt from the caches below
    # and only one nixpkgs rev is cached at a time, so before running
    # `nix flake update nixpkgs`, check that `nix build` still substitutes.
    # Temporary pin to NixOS/nixpkgs#587419 until Lean 4.36.0 is merged.
    nixpkgs.url = "github:alejo7797/nixpkgs/cf03d84939b4c5a963a71212ba2d09b3f10e3f0c";
    flake-parts.url = "github:hercules-ci/flake-parts";
    lean-flakes.url = "github:yuanwang-wf/lean-flakes";
  };

  outputs = inputs @ { self, nixpkgs, flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-darwin" "x86_64-linux" ];
      imports = [ inputs.lean-flakes.flakeModule ];

      perSystem = { ... }: {
        lean = {
          src = ./.;
          packageName = "Example";
          # Set to false for core Lean, and drop the `import Mathlib` file.
          mathlib = true;
          repl = true;
        };
      };
    };

  # --- Flake Local Nix Configuration -------------------------------
  # Substitute the Mathlib closure instead of rebuilding it. Nix asks once
  # before trusting a new substituter; `accept-flake-config = true` in
  # nix.conf skips the prompt.
  nixConfig = {
    extra-substituters = [ "https://lean4math.cachix.org" ];
    extra-trusted-public-keys = [ "lean4math.cachix.org-1:lo4ur+c1M7f5i9VqM0YzEdZ1KpzXdlVqmFfrqfxmY5g=" ];
  };
}
