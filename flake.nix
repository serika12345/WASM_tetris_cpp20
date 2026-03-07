{
  description = "A C++ project with SDL2 and other dependencies";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShell = pkgs.mkShell {
          buildInputs = with pkgs; [
            cmake
            pkg-config
            clang

            entt
            gtest
            SDL2
            SDL2_image
            SDL2_mixer
            SDL2_ttf
            tl-expected
            boost
          ];
        };
      });
}
