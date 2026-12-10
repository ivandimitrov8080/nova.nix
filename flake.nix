{
  outputs =
    { self, tackOverrides }:
    let
      inputs = import ./.tack {
        overrides = tackOverrides;
      };
      system = "x86_64-linux";
      pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [
          inputs.configuration.overlays.default
          self.overlays.default
        ];
      };
      host = inputs.nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs self; };
        modules = [
          ./configuration.nix
        ];
      };
    in
    {
      inherit self inputs;
      nixosConfigurations.default = host;
      nixosConfigurations.nova = host;
      overlays.default = import ./overlay.nix { inherit inputs self; };
      packages.x86_64-linux.emacs = pkgs.emacs-custom;
      packages.x86_64-linux.neomacs = pkgs.neomacs;
      packages.x86_64-linux.polars = pkgs.nushellPlugins.polars;
      packages.x86_64-linux.options = pkgs.optionsJsonNixos;
      packages.x86_64-linux.rofrecently = pkgs.rofrecently;
    };
}
