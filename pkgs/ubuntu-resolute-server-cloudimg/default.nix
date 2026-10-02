{
  pkgs,
  fetchurl,
  buildVMA,
  convertQcow2ToRaw,
  currentSystem ? pkgs.stdenvNoCC.hostPlatform.system,
  release ? "26.04",
  release_date ? "20261108",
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
          url = "https://cloud-images.ubuntu.com/resolute/${release_date}/resolute-server-cloudimg-amd64.img";
          hash = "sha256-e5BZP1UytJt+P+PSdD8NHw2CLlsHzrzY4AwN+Aaeyrk=";
        };
      };
      aarch64-linux = {
        system = "arm64";
        diskImage = fetchurl {
          url = "https://cloud-images.ubuntu.com/resolute/${release_date}/resolute-server-cloudimg-arm64.img";
          hash = "sha256-zzuEcrhOfeN83C0umpv4Kz7fCrlxE6FCLv8EjyZoji8=";
        };
      };
    }
    .${targetSystem};
in
buildVMA rec {
  pname = "ubuntu-resolute-server-cloudimg-${cloudImage.system}";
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
