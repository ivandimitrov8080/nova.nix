{
  inputs,
  self,
}:
final: prev:
let
  inherit (final) callPackage lib;
in
{
  web4ai = inputs.web4ai.packages.${prev.stdenv.hostPlatform.system}.default;
  emacs-custom = callPackage ./packages/emacs { emacs = prev.emacs-pgtk; };
  neomacs = callPackage ./packages/emacs {
    emacs = inputs.neomacs.packages.${prev.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      passthru = (old.passthru or { }) // {
        withTreeSitter = true;
      };
    });
  };
  emacsPackagesFor =
    emacs:
    (prev.emacsPackagesFor emacs).overrideScope (
      final: prev:
      import ./packages/emacsPackages {
        inherit
          final
          prev
          lib
          ;
      }
    );
  optionsJsonNixos = self.nixosConfigurations.default.config.system.build.manual.optionsJSON;
  optionsJsonHomeManager = inputs.home-manager.packages.${prev.stdenv.hostPlatform.system}.docs-json;
  optionsJsonEmacs = prev.runCommand "nix-options-json" { } ''
    mkdir -p $out/share/emacs/site-lisp/options
    cp "$(find ${final.optionsJsonNixos} -name options.json -print -quit)" \
       $out/share/emacs/site-lisp/options/nixos-options.json
    cp "$(find ${final.optionsJsonHomeManager} -name options.json -print -quit)" \
       $out/share/emacs/site-lisp/options/home-manager-options.json
  '';

}
