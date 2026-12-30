# Support systemd socket activation with esphome-device-builder
{ ... }:
(_: prev: {
  esphome-device-builder = prev.unstable.esphome-device-builder.overrideAttrs (oldAttrs: {
    patches = (oldAttrs.patches or [ ]) ++ [
      ./0001-support-systemd-socket-activation.diff
    ];
  });
})
