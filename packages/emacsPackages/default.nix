{
  final,
  prev,
  lib,
}:
lib.recurseIntoAttrs {
  haskell-ts-mode = final.callPackage ./haskell-ts-mode { inherit prev; };
  vertico-nixos-options = final.callPackage ./vertico-nixos-options { };
  refactor = final.callPackage ./refactor { };
}
