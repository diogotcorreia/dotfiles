{
  fetchFromGitHub,
  lib,
  python3Packages,
  ...
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "tasmota-decode-config";
  # renovate: datasource=github-tags depName=tasmota/decode-config versioning=semver
  version = "16.1.0";

  src = fetchFromGitHub {
    owner = "tasmota";
    repo = "decode-config";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PYt58ZS5lNwB8SE6RtxVxpK8HUP1dpGczM3TwL8e0dI=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    configargparse
    paho-mqtt
    requests
  ];

  pyproject = true;

  postInstall = ''
    mv $out/bin/decode-config{.py,}
  '';

  meta = with lib; {
    description = "Backup/restore and decode configuration tool for Tasmota";
    homepage = "https://github.com/tasmota/decode-config";
    license = licenses.lgpl3;
    mainProgram = "decode-config";
    platforms = platforms.linux;
  };
})
