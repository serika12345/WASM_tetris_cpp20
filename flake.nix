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
        customEmscripten = pkgs.emscripten.overrideAttrs (oldAttrs: {
          postInstall = (oldAttrs.postInstall or "") + ''
            # 1. $out/bin に emscan-deps の実行可能ラッパーを作成し、必要な環境変数を注入する
            makeWrapper $out/share/emscripten/emscan-deps.py $out/bin/emscan-deps \
              --set NODE_PATH "$nodeModules" \
              --set EM_EXCLUSIVE_CACHE_ACCESS "1" \
              --set PYTHON "${pkgs.python3}/bin/python" \
              --run "source $out/share/emscripten/locate_cache.sh"

            # 2. CMake (Emscripten.cmake) が見つけられるように、share/emscripten 配下にもシンボリックリンクを配置する
            ln -s $out/bin/emscan-deps $out/share/emscripten/emscan-deps
          '';
        });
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
            customEmscripten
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
            export EMSCRIPTEN_TOOLCHAIN_FILE=${customEmscripten}/share/emscripten/cmake/Modules/Platform/Emscripten.cmake
          '';
        };
      }
    );
}
