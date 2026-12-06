
{
  description = "NixOS configuration - Abyssus";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    luciole.url = "github:noctalia-dev/luciole";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      modules = [
        ./hosts/nixos/configuration.nix

        home-manager.nixosModules.home-manager

        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";

          home-manager.extraSpecialArgs = { inherit inputs; };

          home-manager.users.abyssus1719 =
            import ./home-manager/home.nix;
        }
      ];
    };
  };
}
