# Configuration for atticd (Nix Binary Cache) on Phobos
{
  config,
  lib,
  secrets,
  ...
}:
let
  host = "nix-cache.diogotc.com";
  port = lib.my.ports.atticd;
  dbUser = config.services.atticd.user;
in
{
  age.secrets = {
    phobosAtticdEnvVariables = {
      # Contains the following variables:
      # - ATTIC_SERVER_TOKEN_HS256_SECRET_BASE64
      file = secrets.host.atticdEnvVariables;
    };
  };

  services.postgresql = {
    ensureUsers = [
      {
        name = dbUser;
        ensureDBOwnership = true;
      }
    ];
    ensureDatabases = [ dbUser ];
  };

  services.atticd = {
    enable = true;
    mode = "monolithic";
    environmentFile = config.age.secrets.phobosAtticdEnvVariables.path;
    settings = {
      listen = "[::1]:${toString port}";
      allowed-hosts = [ host ];
      api-endpoint = "https://${host}/";
      soft-delete-caches = false;
      require-proof-of-possession = true;

      # https://github.com/zhaofengli/attic/issues/352
      database.url = "postgresql:///${dbUser}?user=${dbUser}";

      chunking = {
        nar-size-threshold = 65536; # chunk files that are 64 KiB or larger
        min-size = 16384; # 16 KiB
        avg-size = 65536; # 64 KiB
        max-size = 262144; # 256 KiB
      };

      compression = {
        type = "zstd";
      };

      garbage-collection = {
        interval = "12 hours";
        default-retention-period = "7 days";
      };
    };
  };

  # bypass cloudflare for localhost
  networking.hosts = {
    "127.0.0.1" = [ host ];
    "::1" = [ host ];
  };

  # The service above is supposed to detect this based on the database string,
  # but since we're using the shorthand, it doesn't.
  systemd.services.atticd.after = [
    "postgresql.service"
    "nss-lookup.target"
  ];

  services.nginx.virtualHosts.${host} = {
    enableACME = true;
    locations."/" = {
      proxyPass = "http://[::1]:${toString port}";
      extraConfig = ''
        client_max_body_size 5G;
      '';
    };
  };
}
