{
  pkgs,
  runCommand,
}:
{
  name,
  diskImage,
}:
let
  qcow2raw = runCommand "qcow2raw" { } ''
    mkdir -p "$out"
    ${pkgs.qemu_kvm}/bin/qemu-img convert -f qcow2 -O raw ${diskImage} "$out/${name}.raw"
  '';
in
"${qcow2raw}/${name}.raw"
