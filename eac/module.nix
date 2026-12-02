{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.cachyos-eac;
  eac = pkgs.cachyosKernels;

  # The kernel command line Easy Anti-Cheat Linux v2 checks the measured cmdline
  # for. Taken from the CachyOS EAC PKGBUILD and the CachyOS wiki; amd_iommu=on
  # is added because IOMMU has to be enabled on AMD as well, not only on Intel.
  eacKernelParams = [
    "lockdown=integrity"
    "lsm=landlock,lockdown,yama,integrity,bpf"
    "iommu.passthrough=0"
    "intel_iommu=on"
    "amd_iommu=on"
    "module.sig_enforce=1"
    "sysctl.kernel.kexec_load_disabled=1"
  ];
in
{
  options.cachyos-eac = {
    enable = lib.mkEnableOption ''
      a separate NixOS boot entry running the prebuilt, CachyOS-signed
      linux-cachyos-eac kernel for games protected by Easy Anti-Cheat Linux v2
    '';

    specialisationName = lib.mkOption {
      type = lib.types.str;
      default = "eac";
      description = ''
        Name of the NixOS specialisation that carries the EAC kernel. The install
        script reads its kernel and initrd from
        /run/current-system/specialisation/<name>.
      '';
    };

    extraKernelParams = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "amdgpu.ppfeaturemask=0xffffffff" ];
      description = "Extra kernel parameters appended to the EAC boot entry.";
    };
  };

  config = lib.mkIf cfg.enable {
    specialisation.${cfg.specialisationName}.configuration = {
      # Prebuilt, CachyOS-signed kernel plus the NixOS initrd generated from its
      # own (signed) module tree. Nothing is rebuilt or re-signed here.
      boot.kernelPackages = lib.mkForce eac.linuxPackages-cachyos-eac;
      boot.kernelPatches = lib.mkForce [ ];

      # mkAfter so the EAC parameters come last; the kernel only honours the last
      # lsm= on the command line, and EAC checks these are present.
      boot.kernelParams = lib.mkAfter (eacKernelParams ++ cfg.extraKernelParams);

      # Defence in depth: the measured cmdline option above is what EAC reads,
      # this sysctl keeps kexec disabled for the running system too.
      boot.kernel.sysctl."kernel.kexec_load_disabled" = 1;

      # Out-of-tree modules cannot be built against a prebuilt kernel and would
      # not carry CachyOS' signature, so the EAC entry runs without them. The
      # normal generation keeps building and loading them as before.
      boot.extraModulePackages = lib.mkForce [ ];

      assertions = [
        {
          assertion = !(config.boot.supportedFilesystems.zfs or false);
          message = ''
            cachyos-eac: ZFS is not usable with the EAC kernel. The EAC kernel only
            loads modules signed at build time, so ZFS would have to come from the
            prebuilt linux-cachyos-eac-zfs package, which this flake does not wire
            up. Disable ZFS or do not enable cachyos-eac.
          '';
        }
      ];
    };

    warnings =
      [
        ''
          cachyos-eac: the EAC kernel also shows up as a normal NixOS boot entry
          (specialisation "${cfg.specialisationName}"). Booting it from your ordinary
          bootloader does NOT pass Easy Anti-Cheat, because that boot chain is not
          verified by the CachyOS-signed systemd-boot. Use cachyos-eac-install /
          cachyos-eac-boot-once instead.
        ''
      ]
      ++ lib.optional (config.boot.extraModulePackages != [ ]) ''
        cachyos-eac: boot.extraModulePackages are dropped from the EAC boot entry,
        because the EAC kernel only loads modules signed with it. Your normal
        generation still loads them. Modules listed in boot.kernelModules that come
        from those packages will fail to load in the EAC entry.
      '';

    environment.systemPackages = with eac; [
      cachyos-eac-install
      cachyos-eac-boot-once
      cachyos-eac-verify
      cachyos-eac-enroll-db
    ];
  };
}
