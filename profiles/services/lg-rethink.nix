# Module for lg-rethink.
# Firewall configuration is not here since it is host dependent (see hosts/hera/iot-ap.nix for example).
{
  config,
  lib,
  pkgs,
  secrets,
  ...
}:
let
  domain = "rethink.${config.networking.hostName}.diogotc.com";
  dataDir = "/var/lib/lg-rethink";

  rethinkConfig = {
    hostname = "rethink.lan";

    homeassistant = {
      mqtt_url = "mqtt://localhost:${toString lib.my.ports.mqtt}";
      discovery_prefix = "homeassistant";
      rethink_prefix = "rethink";
      mqtt_user = "rethink";
    };
    ca_key_file = "${dataDir}/ca.key";
    ca_cert_file = "${dataDir}/ca.cert";
    https_port = {
      bind = lib.my.ports.rethinkHttps;
      advertise = 443;
    };
    mqtts_port = {
      bind = lib.my.ports.rethinkMqtts;
      advertise = 8883;
    };

    # we only care about thinq2
    thinq1_https_port = null;
    thinq1_port = null;

    management_port = {
      address = "::1";
      bind = lib.my.ports.rethinkManagement;
    };

    bridge = {
      dns = [
        "https://1.1.1.1/dns-query"
        "https://8.8.8.8/dns-query"
      ];
      storage_path = "${dataDir}/state";
    };

    log = [
      "status"
      "incoming"
      "HTTPS"
      "publish"
      "MGMT"
    ];
  };

  configPath = pkgs.writeText "rethink-config.json" (lib.toJSON rethinkConfig);
in
{
  age.secrets.rethinkMqttPassword.file = secrets.host.rethinkMqttPassword;

  services.nginx.virtualHosts = {
    ${domain} = {
      enableACME = true;
      autheliaRules = "group:rethink-${config.networking.hostName}";
      restrictToNebula = true;
      locations."/" = {
        enableAuthelia = true;
        proxyPass = "http://[::1]:${toString lib.my.ports.rethinkManagement}";
      };
    };
  };

  systemd.services.lg-rethink = {
    description = "LG Cloud local mock implementation";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      ExecStart = "${lib.getExe pkgs.my.lg-rethink} ${lib.escapeShellArg configPath}";

      Type = "simple";
      Restart = "on-failure";
      RestartSec = 3;
      DynamicUser = true;

      StateDirectory = "lg-rethink";
      StateDirectoryMode = "0700";

      LoadCredential = [
        "mqtt_pass:${config.age.secrets.rethinkMqttPassword.path}"
      ];

      # Hardening
      CapabilityBoundingSet = "";
      NoNewPrivileges = true;
      PrivateUsers = true;
      PrivateTmp = true;
      PrivateDevices = true;
      PrivateMounts = true;
      ProtectClock = true;
      ProtectControlGroups = true;
      ProtectHome = true;
      ProtectHostname = true;
      ProtectKernelLogs = true;
      ProtectKernelModules = true;
      ProtectKernelTunables = true;
      RestrictAddressFamilies = [
        "AF_INET"
        "AF_INET6"
      ];
      RestrictNamespaces = true;
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
    };
  };

  modules.impermanence.directories = [
    (lib.my.toPrivateStateDirectory dataDir)
  ];
  modules.services.restic.paths = [
    (lib.my.toPrivateStateDirectory dataDir)
  ];
}
