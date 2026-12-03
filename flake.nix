{
  inputs = {
    configuration.url = "git://idimitrov.dev/configuration.nix";
    nixpkgs.url = "git://idimitrov.dev/nixpkgs?ref=nixos-unstable";
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    web4ai.url = "github:ivandimitrov8080/web4ai";
    neomacs.url = "github:eval-exec/neomacs";
  };
  outputs =
    inputs@{ nixpkgs, ... }:
    let
      tack = import ./.tack {};
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          inputs.emacs-overlay.overlays.default
          inputs.configuration.overlays.default
          inputs.self.overlays.default
        ];
      };
      host = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
        ];
      };
    in
    {
      inherit (inputs) self;
      nixosConfigurations.default = host;
      nixosConfigurations.nova = host;
      overlays.default = import ./overlay.nix { inherit inputs; };
      packages.x86_64-linux.emacs = pkgs.emacs-custom;
      packages.x86_64-linux.neomacs = pkgs.neomacs;
      packages.x86_64-linux.polars = pkgs.nushellPlugins.polars;
      packages.x86_64-linux.options = pkgs.optionsJsonNixos;
    };
}
