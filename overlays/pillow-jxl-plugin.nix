# Ignore openexr failure: https://github.com/NixOS/nixpkgs/issues/599382
{ ... }:
(_: prev: {
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_finalPython: prevPython: {
      pillow-jxl-plugin = prevPython.pillow-jxl-plugin.overridePythonAttrs {
        doCheck = false;
      };
    })
  ];
})
