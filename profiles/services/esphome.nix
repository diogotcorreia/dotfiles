{
  config,
  inputs,
  pkgs,
  ...
}:
let
  domain = "esphome.${config.networking.hostName}.diogotc.com";

  stateDir = "/var/lib/esphome";
  socket = "/run/esphome.sock";
in
{
  # Use module from nixos-unstable
  disabledModules = [
    "services/home-automation/esphome.nix"
  ];
  imports = [
    (inputs.nixpkgs-unstable + "/nixos/modules/services/home-automation/esphome.nix")
  ];

  services.esphome = {
    enable = true;
    enableUnixSocket = true;
    package = pkgs.esphome-device-builder; # see overlays/esphome-device-builder
    trustedDomains = [ domain ];

    # Do not expose remote build to the network
    # TODO: figure out how to disable it
    remoteBuildAddress = "127.0.0.1";
  };

  services.nginx.virtualHosts = {
    ${domain} = {
      enableACME = true;
      restrictToNebula = true;
      autheliaHealthchecksPath = "/ping";
      autheliaRules = "group:esphome-${config.networking.hostName}";
      locations."/" = {
        enableAuthelia = true;
        proxyPass = "http://unix:${socket}";
      };
    };
  };

  systemd.services.esphome =
    let
      cacheDir = "/var/cache/esphome";
    in
    {
      environment = {
        # Fix UV trying to write to /var/empty
        UV_CACHE_DIR = "${cacheDir}/uv";
        # Move build dirs to cache directory instead
        PLATFORMIO_CACHE_DIR = "${cacheDir}/platformio";
        ESPHOME_BUILD_PATH = "${cacheDir}/build";
      };
      serviceConfig = {
        CacheDirectory = "esphome";
        CacheDirectoryMode = "0750";
      };
    };

  systemd.sockets.esphome = {
    description = "ESPHome web socket";
    wantedBy = [ "sockets.target" ];
    listenStreams = [ socket ];
    socketConfig = {
      SocketUser = config.services.nginx.user;
      SocketGroup = config.services.nginx.group;
      SocketMode = "0660";
    };
  };

  modules.impermanence.directories = [
    stateDir
  ];

  modules.services.restic = {
    paths = [
      stateDir
    ];
    exclude = [
      "${stateDir}/.platformio"
      "${stateDir}/.esphome/build"
      "${stateDir}/.esphome/.espressif"
    ];
  };
}
