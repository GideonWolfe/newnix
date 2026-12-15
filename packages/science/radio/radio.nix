{ config, lib, inputs, pkgs, ... }:

let
  pkgs-unstable = import inputs.nixpkgs-unstable {
    inherit (pkgs) system;
  };
  adsb_deku = pkgs.python312Packages.callPackage ../../custom/adsb_deku.nix { };
  qttinysa = pkgs.callPackage ../../custom/qttinysa.nix { };
  fpv-pitscope = pkgs.callPackage ../../custom/fpv-pitscope.nix { };
  sdrtop = pkgs.callPackage ../../custom/sdrtop.nix { };
  termtastic = pkgs-unstable.callPackage ../../custom/termtastic.nix { };
in {
  environment.systemPackages = [
    #########
    # RADIO #
    #########
    pkgs.chirp # GUI programming radios
    pkgs.jtdx # weak signal digital comm modes for HAM
    pkgs.gridtracker # GUI for jdtx
    pkgs.urh # Universal Radio Hacker
    pkgs.qdmr # GUI for DMR radio programming
    pkgs.qradiolink # SDR radio GUI
    # This is installed in the override I made for the theme
    #pkgs.sdrpp # SDR++
    pkgs.cubicsdr # sdr app
    pkgs.sdrangel
    pkgs.gnuradio
    pkgs.satdump # downlink from satellites
    pkgs.inspectrum
    pkgs.rtl-sdr
    pkgs.gqrx
    pkgs.welle-io # DAB/DAB+ decoding (internet radio)
    adsb_deku
    pkgs.unixcw # play a text file as morse code
    inputs.dsd-fme.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.fldigi
    pkgs.js8call
    pkgs.freedv # digital voice for HF radio
    pkgs.qlog # radio logging software
    pkgs.sdr-j-fm
    pkgs.inspectrum # GUI for analyzing captured signals
    pkgs.dump1090-fa
    pkgs.ax25-apps
    pkgs.hackrf
    pkgs.telegraph # morse code GUI
    pkgs.aldo # learn morse code
    pkgs.gpredict
    pkgs.contact # Meshtastic TUI
    termtastic # Meshtastic TUI with TCP, BLE, and serial connections
    pkgs.nanovna-saver # GUI for NanoVNA devices
    pkgs.nanovna-qt # GUI for NanoVNA devices
    qttinysa # GUI for TinySA / TinySA Ultra spectrum analysers
    fpv-pitscope # Analog FPV receiver and channel analyzer for RTL8812BU adapters
    sdrtop # TUI bench instrument for SDR hardware
    pkgs.xnec2c # Antenna simulation software
  ];
  services.udev.packages = [ fpv-pitscope ];
  services.flatpak.packages = [
    # Signal Identification Program
    "com.aresvalley.artemis"
    # Meshtastic GUI
    "org.meshtastic.MeshtasticDesktop"
    # Meshcore GUI
    "page.codeberg.sesivany.Meshy"
  ];
}
