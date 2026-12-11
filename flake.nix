{
  outputs =
    inp@{ self, ... }:
    let
      inputs = import ./.tack {
        overrides = inp.tackOverrides or { };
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
      inherit self inputs pkgs;
      nixosConfigurations.default = host;
      nixosConfigurations.nova = host;
      overlays.default = import ./overlay.nix { inherit inputs self; };
      packages.x86_64-linux = {
        emacs = pkgs.emacs-custom;
        neomacs = pkgs.neomacs;
        polars = pkgs.nushellPlugins.polars;
        options = pkgs.optionsJsonNixos;
        rofrecently = pkgs.rofrecently;
        askpass = pkgs.askpass;
      };
    };
}
