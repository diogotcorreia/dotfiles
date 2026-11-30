# Apply fix for misaligned icons to waybar
{ ... }:
(_: prev: {
  waybar = prev.waybar.overrideAttrs (oldAttrs: {
    patches = (oldAttrs.patches or [ ]) ++ [
      # https://github.com/Alexays/Waybar/issues/5502#issuecomment-7286118925
      ./0001-align-niri-workspace-numbers.diff
    ];
  });
})
