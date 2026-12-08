{ inputs, ... }:
{
  flake-file.inputs.twindesk = {
    url = "github:inukaasith/twindesk";
  };

  den.aspects.rcorrear-workstation = {
    includes = [ ];

    homeManager =
      {
        lib,
        pkgs,
        ...
      }:
      let
        system = pkgs.stdenv.hostPlatform.system;
        linuxDesktopPackages = [
          pkgs.desktop-file-utils
          pkgs.evolution
          pkgs.firefox
          pkgs.gnome-terminal
          pkgs.gnome-tweaks
          pkgs.gnomeExtensions.caffeine
          pkgs.gnomeExtensions.gsconnect
          pkgs.gnomeExtensions.tailscale
          pkgs.gnomeExtensions.vitals
          pkgs.google-chrome
          pkgs.maestral
          pkgs.simple-scan
          pkgs.uhk-agent
          pkgs.yubioath-flutter
        ];

        linuxWorkstationPackages = [
          pkgs.mpg123
          pkgs.mprime
          pkgs.nfs-utils
          pkgs.pciutils
          pkgs.psmisc
          pkgs.remmina
          pkgs.usbutils
          pkgs.vulkan-tools
          pkgs.wireguard-tools
          pkgs.xclip
          pkgs.xfsprogs
          pkgs.zstd
        ];
      in
      {
        imports = [
          ../../homes/modules/git-signing.nix
          ../../homes/modules/shell-tools.nix
        ];

        dconf = lib.mkIf pkgs.stdenv.isLinux {
          enable = true;
          settings."org/gnome/shell" = {
            disable-user-extensions = false;
            enabled-extensions = with pkgs.gnomeExtensions; [
              caffeine.extensionUuid
              gsconnect.extensionUuid
              tailscale.extensionUuid
              vitals.extensionUuid
            ];
          };
        };

        home = {
          packages = [
            (pkgs.aspellWithDicts (dicts: [
              dicts.en
            ]))

            pkgs.font-awesome
            pkgs.mtr-gui
            pkgs.nix-output-monitor
            pkgs.nix-prefetch-git
            pkgs.nixd
            pkgs.ntfs3g
            pkgs.nvd
            pkgs.podman-compose
            pkgs.podman-desktop
            pkgs.yt-dlp
          ]
          ++ lib.optionals pkgs.stdenv.isLinux [
            inputs.twindesk.packages.${system}.default
          ]
          ++ lib.optionals pkgs.stdenv.isLinux linuxDesktopPackages
          ++ lib.optionals pkgs.stdenv.isLinux linuxWorkstationPackages;
        };

        programs = {
          direnv = {
            enable = true;
            nix-direnv = {
              enable = true;
            };
          };

          bottom = {
            enable = true;
            settings = {
              flags = {
                avg_cpu = true;
                temperature_type = "c";
              };

              colors = {
                low_battery_color = "red";
              };
            };
          };

          nix-index = {
            enable = true;
            enableFishIntegration = true;
          };

          foot = lib.mkIf pkgs.stdenv.isLinux {
            enable = true;
            server.enable = true;
            settings = {
              csd = {
                border-width = 2;
                border-color = "ff404040";
              };

              main = {
                term = "xterm-256color";
              };

              mouse = {
                hide-when-typing = "yes";
              };
            };
          };

          ssh.enable = true;
        };

        services = lib.mkMerge [
          {
            podman = {
              enable = true;
              settings = {
                policy = { };
              };
            };
          }

          (lib.mkIf pkgs.stdenv.isLinux {
            dropbox.enable = true;
          })
        ];
      };
  };
}
