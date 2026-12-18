{
  lib,
  nixosConfigurations,
  relabelInstance,
  ...
}:
let
  hosts = lib.my.filterHosts [
    (cfg: cfg.services.matrix-continuwuity.enable)
    (cfg: cfg.services.matrix-continuwuity.settings.global.allow_prometheus_metrics or false)
  ] nixosConfigurations;

  targets = [
    (config: config.services.matrix-continuwuity.prometheus-host)
  ];
in
{
  static_configs = lib.my.mkStaticConfigs hosts targets;
  relabel_configs = relabelInstance;

  scheme = "http";
  metrics_path = "/_continuwuity/metrics";
}
