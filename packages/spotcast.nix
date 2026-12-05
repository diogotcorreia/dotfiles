{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
  python3Packages,
}:
buildHomeAssistantComponent (finalAttrs: {
  owner = "Mincka";
  domain = "spotcast";
  version = "6.6.8";

  src = fetchFromGitHub {
    owner = "Mincka";
    repo = "spotcast";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7JAmU5XStxiXb0IsVwH9QS6bSQV8l2+GqMe7WgnGKNE=";
  };

  propagatedBuildInputs = with python3Packages; [
    spotipy
    spotifyaio
    rapidfuzz
  ];

  meta = {
    changelog = "https://github.com/fondberg/spotcast/releases";
    description = "Home assistant custom component to start Spotify playback on an idle chromecast device as well as control spotify connect devices";
    homepage = "https://github.com/fondberg/spotcast";
    license = lib.licenses.asl20;
  };
})
