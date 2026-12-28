{
  description = "Dino and Aliens (NevoSoft, 2004) on today's systems, with Wine";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        dino-and-aliens = pkgs.callPackage ./package.nix { };
        default = dino-and-aliens;
      };

      overlays.default = final: _prev: {
        dino-and-aliens = final.callPackage ./package.nix { };
      };

      # programs.dino-and-aliens.enable = true;
      nixosModules.default = { config, lib, ... }: {
        imports = [ (import ./nix/module.nix [ "environment" "systemPackages" ]) ];
        # Wine is a 32-bit program here and needs the graphics driver's 32-bit part.
        hardware.graphics = lib.mkIf config.programs.dino-and-aliens.enable {
          enable = lib.mkDefault true;
          enable32Bit = lib.mkDefault true;
        };
      };
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./dino-and-aliens} ${./make-zip}
          touch $out
        '';
      };
    };
}
