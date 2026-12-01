{ config, lib, osConfig, pkgs, ... }:

let
  node = osConfig.custom.world.hosts.proxmox.nodes.pve1;
  url = "https://${node.ip}:8006/";
in
{
  imports = [ ../chromium/chromium.nix ];

  xdg.dataFile."icons/hicolor/512x512/apps/proxmox.png".source = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/homarr-labs/dashboard-icons/d767d7327db7f8ebd3715b552523f61889eea41c/png/proxmox.png";
    hash = "sha256-D8U9N7ZoXBr1AY+jfRXvAqFog2Yc79aPbGImTd8r34s=";
  };

  xdg.desktopEntries.proxmox = {
    name = "Proxmox";
    comment = "Proxmox VE management in a Chromium app window";
    exec = "${lib.getExe config.programs.chromium.package} --app=${url}";
    icon = "proxmox";
    terminal = false;
    categories = [ "System" ];
  };
}
