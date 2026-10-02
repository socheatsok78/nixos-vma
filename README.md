## About
A collections of NixOS VMA for Proxmox

## How to use

You do not need to manually clone this repository. Simply use `nix flake` commands to access it, for example:

```sh
nix flake show github:socheatsok78/nixos-vma
```

To build an image, you can use the `nix build` command with the appropriate package attribute. For example:

```sh
nix build github:socheatsok78/nixos-vma#rocky-linux-10-cloudimg
```

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
    