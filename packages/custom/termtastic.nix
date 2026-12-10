{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  sqlite,
  wayland,
  makeWrapper,
}:
let
  version = "1.1.2";
in
rustPlatform.buildRustPackage {
  pname = "termtastic";
  inherit version;

  src = fetchFromGitHub {
    owner = "acelot";
    repo = "termtastic";
    tag = "v${version}";
    hash = "sha256-5sz4YhrH9jMOKjqN13ape5ZEXFpr5zWZCqO4ynzq3Mc=";
  };

  cargoHash = "sha256-7fIvKOy43tNY7qGU+P7aK+SlnNKvSGImVocNwfej4O8=";

  nativeBuildInputs = [ pkg-config makeWrapper ];
  buildInputs = [ sqlite ];

  env = {
    GIT_REF_TYPE = "tag";
    GIT_REF_NAME = "v${version}";
  };

  # The Wayland clipboard backend loads libwayland-client at runtime.
  postInstall = ''
    wrapProgram $out/bin/termtastic \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ wayland ]}"
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    "$out/bin/termtastic" --version | grep -Fx "v${version}"
    "$out/bin/termtastic" --help > /dev/null
    runHook postInstallCheck
  '';

  meta = {
    description = "Feature-rich Meshtastic console client";
    homepage = "https://github.com/acelot/termtastic";
    license = lib.licenses.gpl3Only;
    mainProgram = "termtastic";
    platforms = lib.platforms.linux;
  };
}
