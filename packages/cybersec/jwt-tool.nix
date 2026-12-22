{
  fetchFromGitHub,
  lib,
  python3Packages,
  ...
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "jwt-tool";
  # renovate: datasource=github-tags depName=ticarpi/jwt_tool versioning=semver
  version = "2.3.0";

  src = fetchFromGitHub {
    owner = "ticarpi";
    repo = "jwt_tool";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hro7Big55b26BW3hyr8pE7f8vq/ley+M4Yiuk9SJObg=";
  };

  dependencies = with python3Packages; [
    # cprint
    pycryptodomex
    requests
    termcolor
  ];

  format = "other"; # no setup.py

  installPhase = ''
    install -Dm0775 jwt_tool.py $out/bin/jwt-tool
  '';

  meta = with lib; {
    description = "A toolkit for testing, tweaking and cracking JSON Web Tokens";
    homepage = "https://github.com/ticarpi/jwt_tool";
    license = licenses.gpl3;
    platforms = platforms.linux;
  };
})
