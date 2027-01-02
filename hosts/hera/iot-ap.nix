# IoT local WiFi access point (air-gapped)
{
  config,
  lib,
  secrets,
  ...
}:
let
  wlanInterface = "wlp0s20f0u11";

  subnet = "192.168.67";
in
{
  age.secrets.iotLocalApPassword.file = secrets.host.iotLocalApPassword;

  services.hostapd = {
    enable = true;
    radios.${wlanInterface} = {
      band = "2g";
      countryCode = "PT";
      networks.${wlanInterface} = {
        ssid = "iot-local";
        authentication = {
          mode = "wpa2-sha256";
          wpaPasswordFile = config.age.secrets.iotLocalApPassword.path;
        };
        apIsolate = true;
      };
    };
  };

  networking.interfaces.${wlanInterface} = {
    useDHCP = false;
    ipv4.addresses = [
      {
        address = "${subnet}.1";
        prefixLength = 24;
      }
    ];
  };

  networking.firewall = {
    interfaces = {
      ${wlanInterface} = {
        allowedTCPPorts = with lib.my.ports; [
          rethinkHttps
          rethinkMqtts
        ];
        allowedUDPPorts = with lib.my.ports; [
          dhcpServer
          dhcpClient
          dnsmasq
        ];
      };
    };
  };

  services.dnsmasq = {
    enable = true;
    resolveLocalQueries = false;
    settings = {
      port = lib.my.ports.dnsmasq; # DNS server port
      domain-needed = true;
      bogus-priv = true;
      no-resolv = true;

      interface = [
        wlanInterface
      ];
      dhcp-range = [
        "${subnet}.50,${subnet}.254,24h"
      ];
      dhcp-option = [
        # 0.0.0.0 below means "the server running dnsmasq"
        "option:router,0.0.0.0" # set default gateway
        "option:dns-server,0.0.0.0" # set dns server
      ];

      # Redirect all queries in the DNS server to ourselves
      # This is used to MITM IoT devices in the network
      address = [
        "/#/${subnet}.1"
      ];
    };
  };

  # Force DNS queries to go through dnsmasq
  # Redirect lg-rethink ports
  networking.nftables.tables."nixos-nat".content = lib.mkAfter ''
    chain pre {
      iifname "${wlanInterface}" udp dport 53 redirect to :${toString lib.my.ports.dnsmasq}
      iifname "${wlanInterface}" tcp dport 443 redirect to :${toString lib.my.ports.rethinkHttps}
      iifname "${wlanInterface}" tcp dport 8883 redirect to :${toString lib.my.ports.rethinkMqtts}
    }
  '';

  modules.impermanence.directories = [ "/var/lib/dnsmasq" ];
  modules.services.restic.paths = [ "/var/lib/dnsmasq" ];
}
