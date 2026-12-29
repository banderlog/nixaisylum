# Docker owns its virtual links. The VM's 10-lan.network matches Name=* and
# would otherwise remove bridge addresses and detach veth ports for DHCP.
{ pkgs, ... }:
{
  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = with pkgs; [ docker e2fsprogs ];
  virtualisation.docker.enable = true;
  systemd.network.networks."05-docker" = {
    matchConfig.Name = "docker0 br-* veth*";
    linkConfig.Unmanaged = true;
  };

  # Keep Docker's managed containerd, layers and build cache together on ext4,
  # not on the VM's RAM-backed root or directly on a VirtioFS overlay upper.
  # Prepare the sparse file once with sandbox/docker-disk.sh before sync.
  boot.kernelModules = [ "loop" "ext4" ];
  systemd.mounts = [
    {
      what = "/workspace/.docker-cache/docker.ext4";
      where = "/var/lib/docker";
      type = "ext4";
      options = "loop,noauto";
      requires = [ "workspace.mount" ];
      after = [ "workspace.mount" ];
    }
  ];
  systemd.services.docker = {
    requires = [ "var-lib-docker.mount" ];
    after = [ "var-lib-docker.mount" ];
  };
}
