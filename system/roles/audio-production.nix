# Recording tools, low-latency audio, and supported studio hardware.
{
  imports = [
    ../modules/system/pipewire.nix
    ../modules/hardware/umc204hd.nix
    ../../packages/audio/utils.nix
    ../../packages/music/music-production.nix
  ];

  home-manager.sharedModules = [
    ../../home/apps/reaper/reaper.nix
  ];

  # Hold the tested buffer size while JACK clients run; 256 caused UMC playback underruns.
  services.pipewire.extraConfig.jack."90-recording" = {
    "jack.properties" = {
      "node.latency" = "512/48000";
      "node.force-quantum" = 512;
    };
  };
}
