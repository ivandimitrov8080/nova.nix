{
  inputs,
  self,
  pkgs,
  lib,
  config,
  ...
}:
let
  catppuccinSettings = {
    enable = true;
    autoEnable = true;
    accent = "green";
    flavor = "mocha";
  };
in
{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.catppuccin.nixosModules.catppuccin
    inputs.configuration.nixosModules.default
    inputs.home-manager.nixosModules.default
  ];
  hardware.firmware = [ pkgs.linux-firmware ];
  boot = {
    binfmt = {
      emulatedSystems = [ "aarch64-linux" ];
    };
    loader.limine = {
      resolution = "1920x1080";
      style.interface.resolution = "1920x1080";
    };
    initrd = {
      kernelModules = [ "i915" ];
    };
  };
  catppuccin = catppuccinSettings;
  disko.devices = {
    disk = {
      main = {
        type = "disk";
        device = "/dev/nvme0n1";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "1G";
              type = "EF00";
              uuid = "01d82347-b293-46df-a0b8-94e8e4cf4d9e";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [
                  "uid=0"
                  "gid=0"
                  "fmask=0077"
                  "dmask=0077"
                ];
              };
            };
            luks = {
              size = "100%";
              uuid = "64323137-3864-6162-2d64-3562342d3433";
              content = {
                type = "luks";
                name = "nixos";
                content = {
                  type = "btrfs";
                  extraArgs = [ "-f" ];
                  mountpoint = "/";
                };
              };
            };
          };
        };
      };
    };
  };
  nixpkgs = {
    hostPlatform = "x86_64-linux";
    overlays = [
      inputs.configuration.overlays.default
      inputs.emacs-overlay.overlays.default
      self.overlays.default
    ];
    config.permittedInsecurePackages = [
      "pantalaimon-0.10.6"
    ];
  };
  nix.registry = {
    self.flake = self;
    nixpkgs.flake = inputs.nixpkgs;
    p.flake = inputs.nixpkgs;
  };
  nix.settings = {
    extra-system-features = [
      "uid-range"
      "devnet"
    ];
    experimental-features = [
      "auto-allocate-uids"
      "cgroups"
    ];
    auto-allocate-uids = true;
    extra-sandbox-paths = [ "/dev/net" ];
  };
  home-manager = {
    backupFileExtension = "bak";
    useUserPackages = true;
    useGlobalPkgs = true;
    users.ivand =
      { osConfig, config, ... }:
      let
        cfg = config.programs.nushell;
        nu = "${cfg.package}/bin/nu --config ${cfg.configDir}/config.nu -c";
        nuCmd =
          cmd:
          pkgs.writers.writeNu "nucmd" ''
            ${nu} '${cmd}'
          '';
        nuBin =
          name: cmd:
          pkgs.writers.writeNuBin name ''
            ${nu} '${cmd}'
          '';
      in
      {
        imports = [
          ./accounts.nix
          inputs.catppuccin.homeModules.catppuccin
          inputs.configuration.homeManagerModules.default
        ];
        xdg.enable = true;
        xdg.mimeApps.defaultApplications = {
          "text/html" = "org.ladybird.Ladybird.desktop";
          "x-scheme-handler/http" = "org.ladybird.Ladybird.desktop";
          "x-scheme-handler/https" = "org.ladybird.Ladybird.desktop";
          "x-scheme-handler/about" = "org.ladybird.Ladybird.desktop";
          "x-scheme-handler/unknown" = "org.ladybird.Ladybird.desktop";
        };
        gtk = {
          enable = true;
          font = {
            name = "FiraCode Nerd Font Mono";
            package = pkgs.nerd-fonts.fira-code;
          };
        };
        qt = {
          enable = true;
          kvantum.enable = true;
          style.name = "kvantum";
        };
        home.packages = with pkgs; [
          devenv
          vit
          openssl
          speedtest-cli
          uutils-coreutils-noprefix
          xdg-user-dirs
          xdg-utils
          (nuBin "askpass" "askpass")
        ];
        home.sessionVariables = {
          SUDO_ASKPASS = nuCmd "askpass";
          NIX_SUDOOPTS = "-A";
        };
        programs = {
          bash.enable = true;
          bat.enable = true;
          bottom.enable = true;
          browserpass.enable = true;
          delta.enable = true;
          direnv.enable = true;
          eza.enable = true;
          fd.enable = true;
          firefox.enable = true;
          fzf.enable = true;
          gh.enable = true;
          git.enable = true;
          git.settings.core.excludesFile = "${config.home.homeDirectory}/.gitignore";
          git.settings.core.editor = "${pkgs.emacs-custom}/bin/emacsclient -nw";
          gpg.enable = true;
          imv.enable = true;
          kitty.enable = true;
          mpv.enable = true;
          mpv.config = {
            save-position-on-quit = "yes";
          };
          visidata.enable = true;
          nix-index.enable = true;
          password-store.enable = true;
          rofi.enable = true;
          ssh.enable = true;
          starship.enable = true;
          swaylock.enable = true;
          taskwarrior.enable = true;
          tealdeer.enable = true;
          tmux.enable = true;
          waybar.enable = true;
          waybar.settings.mainBar."custom/weather".exec =
            "${pkgs.wttrbar}/bin/wttrbar --observation-time --location Danang";
          yazi.enable = true;
          zoxide.enable = true;
          nushell.enable = true;
          nushell.settings.edit_mode = "emacs";
          nushell.extraConfig = pkgs.lib.mkAfter ''
            def --wrapped sudo [...rest] { ^sudo -A ...$rest }
          '';
          carapace.enable = true;
          zsh.enable = true;
          wlr-which-key = {
            enable = true;
            settings = {
              font = "FiraCode Nerd Font Mono";
              background = "#1e1e2ed0";
              color = "#cdd6f4";
              border = "#a6e3a1";
              separator = " ➜ ";
              border_width = 2;
              corner_r = 10;
              padding = 15;
              rows_per_column = 5;
              column_padding = 25;
              anchor = "center";
              margin_right = 0;
              margin_bottom = 0;
              margin_left = 0;
              margin_top = 0;
              menu =
                let
                  withNu =
                    items:
                    map (
                      i:
                      (if i ? cmd then i // { cmd = nuCmd i.cmd; } else i)
                      // (if i ? submenu then { submenu = withNu i.submenu; } else { })
                    ) items;
                in
                withNu [
                  {
                    key = "p";
                    desc = "Power";
                    submenu = [
                      {
                        key = "s";
                        desc = "Sleep";
                        cmd = "systemctl suspend";
                      }
                      {
                        key = "r";
                        desc = "Reboot";
                        cmd = "reboot";
                      }
                      {
                        key = "o";
                        desc = "Off";
                        cmd = "poweroff";
                      }
                    ];
                  }
                  {
                    key = "k";
                    desc = "Kill";
                    cmd = "ps | select pid name | sort-by pid | (to tsv -n | rofi -dmenu -i -p \"kill\") | from tsv -n | get 0.column0 | ^kill $in";
                  }
                  {
                    key = "K";
                    desc = "Kill!";
                    cmd = "ps | select pid name | sort-by pid | (to tsv -n | rofi -dmenu -i -p \"kill!\") | from tsv -n | get 0.column0 | ^kill -9 $in";
                  }
                  {
                    key = "v";
                    desc = "Set volume";
                    cmd = "rofi -dmenu -i -p \"Volume %\" | wpctl set-volume @DEFAULT_AUDIO_SINK@ $\"($in)%\"";
                  }
                  {
                    key = "b";
                    desc = "Set brightness";
                    cmd = "rofi -dmenu -i -p \"Brightness %\" | brightnessctl set $\"($in)%\"";
                  }
                  (
                    let
                      open = [
                        {
                          name = "GitHub: NixOS unstable";
                          value = "https://github.com/NixOS/nixpkgs/tree/nixos-unstable";
                        }
                        {
                          name = "Noogle";
                          value = "https://noogle.dev";
                        }
                        {
                          name = "NixOS Manual: unstable";
                          value = "https://nixos.org/manual/nixos/unstable";
                        }
                      ];
                    in
                    {
                      key = "o";
                      desc = "Open";
                      cmd = "let opts = (open ${pkgs.writers.writeJSON "json" open} | from json); ropen ...$opts";
                    }
                  )
                ];
            };
          };
        };
        services = {
          gpg-agent.enable = true;
          mako.enable = true;
          clipse.enable = true;
          pass-secret-service.enable = true;
          wpaperd.enable = true;
          wpaperd.settings = {
            default = {
              path = "${config.xdg.userDirs.pictures}/bg";
              duration = "10m";
              initial-transition = true;
              transition-time = 2000;
            };
          };
          emacs = {
            enable = true;
            package = pkgs.emacs-custom;
            extraOptions = [ "--init-directory=~/.config/emacs" ];
            defaultEditor = true;
            client.enable = true;
            startWithUserSession = "graphical";
          };
          pantalaimon = {
            enable = true;
            settings = {
              local-matrix = {
                Homeserver = "https://matrix.idimitrov.dev";
                ListenAddress = "127.0.0.1";
                ListenPort = 8009;
                SSL = true;
              };
            };
          };
        };
        systemd.user.services = {
          wpaperd.Service.ExecStartPre = "${pkgs.uutils-coreutils-noprefix}/bin/sleep 1";
          emacs.Service.ExecStartPost = [
            "-${pkgs.emacs-custom}/bin/emacsclient --create-frame --no-wait"
          ];
          web4ai = {
            Install = {
              WantedBy = [ "graphical-session.target" ];
            };
            Service = {
              Type = "exec";
              ExecStart = [ "${pkgs.web4ai}/bin/web4ai --port=5353 --stateless" ];
            };
          };
        };
        wayland.windowManager.sway.enable = true;
        catppuccin = catppuccinSettings // {
          firefox.enable = false;
          waybar.mode = "createLink";
        };
        wayland.windowManager.sway = {
          config = {
            keybindings = pkgs.lib.mkOptionDefault {
              "Mod4+o" = "exec wlr-which-key";
            };
            startup = [
              { command = "swaymsg workspace 1"; }
              { command = "exec kitty --app-id=scratchy --hold swaymsg move scratchpad"; }
            ];
            assigns = {
              "1" = [
                { app_id = "^emacs$"; }
                { app_id = "^scratchy$"; }
              ];
              "2" = [ { app_id = "^org.ladybird.Ladybird$"; } ];
              "9" = [ { app_id = "^chromium-browser$"; } ];
            };
            input = {
              "*" = {
                xkb_layout = "us,bg";
                xkb_options = "grp:win_space_toggle";
                xkb_variant = ",phonetic";
              };
            };
          };
        };
        home = {
          username = "ivand";
          homeDirectory = "/home/ivand";
          stateVersion = osConfig.system.nixos.release;
        };
        programs = {
          ssh.settings = {
            vpsfree-ivand = {
              HostName = "10.0.0.1";
              User = "ivand";
            };
            vpsfree-git = {
              HostName = "10.0.0.1";
              User = "git";
            };
          };
          git = {
            settings = {
              user.name = "Ivan Kirilov Dimitrov";
              user.email = "ivan@idimitrov.dev";
              github.user = "ivandimitrov8080";
            };
            signing.key = "ED7A E641 69C1 DB37 F48D  68A7 1C27 6C0A 3909 B508";
          };
        };
      };
  };
  hardware.bluetooth.enable = true;
  time.timeZone = "UTC";
  environment = {
    systemPackages = with pkgs; [
      simplex-chat-desktop
    ];
  };
  users = {
    users = {
      ivand = {
        isNormalUser = true;
        createHome = true;
        shell = pkgs.nushell;
        extraGroups = [
          "adbusers"
          "adm"
          "audio"
          "bluetooth"
          "wpa_supplicant"
          "dialout"
          "input"
          "kvm"
          "mlocate"
          "realtime"
          "render"
          "ssh"
          "video"
          "wheel"
          "transmission"
        ];
        hashedPassword = "$y$j9T$Wf9ljhi4c.LUoX/LJEll//$cTP..D/lBWq1PPCzaHhym8V.cibPTjy2JvRYLTf5SZ7";
      };
    };
    extraGroups = {
      realtime = { };
    };
  };
  zramSwap.enable = true;
  systemd.network.networks = lib.genAttrs [ "wlp45s0" "enp47s0" ] (name: {
    matchConfig.Name = name;
    networkConfig.DHCP = "yes";
    dhcpV4Config.UseDNS = false;
    dhcpV6Config.UseDNS = false;
    ipv6AcceptRAConfig.UseDNS = false;
  });
  networking = {
    hostName = "nova";
    firewall.interfaces.wg0 = {
      allowedTCPPorts = [
        26969 # linking port
      ];
      allowedUDPPorts = [
        26969 # linking port
      ];
    };
    wireless = {
      enable = true;
      allowAuxiliaryImperativeNetworks = true;
      userControlled = true;
      networks = {
        "3G".psk = "bumshakalaka";
        "danasol.dn".psk = "hellosunshine";
        "Mzone 301".psk = "Mzone@107";
        "Luna House".psk = "68686868";
        "Gold Time".psk = "goldtime";
        "Ngoc Tu T3".psk = "tuannhan";
      };
    };
    stevenblack = {
      enable = true;
      block = [
        "fakenews"
        "gambling"
      ];
    };
  };
  programs = {
    java.enable = true;
    tack.enable = true;
    mepo.enable = true;
  };
  system.stateVersion = config.system.nixos.release;
  custom = {
    wireguard = {
      enable = true;
      killswitch = true;
      localhost = true;
      ips = [ "10.0.0.2/32" ];
      privateKeyFile = "/etc/systemd/network/wg0.key";
      peers = [
        {
          name = "vpsfree";
          publicKey = "iRSHYRPRELX8lJ2eHdrEAwy5ZW8f5b5fOiIGhHQwKFg=";
          allowedIPs = [
            "0.0.0.0/0"
            "::/0"
          ];
          endpoint = "37.205.13.29:51820";
          persistentKeepalive = 7;
        }
      ];
    };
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
    greetd.settings = {
      initial_session = {
        command = "sway";
        user = "ivand";
      };
    };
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
