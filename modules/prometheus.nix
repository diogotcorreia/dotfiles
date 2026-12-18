# Extra options for prometheus scraping
{ config, lib, ... }: {
  options = {
    services.stalwart.prometheus-host = lib.my.mkConstOption "stalwart.${config.networking.fqdn}";
  };
}
