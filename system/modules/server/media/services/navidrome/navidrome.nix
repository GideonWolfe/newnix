{config, ...}:
{
  virtualisation.oci-containers.containers.navidrome = {
    # 0.64+ migrates item IDs; clients with cached/offline items may need a re-sync.
    image = "deluan/navidrome:0.65.0";
    ports = [ "${builtins.toString config.custom.world.services.navidrome.port}:4533" ];
    autoStart = true;
    user = "1000:100";
    extraOptions = [ "--network=media" ];
    environment = {
      ND_BASEURL = "https://${config.custom.world.services.navidrome.domain}";
    };
    volumes = [
      "/data/navidrome/data/:/data"
      "/nas/tank/media/music/:/music:ro"
    ];
  };
}
