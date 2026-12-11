{ config, ... }:
{
  virtualisation.oci-containers.containers.slskd = {
    # Stay on 0.24: 0.25/0.26 require transfer and file-permission configuration migrations.
    image = "slskd/slskd:0.24.5";
    user= "1000:100";
    extraOptions = [ "--network=media" ];
    ports = [
      "${builtins.toString config.custom.world.services.slskd.port}:5030" # HTTP
      "5031:5031" # HTTPS #TODO: might need to swap these so HTTPS is the var
      "50300:50300"
    ];
    environment = {
      SLSKD_REMOTE_CONFIGURATION = "true";
    };
    autoStart = true;
    volumes = [
      "/data/slskd/app/:/app/"
      "/nas/tank/media/music/:/music/"
      "${config.custom.world.hosts.proxmox.vms.vm_media.musicDownloadsDir}:/downloads"
    ];
  };
}
