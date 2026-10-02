{
  pkgs,
  fetchurl,
  buildVMA,
  convertQcow2ToRaw,
  currentSystem ? pkgs.stdenvNoCC.hostPlatform.system,
  release ? "22.04",
  release_date ? "20261109",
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
          url = "https://cloud-images.ubuntu.com/jammy/${release_date}/jammy-server-cloudimg-amd64.img";
          hash = "sha256-d9GeU2Vvh8lfH2xr5Zx4kIOz93+gj52IAR7gQIXGH4c=";
        };
      };
      aarch64-linux = {
        system = "arm64";
        diskImage = fetchurl {
          url = "https://cloud-images.ubuntu.com/jammy/${release_date}/jammy-server-cloudimg-arm64.img";
          hash = "sha256-5CmGWthKCDqE/b1Rv2/W5BdLuxYQug1yygEBTGVtRbw=";
        };
      };
    }
    .${targetSystem};
in
buildVMA rec {
  pname = "ubuntu-jammy-server-cloudimg-${cloudImage.system}";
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
