{
  description = "Home Manager configuration for Gentoo and Void";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ik-llama = {
      url = "github:ikawrakow/ik_llama.cpp?submodules=1";
    };
  };

  outputs = { nixpkgs, home-manager, ik-llama, ... }:
  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    homeConfigurations.gentoo-btw = home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules = [ ./default.nix ];
      extraSpecialArgs = { inherit ik-llama; };
    };

    homeConfigurations.void-btw = home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules = [ ./default.nix ];
      extraSpecialArgs = { inherit ik-llama; };
    };
  };
}
