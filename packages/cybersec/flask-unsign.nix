{
  fetchFromGitHub,
  lib,
  python3Packages,
  ...
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "flask-unsign";
  # renovate: datasource=github-tags depName=Paradoxis/Flask-Unsign versioning=semver
  version = "1.2.1";

  src = fetchFromGitHub {
    owner = "Paradoxis";
    repo = "Flask-Unsign";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/WK3g6Ef3mSKeT3aaSAh5J8estUN4sNmM9Tq9An/18A=";
  };

  pyproject = true;

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    flask
    requests
  ];

  meta = with lib; {
    description = "Command line tool to fetch, decode, brute-force and craft session cookies of a Flask application by guessing secret keys";
    homepage = "https://github.com/Paradoxis/Flask-Unsign";
    license = licenses.mit;
    platforms = platforms.linux;
  };
})
