{
  services.pipewire.wireplumber.extraConfig."90-umc204hd" = {
    "monitor.alsa.rules" = [
      {
        matches = [
          { "node.name" = "~alsa_input.usb-BEHRINGER_UMC204HD_192k-00.*"; }
          { "node.name" = "~alsa_output.usb-BEHRINGER_UMC204HD_192k-00.*"; }
        ];
        actions.update-props = {
          # Keep capture/playback open to avoid idle resume delays.
          "session.suspend-timeout-seconds" = 0;
        };
      }
    ];
  };

  # Prevent USB autosuspend for this interface, without affecting other devices.
  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="1397", ATTR{idProduct}=="0508", TEST=="power/control", ATTR{power/control}="on"
  '';
}
