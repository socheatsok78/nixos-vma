{
  pkgs,
  fetchurl,
  buildVMA,
  convertQcow2ToRaw,
  currentSystem ? pkgs.stdenvNoCC.hostPlatform.system,
  release ? "24.04",
  release_date ? "20261017",
  ...
}:
let
  toLinux = builtins.replaceStrings [ "darwin" ] [ "linux" ];
  targetSystem = toLinux currentSystem;
  cloudImage =
    {
      x86_64-linux = {
        system = "amd64";
        diskImage = fetchurl {
          url = "https://cloud-images.ubuntu.com/noble/${release_date}/noble-server-cloudimg-amd64.img";
          hash = "sha256-BOjyRhoWpE54o3AoRHHylhbN2brxiT3yWAe3H5hbbJQ=";
        };
      };
      aarch64-linux = {
        system = "arm64";
        diskImage = fetchurl {
          url = "https://cloud-images.ubuntu.com/noble/${release_date}/noble-server-cloudimg-arm64.img";
          hash = "sha256-UOJOH7eeiRFuk52Qqnc4969IxEL6G8JRATHgs5xQNI4=";
        };
      };
    }
    .${targetSystem};
in
buildVMA rec {
  pname = "ubuntu-noble-server-cloudimg-${cloudImage.system}";
  version = "${release}.${release_date}";
  diskImage = convertQcow2ToRaw {
    name = pname;
    diskImage = cloudImage.diskImage;
  };
  busType = "scsi0";
  qemuConf = {
    scsihw = "virtio-scsi-pci";
  };
}
