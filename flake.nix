{
  description = "PwnageOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      buildInputs = with pkgs; [
        gnumake
        nasm
        dosfstools
        mtools
        bash
      ];

      image = pkgs.stdenv.mkDerivation {
        pname = "pwnageos-image";
        version = "0.1.0";

        src = ./.;

        nativeBuildInputs = buildInputs;

        patchPhase = ''
          patchShebangs .
        '';

        buildPhase = ''
          runHook preBuild

          make
          ./floppy_maker.sh

          runHook postBuild
        '';

        installPhase = ''
          runHook preInstall

          mkdir -p $out
          cp bin/boot.img $out/pwnageos.img

          runHook postInstall
        '';
      };

      launcher = pkgs.writeShellApplication {
        name = "pwnageos";

        runtimeInputs = [ pkgs.qemu ];

        text = ''
          exec qemu-system-i386 \
            -drive file=${image}/pwnageos.img,format=raw,if=floppy,readonly=on
        '';
      };

      desktopItem = pkgs.makeDesktopItem {
        name = "pwnageos";
        desktopName = "PwnageOS";
        exec = "pwnageos";
        terminal = false;
        categories = [ "System" "Emulator" ];
      };

      desktop = pkgs.symlinkJoin {
        name = "pwnageos";

        paths = [
          launcher
          desktopItem
        ];
      };
    in {
      packages.${system} = {
        inherit image;
        default = desktop;
      };

      apps.${system}.default = {
        type = "app";
        program = "${launcher}/bin/pwnageos";
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = buildInputs ++ [
          pkgs.qemu
        ];
      };
    };
}
