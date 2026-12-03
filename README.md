# ⚠️ AI SLOP, AND NOW OUTDATED. DO NOT USE, USE [UPSTREAM](https://github.com/xddxdd/nix-cachyos-kernel) FOR KERNEL ⚠️

That being said, some of the instructions for extracting EAC bits are *likely* still likely valid. If it can be done I might make a seperate project for EAC bits outside of the kernel with more human oversight on the code, that said no promise :-D

---

# Nix packages for CachyOS Kernel

This repo contains Linux kernels with both [CachyOS patches](https://github.com/CachyOS/kernel-patches) and [CachyOS tunings](https://github.com/CachyOS/linux-cachyos), as well as [CachyOS-patched ZFS module](https://github.com/CachyOS/zfs).

## Which kernel versions are provided?

This repo provides the following kernel variants, consistent with the [upstream definitions](https://github.com/CachyOS/linux-cachyos?tab=readme-ov-file#kernel-variants--schedulers):

```bash
└───packages
    └───x86_64-linux
        # Latest kernel, provides all LTO/CPU arch variants
        ├───linux-cachyos-latest
        ├───linux-cachyos-latest-x86_64-v2
        ├───linux-cachyos-latest-x86_64-v3
        ├───linux-cachyos-latest-x86_64-v4
        ├───linux-cachyos-latest-zen4
        ├───linux-cachyos-latest-lto
        ├───linux-cachyos-latest-lto-x86_64-v2
        ├───linux-cachyos-latest-lto-x86_64-v3
        ├───linux-cachyos-latest-lto-x86_64-v4
        ├───linux-cachyos-latest-lto-zen4
        # LTS kernel, provides all LTO/CPU arch variants
        ├───linux-cachyos-lts
        ├───linux-cachyos-lts-x86_64-v2
        ├───linux-cachyos-lts-x86_64-v3
        ├───linux-cachyos-lts-x86_64-v4
        ├───linux-cachyos-lts-zen4
        ├───linux-cachyos-lts-lto
        ├───linux-cachyos-lts-lto-x86_64-v2
        ├───linux-cachyos-lts-lto-x86_64-v3
        ├───linux-cachyos-lts-lto-x86_64-v4
        ├───linux-cachyos-lts-lto-zen4
        # Latest kernel with BORE scheduler, all LTO/CPU arch variants
        ├───linux-cachyos-bore
        ├───linux-cachyos-bore-x86_64-v2
        ├───linux-cachyos-bore-x86_64-v3
        ├───linux-cachyos-bore-x86_64-v4
        ├───linux-cachyos-bore-zen4
        ├───linux-cachyos-bore-lto
        ├───linux-cachyos-bore-lto-x86_64-v2
        ├───linux-cachyos-bore-lto-x86_64-v3
        ├───linux-cachyos-bore-lto-x86_64-v4
        ├───linux-cachyos-bore-lto-zen4
        # Additional CachyOS kernel variants
        ├───linux-cachyos-bmq
        ├───linux-cachyos-bmq-lto (no binary cache)
        ├───linux-cachyos-deckify
        ├───linux-cachyos-deckify-lto (no binary cache)
        ├───linux-cachyos-eac (prebuilt, CachyOS-signed; see Easy Anti-Cheat)
        ├───linux-cachyos-eevdf
        ├───linux-cachyos-eevdf-lto (no binary cache)
        ├───linux-cachyos-hardened
        ├───linux-cachyos-hardened-lto (no binary cache)
        ├───linux-cachyos-rc
        ├───linux-cachyos-rc-lto (no binary cache)
        ├───linux-cachyos-rt-bore
        ├───linux-cachyos-rt-bore-lto (no binary cache)
        ├───linux-cachyos-server
        ├───linux-cachyos-server-lto (no binary cache)
        # ZFS module matching CachyOS kernels
        ├───zfs-cachyos
        ├───zfs-cachyos-lto
        ├───zfs-cachyos-lts
        ├───zfs-cachyos-lts-lto
        ├───zfs-cachyos-hardened
        ├───zfs-cachyos-hardened-lto (no binary cache)
        ├───zfs-cachyos-rc
        └───zfs-cachyos-rc-lto (no binary cache)
```

The kernel versions are automatically kept in sync with upstream CachyOS releases via a daily GitHub Action (see [update.py](update.py)), so once CachyOS updates their kernels, this repo will automatically catch up.

Use `nix flake show github:xddxdd/nix-cachyos-kernel/release` to see the current effective versions.

The kernels ending in `-lto` have Clang+ThinLTO enabled.

For each linux kernel entry under `packages`, we have a corresponding `linuxPackages` entry under `legacyPackages` for easier use in your NixOS configuration, e.g.:

- `linux-cachyos-latest` -> `inputs.nix-cachyos-kernel.legacyPackages.x86_64-linux.linuxPackages-cachyos-latest`
- `linux-cachyos-lts-lto` -> `inputs.nix-cachyos-kernel.legacyPackages.x86_64-linux.linuxPackages-cachyos-lts-lto`

## Easy Anti-Cheat: `linux-cachyos-eac`

This adds a separate boot entry that runs the **prebuilt kernel CachyOS signs for
Easy Anti-Cheat Linux v2**, so games that require EAC v2 (Fortnite on Linux, beta
since 2026-12-02) can start. Your normal kernel, bootloader, Secure Boot keys and
generations are untouched; you only pick the EAC entry when you play.

> **Status: working end to end, on one machine (2026-12-02).** The CachyOS-signed
> entry booted with Secure Boot and TPM 2.0, passed every EAC v2 check, the
> anti-cheat service ran, and Fortnite reached the lobby on
> 7.3.5-2-cachyos-eac. Epic accepted the CachyOS EAC CA. Two caveats: it is a
> single data point, and the anti-cheat service step below is mandatory — without
> it the first launch stops with error 13 no matter how good the boot chain is.

### Why binary repackaging, not a source build

EAC Linux v2 only starts a protected game when the kernel and every module were
signed with a key on Epic's well-known list, and the boot chain was verified
against the Secure Boot `db` and measured into the TPM. A kernel built by this
flake would be signed with *your* key: the firmware would accept it (it is in
your `db`), EAC would not. That is the same dead end as a Lanzaboote or
self-signed setup, and it is why `mkCachyKernel` is the wrong tool here.

So `linux-cachyos-eac` is a binary repackaging of the Arch package
`linux-cachyos-eac` from the CachyOS repository. The package is unpacked
verbatim: the `bzImage` and all 6,594 modules keep the signatures CachyOS applied
at build time. The derivation only adds `depmod` metadata (`modules.dep` and
friends), which the Arch package leaves to pacman, and presents the tree in the
shape NixOS expects (`$out/bzImage`, `$out/lib/modules/7.3.5-2-cachyos-eac/`).
Nothing rebuilds, strips, patches or re-signs a signed file.

There is deliberately **no** source-built `linux-cachyos-eac-unsigned`. A
source-built variant would almost certainly not pass EAC, and offering one under
a similar name invites booting the wrong thing.

What was checked here:

```bash
# kernel image, as shipped and after the Nix build
sbverify --cert cachyos-eac-ca.crt bzImage        # Signature verification OK
#   issuer: /CN=CachyOS EAC CA/O=CachyOS
#   signer: /CN=CachyOS EAC Signing 2026 A/O=CachyOS
# CachyOS-signed systemd-boot
sbverify --cert cachyos-eac-ca.crt systemd-bootx64.efi.signed   # OK
# CA fingerprint (SHA256)
#   2D:EC:B6:43:0E:3A:D1:22:1A:4E:6F:D3:20:00:29:7F:13:BE:51:DC:76:AB:76:F4:1F:26:FE:44:C5:E8:36:AD
```

The modules are signed with the kernel build key that the kernel itself carries
(`CONFIG_MODULE_SIG_KEY="certs/signing_key.pem"`), not with the Secure Boot CA,
so they cannot be checked with `sbverify`. The kernel enforces them at load time
because `CONFIG_MODULE_SIG_FORCE=y` is compiled in and
`module.sig_enforce=1` is on the command line.

### What the EAC kernel changes

`linux-cachyos-eac/config` in the CachyOS repo is **byte-identical** to
`linux-cachyos/config`; the EAC changes are applied by `scripts/config` in the
`linux-cachyos-eac` PKGBUILD. The table below is the result, read out of the
shipped kernel with `scripts/extract-ikconfig` (7.3.5-2):

| Option | normal CachyOS | EAC | Effect |
| --- | --- | --- | --- |
| `SECURITY_LOCKDOWN_LSM_EARLY` | n | **y** | lockdown armed before early params |
| `LOCK_DOWN_KERNEL_FORCE_NONE` | y | **n** | |
| `LOCK_DOWN_KERNEL_FORCE_INTEGRITY` | n | **y** | lockdown defaults to integrity |
| `MODULE_SIG_FORCE` | n | **y** | only signed modules load |
| `INTEGRITY_MACHINE_KEYRING` | y | **n** | MOKs cannot sign modules |
| `SECONDARY_TRUSTED_KEYRING_SIGNED_BY_BUILTIN` | n | **y** | only built-in keys are trusted |
| `HIBERNATION` | y | **n** | lockdown forbids it anyway |
| `ACPI_TABLE_UPGRADE` | y | **n** | initramfs ACPI tables are unsigned |
| `INTEL_IOMMU_DEFAULT_ON` | n | **y** | IOMMU on by default |
| `PCI_ACS_OVERRIDE` | y | **n** | no splitting of IOMMU groups |
| `EFI_SBAT_FILE` | unset | **sbat.csv** | SBAT section for shim revocation |

Unchanged but relevant: `IOMMU_DEFAULT_PASSTHROUGH` is already off, `AMD_IOMMU=y`,
`BPF_LSM=y` and `CONFIG_LSM="landlock,lockdown,yama,integrity,bpf"` already
include `bpf`, module signing is already SHA-512 with ECDSA. `KEXEC` and
`KEXEC_FILE` stay compiled in; EAC only requires kexec to be **disabled at boot**,
which the command line and sysctl do.

### How the boot entry is built

The kernel alone is not enough: EAC also requires the boot manager to be signed
by a trusted key and to measure what it loads into the TPM.

So this uses the second of the two options: a **separate firmware entry** that
runs the CachyOS-signed systemd-boot, with its own loader entry. A virtual
`boot.kernelPackages` (the first option) cannot work here: NixOS would either sign
the kernel with your own key (Lanzaboote) or boot it through a boot manager signed
with your own key.

Your own key is not the problem. Epic scopes the requirement to "the keys used to
verify the boot chain and kernel modules for the boot session where a protected
game runs", and its FAQ says explicitly that you may enrol your own keys for other
boot options — they belong in `db`, not in MOKs, because every enrolled MOK must
be well-known. So sign your normal bootloader and kernels with your own key; the
EAC session just has to be verified by the CachyOS EAC CA instead. The kernel is
not rebuilt, so its signature survives; NixOS still generates the initrd, because
its stage-1 has to load modules from the *same* kernel version.

```
ESP/
├── EFI/cachyos-eac/
│   ├── systemd-bootx64.efi   CachyOS-signed systemd-boot (own firmware entry)
│   ├── vmlinuz               CachyOS-signed EAC kernel, copied unmodified
│   └── initrd                initrd NixOS built from the EAC module tree
└── loader/entries/cachyos-eac.conf
```

`loader.conf` is only written when the ESP has none, because it is shared with any
other systemd-boot on the same partition. If you already use systemd-boot or
Lanzaboote, the EAC screen follows your existing default; select **CachyOS (EAC)**
in the menu, or re-run the installer with `--write-loader-conf` knowing that it
changes the default for *every* systemd-boot on that ESP. If `loader.conf` sets
`timeout 0` there is no menu and the default entry boots immediately — hold
**Space** while the CachyOS screen starts to show the menu anyway.

### Enable it

```nix
{
  inputs = {
    nix-cachyos-kernel.url = "github:nonetrix/nix-cachyos-kernel-eac";
  };

  outputs = { nixpkgs, nix-cachyos-kernel, ... }: {
    nixosConfigurations.machine = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        nix-cachyos-kernel.nixosModules.cachyos-eac
        {
          nixpkgs.overlays = [ nix-cachyos-kernel.overlays.pinned ];

          cachyos-eac.enable = true;

          # optional: extra parameters for the EAC entry only
          # cachyos-eac.extraKernelParams = [ "amdgpu.ppfeaturemask=0xffffffff" ];
        }
      ];
    };
  };
}
```

`nixos-rebuild switch` then builds a specialisation named `eac` with
`boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-eac` and this
command line appended (`mkAfter`, so it wins over any other `lsm=`):

```
lockdown=integrity lsm=landlock,lockdown,yama,integrity,bpf iommu.passthrough=0
intel_iommu=on amd_iommu=on module.sig_enforce=1 sysctl.kernel.kexec_load_disabled=1
```

`kernel.kexec_load_disabled=1` is also set through `boot.kernel.sysctl` for the
running system. There is no separate NixOS option for it; the measured command
line parameter is what EAC reads.

The specialisation appears as a normal boot entry too. **Do not boot it from your
ordinary bootloader**: that boot chain is not the CachyOS-signed one and EAC will
reject it.

### One-time Secure Boot and systemd-boot setup

Manual on purpose: nothing here touches firmware, keys, the boot order or the ESP
on its own, and every command is meant to be read first. The end state is your own
key in `db` signing your normal boot chain, the CachyOS EAC CA in `db` verifying
the EAC chain, and the EAC entry in `EFI/cachyos-eac` with its own firmware entry.

**0. Know what can break.** Changing Secure Boot keys changes what the TPM
measures. BitLocker on a dual boot can ask for its recovery key, and a TPM-bound
LUKS volume for its passphrase. Make sure you can disable Secure Boot in the
firmware before you start.

**1. Put the firmware into Setup Mode.** With Secure Boot **disabled**, clear the
Secure Boot keys (ASUS: Advanced → Boot → Secure Boot → Key Management → delete
the keys). Then check:

```bash
sudo nix run nixpkgs#sbctl -- status   # Setup Mode: Enabled, Secure Boot: Disabled
```

This removes the vendor keys. They are re-added in the next step, so do not stop
here.

**2. Create your key and enrol it together with the CachyOS EAC CA.**

From a checkout of this flake:

```bash
sudo nix run nixpkgs#sbctl -- create-keys
CA=$(nix build --no-link --print-out-paths .#cachyos-eac-signing-key)
sudo install -Dm644 "$CA/usr/share/cachyos-eac/cachyos-eac-ca.der" \
  /var/lib/sbctl/keys/custom/db/cachyos-eac-ca.der
sudo nix run nixpkgs#sbctl -- enroll-keys --microsoft --custom
sudo nix run nixpkgs#sbctl -- list-enrolled-keys
```

`db` must list `Database Key`, Microsoft's certificates and `CachyOS EAC CA`. On
ASUS and Gigabyte boards do **not** add `--firmware-builtin`: it can create
duplicate entries and the board then stops with a Secure Boot violation. If that
already happened, clear the keys to get back to Setup Mode and enrol again with
the command above.

If you already use Secure Boot with your own sbctl keys, skip Setup Mode and use
the append path instead: `cachyos-eac-enroll-db` to review,
`cachyos-eac-enroll-db --execute` to run it. That keeps your existing keys and
only adds the CachyOS EAC CA (`--append --partial db`). Do not run it twice:
sbctl does not deduplicate and firmware key storage is small.

**3. Sign your normal boot chain.** Still with Secure Boot off:

```bash
sudo nix shell nixpkgs#sbctl -c bash -c '
  sbctl sign -s /boot/EFI/systemd/systemd-bootx64.efi
  sbctl sign -s /boot/EFI/BOOT/BOOTX64.EFI
  for f in /boot/EFI/nixos/*.efi; do sbctl sign -s "$f"; done
  sbctl verify
'
```

Every file must show a tick. Both the boot manager and the kernel images need it:
the firmware checks the boot manager, and the boot manager asks the firmware to
load the kernel, which is verified the same way. The `-initrd.efi` files will
report `unrecognized PE machine` — they are initrds, not EFI executables, and
firmware never verifies them.

**4. Enable Secure Boot** in the firmware and boot your normal entry. Confirm with
`bootctl status | grep -i 'secure boot'`. If the board refuses to boot, disable
Secure Boot again and check `sbctl verify`.

**5. Install the EAC entry and boot it.**

```bash
sudo cachyos-eac-install --dry-run   # review
sudo cachyos-eac-install
cachyos-eac-boot-once                # or pick "CachyOS EAC" in the firmware menu
```

The installer copies the CachyOS-signed systemd-boot, the CachyOS-signed kernel
and the NixOS-built initrd to `EFI/cachyos-eac/`, verifies all signatures *after*
copying, writes `loader/entries/cachyos-eac.conf`, and creates the "CachyOS EAC"
firmware entry with `efibootmgr --create-only` (boot order unchanged). It never
runs `sbctl sign`; if `sbctl list-files` already tracks those paths, remove them
with `sbctl remove-file <path>` and re-run the installer.

When the CachyOS screen starts, hold **Space** to force the menu and pick
**CachyOS (EAC)**. The next reboot after the session goes back to your normal
default entry.

**6. Verify from inside the EAC boot.**

```bash
sudo cachyos-eac-verify   # all checks must pass
```

**After every rebuild.** `nixos-rebuild switch` and `boot` rewrite the kernel and
bootloader copies under `/boot`, which drops your signature. Re-run step 3 before
rebooting, or the firmware refuses to boot with Secure Boot on. Selecting an older
generation or disabling Secure Boot gets the machine back.

### Verify after booting the EAC entry

```bash
sudo cachyos-eac-verify
```

Run it with `sudo`. As a normal user the bootloader check cannot read `/boot`
(`drwx------`), so it reports `systemd-boot signature missing or not
CachyOS-signed` even on a working chain, and the sbctl tracking check cannot see
anything and reports a false `OK`.

It checks, and prints `[ OK ]`/`[FAIL]` for each:

- `mokutil --sb-state` reports Secure Boot enabled;
- a TPM 2.0 is present (`/sys/class/tpm/tpm0`);
- `/sys/kernel/security/lockdown` shows `[integrity]`;
- `/sys/kernel/security/lsm` contains `bpf`;
- `/sys/module/module/parameters/sig_enforce` is `Y`;
- `/proc/sys/kernel/kexec_load_disabled` is `1`;
- `/proc/cmdline` contains `lockdown=integrity module.sig_enforce=1 iommu.passthrough=0`;
- `uname -r` is `7.3.5-2-cachyos-eac`;
- the kernel and the ESP's systemd-boot verify against the CachyOS EAC CA;
- the CachyOS EAC CA is enrolled and no CachyOS-signed file is tracked by sbctl;
- `/sys/kernel/iommu_groups` is populated.

`eac-status` from `cachyos-settings` is not packaged for NixOS; this script is the
closest equivalent, not the real thing.

### Before the first launch: the anti-cheat service

Booting the EAC entry is not the last step. On the first protected launch Epic
asks systemd to install an anti-cheat service, and on NixOS that step fails before
the game starts:

```
Easy Anti-Cheat service installation failed with 13.
```

`~/.cache/com.epicgames.easyanticheat/service.log` says why:

```
[Info] The service is not installed.
[Info] no_new_privs is set, probably by Proton's seccomp filter. Rerunning via systemd-run --user.
[Err!] systemd-run exited with code 127.
[Err!] Operation failed with 13.
```

127 is "cannot execute". The helper Epic runs is an FHS binary linked against
`libsystemd.so.0`, and NixOS has no `/usr/lib/libsystemd.so.0`, so the process the
user manager starts cannot even load its libraries. Nothing about Secure Boot,
the kernel or the signature is involved at this point: EAC has already accepted
the boot chain and got as far as installing its service.

#### What the service actually is

Epic's setup binary doubles as the service. On a writable distro it installs:

| Path | Purpose |
| --- | --- |
| `/usr/local/bin/easyanticheat_eos` | the service binary |
| `/usr/lib/systemd/system/easyanticheat_eos.socket` | `ListenSequentialPacket=@easyanticheat_eos` (abstract socket) |
| `/usr/lib/systemd/system/easyanticheat_eos.service` | `ExecStart=/usr/local/bin/easyanticheat_eos`, `Type=notify`, `NotifyAccess=main`, `NonBlocking=yes`, `TimeoutStartSec=10`, `Environment=EAC_MODE_SERVICE=1`, `Requires=` the socket, `StartLimitIntervalSec=10`, `StartLimitBurst=20` |
| `/var/lib/easyanticheat_eos/authorizedusers/<uid>` | one empty marker file per authorized user |

It is socket-activated: the game connects to the abstract socket, systemd starts
the service, and it stops when the game exits. NixOS' systemd does search
`/usr/lib/systemd/system` (check `systemctl show -p UnitPath`), which is why a
native unit pair is enough to satisfy it.

The one setting you cannot guess from the socket name is
`Environment=EAC_MODE_SERVICE=1`. Without it the binary treats a no-argument run
as a mistyped setup command: it prints its whole usage text and exits 1, systemd
reports the unit as failed, the socket hits its trigger limit, and the game still
will not start. With it, the first line of the journal is
`[EAC] [Service] [Info] Running service, version 0.1.7.`

#### Get the helper yourself

Epic does not ship the Linux helper as a separate download, and it must not be
committed here, so copy your own out of a launch attempt. The game writes it to
`/tmp/EasyAntiCheat_EOS_Setup.XXXXXX/` and deletes it seconds later, so watch for
it while launching Fortnite once:

```bash
mkdir -p ~/eac-setup
( while :; do cp -a /tmp/EasyAntiCheat_EOS_Setup.* ~/eac-setup/ 2>/dev/null; done ) &
# launch Fortnite, wait for the error dialog, then Ctrl-C or:
pkill -f 'cp -a /tmp/EasyAntiCheat'
ls ~/eac-setup/*/EasyAntiCheat_EOS_Setup   # ~3.8 MB ELF, version 0.1.7
```

Sanity check that you got a working copy:

```bash
ldd ~/eac-setup/*/EasyAntiCheat_EOS_Setup | grep -E 'libsystemd|not found'
# expected: libsystemd.so.0 => not found   <- this is the NixOS problem
```

#### Patch your configuration

`patches/easyanticheat-eos.patch` adds one file, `lib/easyanticheat-eos.nix`,
which packages that binary against the store's systemd and declares the socket,
the service and the tmpfiles entries. It applies to any NixOS config tree:

```bash
git apply /path/to/nix-cachyos-kernel-eac/patches/easyanticheat-eos.patch
```

Then wire it up. Put the binary outside the repository and point a non-flake
path input at its directory, so the flake stays pure without committing Epic's
binary:

```nix
# flake.nix, in inputs
    eacSetup = {
      url = "path:/home/YOU/eac-setup";
      flake = false;
    };
```

```bash
nix flake lock            # adds the eacSetup input
```

If you replace the captured binary later (EAC ships a new version with a game
update), `nix flake update eacSetup` picks up the new copy.

Import the module in the same aspect or module that enables `cachyos-eac`, and
hand it both the package set and the binary:

```nix
    imports = [
      inputs.nix-cachyos-kernel.nixosModules.cachyos-eac
      (import ./lib/easyanticheat-eos.nix {
        pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
        src = inputs.eacSetup + "/EasyAntiCheat_EOS_Setup";
      })
    ];
```

The `authorizedusers/1000` entry in the patch assumes your UID is 1000; change it
if it is not. Rebuild, re-sign `/boot` if Secure Boot is on, and launch the game
again from the EAC entry. Verify with:

```bash
systemctl status easyanticheat_eos.socket --no-pager
cat ~/.cache/com.epicgames.easyanticheat/service.log
```

`programs.nix-ld.enable = true` is **required**, not a fallback. It is what makes
the helper resolve `libsystemd.so.0` when EAC re-runs it through the user systemd
manager and when the installed service runs as root. Without it that re-run dies
with 127 before it can do anything. Put it next to the import:

```nix
    programs.nix-ld.enable = true;
```

#### What the first launch looks like

With the units in place, the first protected launch still shows a **polkit
password prompt**: EAC finds the service but has not recorded it yet, so it
re-runs `install prod-fn` through `pkexec` as root. Let it run once. You do not
need EAC to rewrite its binary or units — it records the product id, writes
`authorizedusers/<uid>` and starts the socket:

```
[Info] Root privileges required. Running install with pkexec.
[Info] Authorizing user 1000.
[Info] Wrote file '/var/lib/easyanticheat_eos/authorizedusers/1000'.
[Info] Running systemctl start easyanticheat_eos.socket.
[Info] Operation succeeded.
```

From then on the game connects to `@easyanticheat_eos` and the service logs:

```
[EAC] [Service] [Info] Running service, version 0.1.7.
[EAC] [Service] [Info] ProductId prod-fn is already recorded.
```

Confirmed on NixOS 2026-12-02: the game reached the lobby with
`easyanticheat_eos.service` `active (running)`.

#### If the service does not start

- Check `systemctl status easyanticheat_eos.service`; you want `active (running)`.
- If it printed the setup usage and exited 1, `EAC_MODE_SERVICE=1` is missing —
  that single variable is the difference between the two modes.
- A failed start leaves the socket in `trigger-limit-hit`. Clear it before trying
  again: `sudo systemctl reset-failed easyanticheat_eos.socket easyanticheat_eos.service && sudo systemctl restart easyanticheat_eos.socket`.
- After a `switch` that changes the module or its package, restart the socket the
  same way; otherwise the running service keeps using the old binary.

### The actual acceptance test, and what errors mean

Have you done **Before the first launch: the anti-cheat service** above? Do it
first. On a stock NixOS the launch gets past every requirement check and then dies
with `Easy Anti-Cheat service installation failed with 13`, because Epic's
installer cannot run from inside Proton. That is a NixOS packaging problem, not a
reason to go back and re-check the boot chain.

Launch Fortnite from the Epic Games Launcher (Proton beta). EAC v2 installs and
starts its systemd service only while the game runs; there is no anti-cheat
kernel module. Success means the game reaches the menu.

| What you see | Likely missing requirement |
| --- | --- |
| Firmware refuses to boot with a Secure Boot violation | CachyOS EAC CA not in `db`, or sbctl re-signed the bootloader/kernel (it now has two signatures) |
| Boots, but the game says the system is not supported | wrong entry: the EAC options are missing from the measured command line. Check `cat /proc/cmdline`, then boot via `cachyos-eac-boot-once` |
| Kernel panic, root filesystem cannot be mounted | the EAC kernel was booted with an initrd built for another kernel; reinstall with `cachyos-eac-install` |
| `dmesg` shows `module verification failed: signature and/or required key missing` | an unsigned or DKMS module; the EAC kernel only loads its own signed modules |
| Game starts, EAC complains about the environment | IOMMU off in firmware or `iommu.passthrough` not 0; check `cachyos-eac-verify` |
| `sbverify --list` shows two signatures | sbctl signed the CachyOS files; `sbctl remove-file` and reinstall |

### Known limitations

- **Epic's published key list does not name CachyOS.** The 2026-10-14 EAC v2 post
  lists Canonical, Fedora, Universal Blue, Debian, openSUSE, SUSE, Rocky,
  Microsoft and AlmaLinux. The 2026-12-02 Fortnite post says CachyOS was tested
  successfully, which implies the list has been extended, but no updated list
  naming CachyOS has been published. In practice Epic accepted the CachyOS EAC CA
  on 2026-12-02, since the game reached the lobby through this exact setup, but
  the list itself still does not name CachyOS and this could change at any update.
- **Verified on exactly one machine.** This flake wires up a NixOS initrd and
  boot chain around CachyOS' signed kernel; the kernel, modules and bootloader
  are CachyOS' own, the initrd is not. That combination booted and reached the
  Fortnite lobby on 2026-12-02 (AMD, systemd-boot, sbctl keys), which is one data
  point, not a promise for other hardware, firmware or future EAC builds.
- **The anti-cheat service is a separate manual step.** Epic's installer cannot
  run from inside Proton on NixOS (exit 127, reported as error 13); see *Before
  the first launch* above for the package and the patch that pre-install it. It
  does satisfy Epic's check — the client connects to the socket and the game
  runs — but expect one polkit prompt on the very first launch while EAC records
  the product id and authorises your user.
- **No out-of-tree modules.** DKMS does not work: modules must be signed at
  kernel build time. NVIDIA (`linux-cachyos-eac-nvidia-open`,
  `linux-cachyos-eac-nvidia-580xx`), ZFS (`linux-cachyos-eac-zfs`) and r8125
  exist as prebuilt CachyOS packages but are not wired up here. In-tree amdgpu is
  fine. `boot.extraModulePackages` are dropped from the EAC entry with a warning
  (the normal generation keeps them); ZFS is rejected outright, because a ZFS
  root could not boot without those modules.
- **`linux-cachyos-eac-headers` is not used**, per the CachyOS wiki.
- **The version is whatever CachyOS ships** (currently 7.3.5-2). Its module ABI
  only matches that exact kernel.
- **The NixOS specialisation entry is not EAC-valid**, only the CachyOS-signed
  systemd-boot entry is.
- **Shared ESP config.** The CachyOS systemd-boot reads the same
  `loader/loader.conf` and `loader/entries/` as any other systemd-boot on that
  ESP; the installer leaves an existing `loader.conf` alone.
- **ESP space**: the kernel plus initrd need roughly 45 MiB.
- **Secure Boot must be set up by you.** Enrolling keys changes TPM measurements;
  see step 0.

### Updating

`update.py` tracks the three binary packages (`linux-cachyos-eac`,
`systemd-boot-cachyos-signed`, `cachyos-eac-signing-key`) from the CachyOS mirror
and pins version plus hash in `eac/version.json`; the daily auto-update workflow
picks up new versions automatically. On failure it keeps the previous pins rather
than writing an unverified version. `eac/kernel-config` is the config extracted
from the shipped image and is only refreshed by hand; it is used for a handful of
NixOS defaults, not for building anything.

After an update, rebuild and reinstall the boot entry:

```bash
sudo nixos-rebuild switch --flake .#machine
sudo cachyos-eac-install
```

## How to use kernels

#### Flakes

Add the `release` branch of this repo to the inputs section of your `flake.nix`:

```nix
{
  inputs = {
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    # Do not override its nixpkgs input, otherwise there can be mismatch between patches and kernel version
  }
}
```

The `release` branch contains the latest kernel that has been built by my [Hydra CI](https://hydra.lantian.pub/jobset/lantian/nix-cachyos-kernel) and is present in binary cache.

> If you want the absolute latest version with or without binary cache, use the `master` branch (default branch) instead:
>
> ```nix
> {
>   inputs = {
>     nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel";
>   }
> }
> ```

Add the repo's overlay in your NixOS configuration, this will expose the packages in this flake as `pkgs.cachyosKernels.*`.

```nix
{
  outputs = { nix-cachyos-kernel, ... }: {
    nixosConfigurations.example = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        (
          { pkgs, ... }:
          {
            nixpkgs.overlays = [
              # Use the exact nixpkgs revision as defined in this repo to ensure binary cache hits.
              nix-cachyos-kernel.overlays.pinned

              # Alternatively, use nixpkgs from your environment, nixpkgs.config will apply.
              # Note: may not hit binary cache; kernel will need to be built locally.
              # nix-cachyos-kernel.overlays.default

              # Only use one of the two overlays!
            ];

            # ... your other configs
          }
        )
      ];
    };
  };
}
```

Then specify `pkgs.cachyosKernels.linuxPackages-cachyos-latest` (or other variants you'd like) in your `boot.kernelPackages` option.

> **`pinned` overlay is recommended** to ensure binary cache hits. The `pinned` overlay uses the exact nixpkgs revision defined in this flake, matching what was used to build the cached kernels. With the `default` overlay, a different nixpkgs revision may cause cache misses and trigger local kernel compilation even if a cached kernel is available.
>
> Use `pinned` if:
>
> - You want to ensure that you can fetch kernel from binary cache.
> - You want to make sure that the kernel can be built successfully.
>
> Use `default` if:
>
> - You want to avoid initializing multiple instances of nixpkgs.
> - You want to use latest kernel modules that are just merged/updated within nixpkgs.
> - You want to customize `nixpkgs.config` options.

#### Non-Flakes

This flake is usable in non-flakes nix configuration using npins and the following snippet:

Npins commands:
```bash
npins init
npins add github xddxdd nix-cachyos-kernel
```

```nix
let
  sources = import ./npins/default.nix;
  cachy-source = import sources.nix-cachyos-kernel;
  cachy-kernel =
    cachy-source.outputs.legacyPackages.x86_64-linux.linuxPackages-cachyos-bore-lto-x86_64-v3;
in
{
  boot.kernelPackages = cachy-kernel;
}
```

You may also fetch the flakes directly using fetchFromGitHub,
but note that you will have to manually update the revision and hash to update your kernel, which is tedious.


### Binary cache

The binary cache is automatically configured via [`nixConfig`](flake.nix:12-19) in this flake, so Nix will prompt you to accept it when you first use this repo.

I'm running a Hydra CI to build the kernels and push them to my Attic binary cache. You can see the build status here: <https://hydra.lantian.pub/jobset/lantian/nix-cachyos-kernel>

Due to build capacity limitations, LTO variants of the less used kernels (`bmq`, `deckify`, `eevdf`, `hardened`, `rc`, `rt-bore`, `server`) are not built.

If you prefer to manually configure the binary cache (or are not using flakes), add the following config:

```nix
{
  nix.settings.substituters = [ "https://cache.lantian.pub/lantian" ];
  nix.settings.trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
}
```

**Important:** As with all binary caches, after adding binary cache to your NixOS configuration, please apply your settings once before enabling CachyOS kernel, so that the binary cache settings can take effect.

#### Alternative binary cache

> Disclaimer: I cannot guarantee the security or availability of these binary caches not maintained by me.

[@bahrom04](https://github.com/bahrom04) is also providing CachyOS kernel builds mirrored from this repo. See [#89](https://github.com/xddxdd/nix-cachyos-kernel/issues/89) for details.

```nix
{
  nix.settings.substituters = [ "https://cache.xinux.uz" ];
  nix.settings.trusted-public-keys = [ "cache.xinux.uz:BXCrtqejFjWzWEB9YuGB7X2MV4ttBur1N8BkwQRdH+0=" ];
}
```

### Example configuration

```nix
{
  outputs = { nix-cachyos-kernel, ... }: {
    nixosConfigurations.example = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        (
          { pkgs, ... }:
          {
            nixpkgs.overlays = [ nix-cachyos-kernel.overlays.pinned ];
            boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;

            # Binary cache is auto-configured via nixConfig in flake.nix,
            # no additional binary cache config is needed.

            # ... your other configs
          }
        )
      ];
    };
  };
}
```

### Help! My kernel is failing to build!

In most cases, failing to build a kernel is caused by version mismatch between CachyOS patches and nixpkgs kernel version. (e.g. hardened 6.18 kernel as of 2025-12-12)

Common symptoms are:

- "File not found" error, which indicates that CachyOS patches for given kernel version/variant are unavailable.
- Failures/conflicts when applying patches, which indicates that CachyOS patches are for an older kernel version.

If this is the case, the build will be automatically fixed once versions are in sync again.

## How to use ZFS modules

> Note: CachyOS-patched ZFS module may fail to compile from time to time. Most compilation failures are caused by incompatibilities between kernel and ZFS. Please check [ZFS upstream issues](https://github.com/openzfs/zfs/issues) for any compatibility reports, and try switching between `zfs_2_3`, `zfs_unstable` and `zfs_cachyos`.

To use ZFS module with `linuxPackages-cachyos-*` provided by this flake, point `boot.zfs.package` to `config.boot.kernelPackages.zfs_cachyos`.

```nix
{
  outputs = { nix-cachyos-kernel, ... }: {
    nixosConfigurations.example = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        (
          { pkgs, ... }:
          {
            nixpkgs.overlays = [ nix-cachyos-kernel.overlays.pinned ];
            boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;

            # ZFS config
            boot.supportedFilesystems.zfs = true;
            boot.zfs.package = config.boot.kernelPackages.zfs_cachyos;

            # ... your other configs
          }
        )
      ];
    };
  };
}
```

If you want to construct your own `linuxPackages` attrset with `linuxKernel.packagesFor (path to your kernel)`, such as for customizing your kernel, you can directly reference the `zfs-cachyos` attribute in this flake's `packages` / `legacyPackages` output, or the `cachyosKernels` overlay:

```nix
{
  outputs = { nix-cachyos-kernel, ... }: {
    nixosConfigurations.example = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        (
          { pkgs, ... }:
          let
            kernel = pkgs.cachyosKernels.linux-cachyos-latest.override {
              # Your own customizations
            };
          in
          {
            nixpkgs.overlays = [ nix-cachyos-kernel.overlays.pinned ];
            boot.kernelPackages = (pkgs.linuxKernel.packagesFor kernel).extend (final: prev: {
              zfs_cachyos = pkgs.cachyosKernels.zfs-cachyos.override {
                inherit kernel;
              };
            });

            # ZFS config
            boot.supportedFilesystems.zfs = true;
            boot.zfs.package = config.boot.kernelPackages.zfs_cachyos;

            # ... your other configs
          }
        )
      ];
    };
  };
}
```

> If you are still running into issues, see [this comment](https://github.com/xddxdd/nix-cachyos-kernel/issues/67#issuecomment-4305704829) for a possible workaround.

### Help! My ZFS module is failing to build!

In most cases, failing to build ZFS module is caused by CachyOS not updating patches for the latest kernel version. The only option is to wait for CachyOS team to update the patches.

## How to customize CachyOS kernel

The kernels provided in this flake can be overridden to use your own kernel source. This is helpful if you want to use a kernel version not available in Nixpkgs, or customize CachyOS optimization settings in [kernel-cachyos/mkCachyKernel.nix](kernel-cachyos/mkCachyKernel.nix).

### Available Arguments

The following arguments can be passed to `mkCachyKernel`:

#### Required Arguments

- **`pname`**: Package name for the kernel
- **`version`**: Kernel version string
- **`src`**: Kernel source derivation
- **`cachyosConfigFile`**: CachyOS kernel config file to use as defconfig. See [CachyOS linux-cachyos repo](https://github.com/CachyOS/linux-cachyos) for available configs.
- **`cachyosPatchesSrc`**: Source of [CachyOS kernel-patches](https://github.com/CachyOS/kernel-patches), rooted at the directory for your kernel's major.minor version.

#### Optional Arguments

**Compiler & Optimization:**

- **`lto`**: Link-Time Optimization setting. Options: `"none"` (default), `"thin"`, or `"full"`. Non-`"none"` values use Clang.
- **`processorOpt`**: Processor optimization level. Options: `"x86_64-v1"` (default), `"x86_64-v2"`, `"x86_64-v3"`, `"x86_64-v4"`, `"zen4"`, or `"native"` (requires impure environment).
- **`autofdo`**: AutoFDO (Automatic Feedback-Directed Optimization) settings. Options:
  - `false` (default): Disable AutoFDO
  - `true`: Enable AutoFDO for profiling performance patterns only
  - `./path/to/autofdo/profile`: Enable AutoFDO with specified profile (requires `lto != "none"`)

> AutoFDO hasn't been fully tested. Please report issue if you encounter any.

**CachyOS Fine Tuning Settings:**

- **`cpusched`**: CPU scheduler. Options: `"eevdf"` (default), `"bore"`, `"bmq"`, `"rt"`, `"rt-bore"` or `null` to disable.
- **`kcfi`**: Enable Kernel Control Flow Integrity. Default: `false`.
- **`hzTicks`**: Timer frequency. Options: `"1000"` (default), `"100"`, `"250"`, `"300"`, `"500"`, `"600"`, `"750"`, or `null` to disable.
- **`performanceGovernor`**: Enable performance governor. Default: `false`.
- **`tickrate`**: Tick rate. Options: `"full"` (default), `"periodic"`, `"idle"`, or `null` to disable.
- **`preemptType`**: Preemption type. Options: `"full"` (default), `"lazy"`, `"voluntary"`, `"none"`, or `null` to disable.
- **`ccHarder`**: Enable harder compiler optimizations. Default: `true`.
- **`bbr3`**: Enable BBR3 TCP congestion control. Default: `false`.
- **`hugepage`**: Huge page settings. Options: `"always"` (default), `"madvise"`, or `null` to disable.

**CachyOS Additional Patch Settings:**

- **`hardened`**: Apply hardened security patches. Default: `false`.
- **`rt`**: Apply real-time patches. Default: `false`.
- **`acpiCall`**: Apply ACPI call patches. Default: `false`.
- **`handheld`**: Apply handheld-specific patches. Default: `false`.

**Patch Control:**

- **`prePatch`**: Shell commands to run before applying patches. Default: `""`.
- **`patches`**: List of additional patches to apply. Default: `[ ]`.
- **`postPatch`**: Shell commands to run after applying patches. Default: `""`.

**Module Settings:**

- **`autoModules`**: Build as many components as possible as kernel modules, including disabled ones. Default: `true`.
- **`zfsVariant`**: CachyOS kernel variant whose ZFS module is built into the corresponding `linuxPackages` entry (see `zfs-cachyos/version.json`). Default: `"latest"`.

**Other Options:**

Additional arguments are passed through to `buildLinux` from nixpkgs. See [nixpkgs/pkgs/os-specific/linux/kernel/generic.nix](https://github.com/NixOS/nixpkgs/blob/master/pkgs/os-specific/linux/kernel/generic.nix) for available options.

### Example Usage

```nix
{
  kernel = pkgs.cachyosKernels.linux-cachyos-latest.override {
    pname = "linux-cachyos-with-custom-source";
    version = "6.12.34";
    src = pkgs.fetchurl {
      # ...
    };

    # Customize CachyOS settings
    cpusched = "bore";
    lto = "thin";
    processorOpt = "x86_64-v3";
    hzTicks = "1000";
    bbr3 = true;
    hardened = false;

    # Additional args are available. See kernel-cachyos/mkCachyKernel.nix
  };

  # For non-LTO kernels
  kernelPackages = pkgs.linuxKernel.packagesFor kernel;


  # For LTO kernels, helpers.kernelModuleLLVMOverride fixes compilation for some
  # out-of-tree modules in nixpkgs.
  kernelPackagesWithLTOFix = let
    # helpers.nix provides a few utilities for building kernel with LTO.
    # I haven't figured out a clean way to expose it in flakes.
    helpers = pkgs.callPackage "${inputs.nix-cachyos-kernel.outPath}/helpers.nix" {};
  in helpers.kernelModuleLLVMOverride (pkgs.linuxKernel.packagesFor kernel);
}
```
