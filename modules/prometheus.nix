# Extra options for prometheus scraping
{ config, lib, ... }: {
  options = {
    services.stalwart.prometheus-host = lib.my.mkConstOption "stalwart.${config.networking.fqdn}";

    services.matrix-continuwuity.prometheus-host = lib.my.mkConstOption "continuwuity.${config.networking.fqdn}";
  };
}
