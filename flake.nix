{
  description = "A C++ project with SDL2 and other dependencies";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          # コンパイルを実行するマシン上で動くツール群
          # clang-toolsがないとC++20の標準ライブラリのヘッダファイルが見つからないらしい
          # https://discourse.nixos.org/t/aarch64-darwin-c-cstddef-not-found/62523
          nativeBuildInputs = with pkgs; [
            cmake
            pkg-config
            llvmPackages.clang-tools
            ninja
          ];

          # リンク対象となるライブラリ群
          buildInputs = with pkgs; [
            entt
            gtest
            SDL2
            SDL2_image
            SDL2_mixer
            SDL2_ttf
            tl-expected
            boost
          ];

          shellHook = ''
            export CMAKE_GENERATOR=Ninja
          '';
        };
      }
    );
}
