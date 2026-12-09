# Fix security issues with pairdrop
{ ... }:
(_: prev: {
  pairdrop = prev.pairdrop.overrideAttrs (oldAttrs: {
    patches = (oldAttrs.patches or [ ]) ++ [
      # CVE-2026-142300
      ./0001-freeze-proto.patch
      # https://github.com/schlagmichdoch/PairDrop/pull/537
      ./0002-stored-xss.diff
    ];
  });
})
