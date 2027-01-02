{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  jq,
  moreutils,
}:
buildNpmPackage (finalAttrs: {
  pname = "lg-rethink";
  # renovate: datasource=github-tags depName=anszom/rethink versioning=loose
  version = "0.1.6";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "anszom";
    repo = "rethink";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3PO8aHDurkecDnzPrCqBq99ENpg4O3d28i7OoTPVy/A=";
  };

  nativeBuildInputs = [
    jq
    moreutils
  ];

  env.EXTRA_PACKAGE_JSON = lib.toJSON {
    name = finalAttrs.pname;
    inherit (finalAttrs) version;
    files = [ "dist/**/*" ];
    bin = {
      rethink-cloud = "dist/rethink-cloud.js";
      rethink-setup = "dist/rethink-setup.js";
    };
  };

  patches = [
    ./0001-mqtt-pass-systemd-credentials.diff
  ];

  # on preBuild instead of postPatch, so that npmDeps does not fail due to missing jq/sponge
  preBuild = ''
    # package.json is missing some stuff
    jq '. * $extra' --argjson extra "$EXTRA_PACKAGE_JSON" package.json | sponge package.json

    # we don't want to use git to determine version
    echo "" > scripts/write-version.sh
  '';

  postBuild = ''
    echo "export const revision = '${finalAttrs.version}'" > dist/util/version.js
  '';

  npmDepsHash = "sha256-eP4OVLIvCsjA4hGqwzEjpp84FdRNW80yMpR5P8YANmY=";

  meta = {
    description = "Fully-local server for LG ThinQ devices (reverse-engineered).";
    changelog = "https://github.com/anszom/rethink/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/anszom/rethink";
    license = lib.licenses.gpl2Only;
    mainProgram = "rethink-cloud";
    maintainers = with lib.maintainers; [ diogotcorreia ];
  };
})
