{config, ...}:
let
  downloadsDir = config.custom.world.hosts.proxmox.vms.vm_media.downloadsDir;
in
{
  virtualisation.oci-containers.containers.nzbget = {
    image = "linuxserver/nzbget:v26.3-ls275";
    ports = [ "${builtins.toString config.custom.world.services.nzbget.port}:6789" ];
    autoStart = true;
    extraOptions = [ "--network=media" ];
    environmentFiles = [ config.sops.secrets."nzbget/env".path ];
    environment = {
      PUID = "1000";
      PGID = "100";
    };
    volumes = [
      "/data/nzbget/config/:/config"
      "${downloadsDir}:/downloads"
    ];
  };
}