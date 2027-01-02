# Configuration for hera (home server)
{
  config,
  lib,
  pkgs,
  profiles,
  ...
}:
{
  imports = with profiles; [
    editors.neovim.base
    hardware.filesystem.zfs-impermanence
    hardware.fwupd
    hardware.zram
    meta.server
    security.acme.cloudflare
    security.fail2ban
    security.secureboot
    services.continuwuity
    services.dashy
    services.discord-bots.alt-urls-discord-bot
    services.esphome
    services.lg-rethink
    services.nginx.common
    shell.zellij
  ];

  # Host Id
  networking.hostId = "93ae55de";

  my.filesystem.mainDisk = "/dev/nvme0n1";

  # /tmp configuration
  boot.tmp.cleanOnBoot = true;

  # Network Configuration
  networking = {
    interfaces.${config.my.networking.wiredInterface} = {
      ipv4.addresses = [
        {
          address = "192.168.1.3";
          prefixLength = 24;
        }
      ];
    };
    defaultGateway = {
      address = "192.168.1.1";
      interface = config.my.networking.wiredInterface;
    };
    nat = {
      enable = true;
      externalInterface = config.my.networking.wiredInterface;
    };
  };

  my.networking.wiredInterface = "enp0s31f6";

  # PostgreSQL
  services.postgresql.package = pkgs.postgresql_18;

  # Modules
  modules = {
    server = {
      enable = true;
    };
    services = {
      dnsoverhttps.enable = true;
      healthchecks = {
        enable = true;
      };
      # Nebula (VPN)
      nebula = {
        enable = true;
        firewall.inbound = [
          {
            port = lib.my.ports.http;
            proto = "tcp";
            group = "dtc";
          }
          {
            port = lib.my.ports.https;
            proto = "tcp";
            group = "dtc";
          }
          {
            # allow uptime server to ping services
            port = lib.my.ports.http;
            proto = "tcp";
            group = "uptime";
          }
          {
            # allow uptime server to ping services
            port = lib.my.ports.https;
            proto = "tcp";
            group = "uptime";
          }
        ];
      };
      restic = {
        enable = true;
        timerConfig = {
          OnCalendar = "03:05";
        };
      };
      wireguard-server = {
        enable = true;
        subnet = "192.168.101";
        peers = (
          with lib.my.wireguard-keys;
          [
            {
              publicKey = bluejay;
              lastOctect = 2;
            }
            {
              publicKey = bacchus;
              lastOctect = 3;
            }
          ]
        );
      };
    };
    shell = {
      git.enable = true;
      lf.enable = true;
    };
    impermanence = {
      directories = [
        "/etc/NetworkManager/system-connections"
      ];
    };
  };

  # System state version
  system.stateVersion = "26.11";
}
