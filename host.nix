{
  pkgs,
  ...
}:
{
  imports = [ ./wireguard.nix ];
  system.stateVersion = "26.05";
  custom = {
    graphicalBoot = {
      enable = true;
      themeFile = "/etc/plymouth/themes/catppuccin-mocha/catppuccin-mocha.plymouth";
    };
    shells.enable = true;
    swayland.enable = true;
    workstation.enable = true;
    dns = {
      servers = [ "10.0.0.1" ];
      killswitch.enable = true;
    };
  };
  environment = {
    etc."libinput/local-overrides.quirks".text = ''
      [KMonad Virtual Keyboard]
      MatchName=kmonad-laptop
      AttrKeyboardIntegration=internal
    '';
  };
  services = {
    kmonad = {
      enable = true;
      keyboards.laptop = {
        device = "/dev/input/by-path/platform-i8042-serio-0-event-kbd";
        defcfg.enable = true;
        config = ''
          (defsrc
            esc  f1   f2   f3   f4   f5   f6   f7   f8   f9   f10  f11  f12  ssrq pause ins del
            grv  1    2    3    4    5    6    7    8    9    0    -    =    bspc
            tab  q    w    e    r    t    y    u    i    o    p    [    ]
            caps a    s    d    f    g    h    j    k    l    ;    '    \    ret
            lsft z    x    c    v    b    n    m    ,    .    /    rsft       pgup up   pgdn
            lctl lmet lalt           spc                 ralt rctl            left down rght
          )
          (deflayer base
            esc  f1   f2   f3   f4   f5   f6   f7   f8   f9   f10  f11  f12  ssrq pause ins del
            grv  1    2    3    4    5    6    7    8    9    0    -    =    bspc
            tab  q    w    e    r    t    y    u    i    o    p    [    ]
            caps a    s    d    f    g    h    j    k    l    ;    '    \    ret
            lsft z    x    c    v    b    n    m    ,    .    /    rsft       left up   right
            lctl lmet lalt           spc                 ralt rctl            left down rght
          )
        '';
      };
    };
  };
  hardware.uinput.enable = true;
  systemd.services.transmission.serviceConfig = {
    Type = pkgs.lib.mkForce "simple";
  };

}
