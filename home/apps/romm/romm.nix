{ config, lib, osConfig, pkgs, ... }:

let
  service = osConfig.custom.world.services.romm;
  url = "${service.protocol}://${service.ip}:${toString service.port}/";
in
{
  imports = [ ../chromium/chromium.nix ];

  xdg.dataFile."icons/hicolor/512x512/apps/romm.png".source = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/homarr-labs/dashboard-icons/d767d7327db7f8ebd3715b552523f61889eea41c/png/romm.png";
    hash = "sha256-gsj0giobI9zLRX61pukt+Rs+D2M5WL9ME1lOoeF01g0=";
  };

  xdg.desktopEntries.romm = {
    name = "RomM";
    comment = "Game library and emulation in a Chromium app window";
    exec = "${lib.getExe config.programs.chromium.package} --app=${url}";
    icon = "romm";
    terminal = false;
    categories = [ "Game" ];
  };
}
