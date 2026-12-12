{
  description = "Null404 AI Studio - NixOS package";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in {
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "null404-ai-studio";
        version = "0.1.0";

        src = self;

        nativeBuildInputs = with pkgs; [
          cmake
          ninja
          pkg-config
          unzip
          qt6.wrapQtAppsHook
        ];

        buildInputs = with pkgs; [
          qt6.qtbase
          qt6.qttools
          libGL
          libxkbcommon
          zlib
        ];

        dontConfigure = true;
        dontBuild = true;

        unpackPhase = ''
          runHook preUnpack
          mkdir -p source
          unzip -q "$src/Null404-AI-Studio-v1.1.0-source.zip" -d source
          cd source

          # ZIP may contain one top-level project directory.
          first_dir="$(find . -mindepth 1 -maxdepth 1 -type d -print -quit)"
          if [ -n "$first_dir" ] && [ "$(find . -mindepth 1 -maxdepth 1 ! -type d | wc -l)" -eq 0 ]; then
            cd "$first_dir"
          fi
          sourceRoot="$PWD"
          runHook postUnpack
        '';

        configurePhase = ''
          runHook preConfigure
          cmake_dir="$(find . -name CMakeLists.txt -not -path '*/build/*' -printf '%h\n' | head -n1)"
          if [ -z "$cmake_dir" ]; then
            echo "No CMakeLists.txt found in source archive" >&2
            exit 1
          fi
          cmake -S "$cmake_dir" -B build -G Ninja \
            -DCMAKE_BUILD_TYPE=Release \
            -DCMAKE_INSTALL_PREFIX="$out" \
            -DBUILD_TESTING=OFF
          runHook postConfigure
        '';

        buildPhase = ''
          runHook preBuild
          cmake --build build --parallel "$NIX_BUILD_CORES"
          runHook postBuild
        '';

        installPhase = ''
          runHook preInstall
          cmake --install build
          runHook postInstall
        '';

        meta = with pkgs.lib; {
          description = "Desktop foundation for AI-assisted filmmaking";
          homepage = "https://github.com/null2705/Null404-AI-Studio";
          license = licenses.mit;
          platforms = [ "x86_64-linux" ];
          mainProgram = "null404-ai-studio";
        };
      };
    };
}
