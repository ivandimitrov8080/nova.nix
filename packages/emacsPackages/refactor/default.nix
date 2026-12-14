{
  elpaBuild,
  eldoc,
  pkgs,
  ...
}:
elpaBuild {
  pname = "refactor";
  ename = "refactor";
  version = "0.1.2";
  src = pkgs.fetchurl {
    url = "https://elpa.gnu.org/packages/refactor-0.1.2.tar";
    hash = "sha256-PDqczylKLTwxIU2grEVVzuPDiaNUGciTnS2uGdJv3CY=";
  };
  packageRequires = [ eldoc ];
}
