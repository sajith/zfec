{
  description = "An efficient, portable erasure coding tool";

  # We'll have to add our `user` or `@group` to trusted-users in nix
  # configuration for extra-substituters to work.
  nixConfig = {
    extra-substituters = [
      "https://tahoe-lafs-opensource.cachix.org"
    ];
    extra-trusted-public-keys = [
      "tahoe-lafs-opensource.cachix.org-1:eIKCHOPJYceJ2gb74l6e0mayuSdXqiavxYeAio0LFGo="
    ];
  };

  inputs = {
    # Nix Inputs
    nixpkgs.url = github:nixos/nixpkgs/?ref=nixos-22.11;
    flake-utils.url = github:numtide/flake-utils;
    hs-flake-utils.url = "git+https://whetstone.private.storage/jcalderone/hs-flake-utils.git?ref=main";
    hs-flake-utils.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    hs-flake-utils,
  }: let
    ulib = flake-utils.lib;
  in
    ulib.eachSystem ["x86_64-linux"] (system: let
      hslib = hs-flake-utils.lib {
        pkgs = nixpkgs.legacyPackages.${system};
        src = ./.;
        compilerVersion = "ghc8107";
        packageName = "fec";
      };
    in {
      checks = hslib.checks {};
      devShells = hslib.devShells {};
      packages = hslib.packages {};
      apps = {
        hlint = hslib.apps.hlint {argv = ["haskell/"];};
        cabal-test = hslib.apps.cabal-test {
          extraRuntimeInputs = pkgs: [
            # Some build-time dependencies of old-time, a transitive
            # dependency of ours...
            pkgs.gnused
            pkgs.gawk
          ];
          testTargetName = "test:tests";
        };
      };
    });
}
