{
  callPackage,
  lib,
  pkgs,
  ...
}:
let
  sources = lib.importJSON ./version.json;

  # Imported directly rather than through callPackage: callPackage wraps the
  # result in its own `override`, which would shadow the kernel's passthru
  # override that NixOS' boot.kernelPackages relies on.
  kernel = import ./kernel.nix {
    inherit lib sources;
    inherit (pkgs)
      stdenvNoCC
      fetchurl
      zstd
      kmod
      ;
  };
  packages = callPackage ./packages.nix { inherit sources; };
  scripts = callPackage ./scripts.nix { inherit packages sources; };
in
{
  # The prebuilt, CachyOS-signed kernel. Not built from source on purpose.
  linux-cachyos-eac = kernel;

  # Shaped like the other linuxPackages-* entries, but without out-of-tree
  # modules: they cannot be built against this kernel and would not be signed.
  # `extend`, `kernelAtLeast`, `kernelOlder` and `stdenv` are what NixOS itself
  # reads from boot.kernelPackages.
  linuxPackages-cachyos-eac = lib.makeExtensible (self: {
    inherit kernel;
    inherit (pkgs) stdenv;
    kernelAtLeast = lib.versionAtLeast kernel.version;
    kernelOlder = lib.versionOlder kernel.version;
  });

  inherit (packages) systemd-boot-cachyos-signed cachyos-eac-signing-key;

  inherit (scripts)
    cachyos-eac-install
    cachyos-eac-boot-once
    cachyos-eac-verify
    cachyos-eac-enroll-db
    ;
}
