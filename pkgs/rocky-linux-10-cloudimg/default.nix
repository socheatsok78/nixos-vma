{
  pkgs,
  fetchurl,
  buildVMA,
  convertQcow2ToRaw,
  currentSystem ? pkgs.stdenvNoCC.hostPlatform.system,
  release ? "10.2",
  release_date ? "20260525",
  ...
}:
let
  toLinux = builtins.replaceStrings [ "darwin" ] [ "linux" ];
  targetSystem = toLinux currentSystem;
  cloudImage =
    {
      x86_64-linux = {
        system = "x86_64";
        diskImage = fetchurl {
          url = "https://dl.rockylinux.org/pub/rocky/${release}/images/x86_64/Rocky-10-GenericCloud-Base-${release}-${release_date}.0.x86_64.qcow2";
          hash = "sha256-n8np/xaIi7aKw5sDkuJcnJJoTVDIXxzOarVJNju8S0g=";
        };
      };
      aarch64-linux = {
        system = "aarch64";
        diskImage = fetchurl {
          url = "https://dl.rockylinux.org/pub/rocky/${release}/images/aarch64/Rocky-10-GenericCloud-Base-${release}-${release_date}.0.aarch64.qcow2";
          hash = "sha256-RXyDdeGUlvQ6JcSmFp+hEjdTbFPO9vhaIOo8WnUaoPU=";
        };
      };
    }
    .${targetSystem};
in
buildVMA rec {
  pname = "rocky-linux-10-cloudimg-${cloudImage.system}";
  version = "${release}.${release_date}";
  diskImage = convertQcow2ToRaw {
    name = pname;
    diskImage = cloudImage.diskImage;
  };
  busType = "scsi0";
  qemuConf = {
    cpu = "host";
    scsihw = "virtio-scsi-pci";
  };
}
