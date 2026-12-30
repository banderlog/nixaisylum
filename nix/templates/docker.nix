## Docker with persistent storage
# Docker owns its virtual links. The VM's 10-lan.network matches Name=* and
# would otherwise remove bridge addresses and detach veth ports for DHCP.
{ lib, pkgs, ... }:
let
  disk = "/workspace/.docker-cache/docker.ext4";
  diskDir = dirOf disk;
  diskSize = "32G";
in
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
  boot.kernelModules = [ "loop" "ext4" ];
  systemd.services.docker-disk = {
    description = "Prepare Docker's sparse ext4 disk";
    unitConfig = {
      # The mount still gets Before=local-fs.target even with noauto.
      DefaultDependencies = false;
      ConditionPathExists = "!${disk}";
      RequiresMountsFor = diskDir;
    };
    serviceConfig.Type = "oneshot";
    path = [ pkgs.coreutils pkgs.e2fsprogs ];
    script = ''
      mkdir -p ${lib.escapeShellArg diskDir}
      tmp=$(mktemp ${lib.escapeShellArg "${disk}.XXXXXX"})
      trap 'rm -f "$tmp"' EXIT
      truncate -s ${lib.escapeShellArg diskSize} "$tmp"
      mkfs.ext4 -q -F "$tmp"
      # Publish only a finished filesystem, never replacing an existing disk.
      ln -T "$tmp" ${lib.escapeShellArg disk}
    '';
  };
  systemd.mounts = [
    {
      what = disk;
      where = "/var/lib/docker";
      type = "ext4";
      options = "loop,noauto";
      requires = [ "docker-disk.service" ];
      after = [ "docker-disk.service" ];
      unitConfig.RequiresMountsFor = diskDir;
    }
  ];
  systemd.services.docker = {
    requires = [ "var-lib-docker.mount" ];
    after = [ "var-lib-docker.mount" ];
  };
}
