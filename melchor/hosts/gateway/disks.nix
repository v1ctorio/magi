let
  ext4 = mountpoint: {
    type = "filesystem";
    format = "ext4";
    inherit mountpoint;
  };
in
{
  disko.imageBuilder.imageFormat = "qcow2";
  disko.devices = {
    disk.system = {
      type = "disk";
      device = "/dev/vda";
      imageSize = "16G";
      imageName = "gateway";
      content = {
        type = "gpt";
        partitions = {
          bios = {
            size = "1M";
            type = "EF02";
          };
          boot = {
            size = "512M";
            content = ext4 "/boot";
          };
          swap = {
            size = "2G";
            content.type = "swap";
          };
          persist = {
            size = "1G";
            content = ext4 "/persist";
          };
          nix = {
            size = "100%";
            content = ext4 "/nix";
          };
        };
      };
    };
    nodev."/" = {
      fsType = "tmpfs";
      mountOptions = [ "size=512M" "mode=755" ];
    };
  };
}
