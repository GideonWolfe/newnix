{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  python3,
  xxd,
  pkgsCross,
  qt6,
  libusb1,
  ffmpeg,
  desktop-file-utils,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "fpv-pitscope";
  version = "0.19.0";

  src = fetchFromGitHub {
    owner = "Pwn3dP4nd4";
    repo = "FPV-PitScope";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-hoWKxTsFAMYawIVIGc/y/pjSxK5jJ+83P7nvfWkZXUc=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    python3
    xxd
    qt6.qttools
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtserialport
    libusb1
    ffmpeg
  ];

  cmakeFlags = [
    (lib.cmakeBool "KP_WITH_RADIO" true)
    # Assemble the Wi-Fi chip's on-device firmware, not a MIPS host executable.
    (lib.cmakeFeature "KEPYUR_MIPS_PREFIX"
      "${pkgsCross.mipsel-linux-gnu.stdenv.cc.bintools.bintools}/bin/mipsel-unknown-linux-gnu-")
    (lib.cmakeFeature "KP_UDEV_RULES_DIR" "${placeholder "out"}/lib/udev/rules.d")
  ];

  buildFlags = [ "FPV-PitScope" ];

  doCheck = true;
  checkPhase = ''
    runHook preCheck

    export HOME="$TMPDIR/home"
    export QT_QPA_PLATFORM=offscreen
    mkdir -p "$HOME"
    cmake --build . --parallel "$NIX_BUILD_CORES" --target \
      digital_scan_test video_recorder_test radio_status_test main_window_test
    for t in digital_scan_test video_recorder_test radio_status_test main_window_test; do
      ./"$t"
    done

    runHook postCheck
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ desktop-file-utils ];
  installCheckPhase = ''
    runHook preInstallCheck
    test -x "$out/bin/FPV-PitScope"
    desktop-file-validate "$out/share/applications/FPV-PitScope.desktop"
    test -f "$out/share/icons/hicolor/256x256/apps/FPV-PitScope.png"
    test -f "$out/lib/udev/rules.d/60-kepyur.rules"
    runHook postInstallCheck
  '';

  meta = {
    description = "Analog FPV video receiver and channel analyzer using RTL8812BU Wi-Fi adapters";
    homepage = "https://github.com/Pwn3dP4nd4/FPV-PitScope";
    license = lib.licenses.gpl2Only;
    mainProgram = "FPV-PitScope";
    platforms = lib.platforms.linux;
  };
})
