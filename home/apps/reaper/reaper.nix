{ config, lib, pkgs, ... }:

{
  # Update discovery paths without making REAPER's other preferences read-only.
  home.activation.reaperPluginPaths = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    target=${lib.escapeShellArg "${config.xdg.configHome}/REAPER/reaper.ini"}
    run mkdir -p "$(dirname "$target")"
    if [ ! -f "$target" ]; then
      run touch "$target"
    fi
    run ${pkgs.crudini}/bin/crudini --set "$target" reaper lv2path_linux \
      '/usr/lib/lv2;/usr/local/lib/lv2;~/.lv2;/run/current-system/sw/lib/lv2'
  '';
}
