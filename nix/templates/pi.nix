## pi ai coding agent
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [ pi-coding-agent git ];

  # for custom stuff you will need /workspace/.pi/models.json
  environment.variables = {
    PI_CODING_AGENT_DIR="/workspace/.pi";
  };

  # Run after the virtiofs mount for /workspace is ready
  systemd.services.init-pi-home = {
    description = "Create /workspace/.pi directory";
    wantedBy = [ "multi-user.target" ];
    after = [ "workspace.mount" "local-fs.target" ];
    requires = [ "workspace.mount" ]; # Only if /workspace is in microvm.shares
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.coreutils}/bin/mkdir -p /workspace/.pi";
      RemainAfterExit = true;
    };
  };
}
