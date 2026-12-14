## opencode ai coding agent
{ pkgs, ... }:
let
  # And put "opencode.json" in project dir
  opencodeWrapped = pkgs.writeShellScriptBin "opencode" ''
    export OPENCODE_CONFIG_DIR="/workspace/.opencode/config"
    export XDG_CONFIG_HOME="/workspace/.opencode/xdg/config"
    export XDG_DATA_HOME="/workspace/.opencode/data"
    export XDG_CACHE_HOME="/workspace/.opencode/cache"
    export XDG_STATE_HOME="/workspace/.opencode/state"
    export OPENCODE_DB="/workspace/.opencode/data/opencode.db"

    mkdir -p "$OPENCODE_CONFIG_DIR" \
             "$XDG_CONFIG_HOME" \
             "$XDG_DATA_HOME" \
             "$XDG_CACHE_HOME" \
             "$XDG_STATE_HOME"

    exec ${pkgs.opencode}/bin/opencode "$@"
  '';
in
{
  ## Add project-specific packages
  environment.systemPackages = with pkgs; [
    opencodeWrapped
    vim
    jq
    git
  ];

  environment.localBinInPath = true;

  environment.variables = {
    EDITOR = "vim";
  };
}
