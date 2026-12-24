{
  description = "ricdip nixos configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      # Track the "cachix" branch: it always points to the latest commit that is
      # already in the noctalia.cachix.org binary cache.
      # NOTE: intentionally NOT setting inputs.nixpkgs.follows here. Overriding
      # noctalia's nixpkgs changes the derivation hashes and causes cache misses,
      # which forces a local (slow) quickshell build on every update. The matching
      # substituter is configured in system/modules/nix-settings.nix.
      url = "github:noctalia-dev/noctalia/cachix";
    };
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-index-database,
      noctalia,
      nvf,
    }@inputs:
    let
      consts = import ./consts.nix;
    in
    {
      nixosConfigurations = {
        ${consts.system.hostname} = nixpkgs.lib.nixosSystem {
          system = consts.system.platform;
          specialArgs = {
            inherit consts;
            inherit inputs;
          };
          modules = [
            ./system/configuration.nix
            nix-index-database.nixosModules.default
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              # move pre-existing files not managed by home manager instead of failing
              home-manager.backupFileExtension = "hm-backup";
              home-manager.extraSpecialArgs = {
                inherit consts;
                inherit inputs;
              };
              home-manager.users.${consts.user.name} = import ./home;
            }
          ];
        };
      };
    };
}
