# Apply patches to dawarich
{ ... }:
_final: prev: {
  dawarich = prev.dawarich.overrideAttrs (oldAttrs: {
    patches = (oldAttrs.patches or [ ]) ++ [
      # Geocoder needs special header to bypass protections
      ./0001-add-header-geocoder.diff
    ];
  });
}
