{ pkgs, lib, config, ... }:

let
  recyclarrConfigDir = "/data/recyclarr/config";
in
{
  virtualisation.oci-containers.containers.recyclarr = {
    # https://hub.docker.com/r/recyclarr/recyclarr/tags
    # Stay on v8: v9 replaces the cron container with a server and changes CLI behavior.
    image = "recyclarr/recyclarr:8.8.1";
    autoStart = true;
    extraOptions = [ "--network=media" ];
    user= "1000:100";
    volumes = [
      "${recyclarrConfigDir}:/config/"
    ];
  };
}
