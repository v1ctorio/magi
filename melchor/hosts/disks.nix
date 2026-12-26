# Root resets at boot. Hosts set where /persist lives.
let
  ext4 = mountpoint: {
    type = "filesystem";
    format = "ext4";
    inherit mountpoint;
  };
in
{
  disko.devices = {
    disk.system = {
      device = "/dev/vda";
      content = {
        type = "gpt";
        partitions = {
          bios = { size = "1M"; type = "EF02"; };
          boot = { size = "512M"; content = ext4 "/boot"; };
          swap = { size = "2G"; content.type = "swap"; };
          nix = { size = "100%"; content = ext4 "/nix"; };
        };
      };
    };
    nodev."/" = {
      fsType = "tmpfs";
      mountOptions = [ "size=1G" "mode=755" ];
    };
  };
  fileSystems."/persist".neededForBoot = true;
}
