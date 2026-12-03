{
  outputs =
    { self }:
    let
      inputs = import ./.tack { };
      system = "x86_64-linux";
      pkgs = import inputs.nixokgs {
        inherit system;
        overlays = [
          inputs.emacs-overlay.overlays.default
          inputs.configuration.overlays.default
          inputs.self.overlays.default
        ];
      };
      host = inputs.nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
        ];
      };
    in
    {
      inherit self;
      nixosConfigurations.default = host;
      nixosConfigurations.nova = host;
      overlays.default = import ./overlay.nix { inherit inputs; };
      packages.x86_64-linux.emacs = pkgs.emacs-custom;
      packages.x86_64-linux.neomacs = pkgs.neomacs;
      packages.x86_64-linux.polars = pkgs.nushellPlugins.polars;
      packages.x86_64-linux.options = pkgs.optionsJsonNixos;
    };
}
