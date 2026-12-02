#!/usr/bin/env bash
#
# One-time Secure Boot setup: add the CachyOS EAC CA to the Secure Boot db.
#
# This changes firmware keys, so it only prints the plan unless --execute is
# given. Read the plan, make sure you have your recovery keys, then re-run with
# --execute.
#
# Warning: changing Secure Boot keys changes what the TPM measures. BitLocker on
# a Windows dual boot can ask for its recovery key, and a LUKS volume bound to
# the TPM will ask for its passphrase. Have those ready first.

execute=0

usage() {
  cat <<'EOF'
Usage: cachyos-eac-enroll-db [--execute]

Without --execute this only prints the commands it would run.
With --execute it installs the CachyOS EAC CA into sbctl's custom certificate
directory and appends it to the Secure Boot db (db only, everything already
enrolled is kept).

Run this only once. sbctl does not deduplicate entries and the firmware has
limited key storage.
EOF
}

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

while [ "$#" -gt 0 ]; do
  case "$1" in
    --execute) execute=1; shift ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; die "unknown option: $1" ;;
  esac
done

[ "$(id -u)" -eq 0 ] || die "must be run as root (or re-run with sudo)"

cat <<EOF
This will:

  1. install the CachyOS EAC CA certificate to
     /var/lib/sbctl/keys/custom/db/cachyos-eac-ca.der
  2. run:
     sbctl enroll-keys --append --partial db --custom --ignore-immutable

That appends the CachyOS EAC CA to the Secure Boot db while keeping your own
keys and Microsoft's. It does not enrol any other keys, does not touch dbx and
does not change the boot order.

Before you continue:
  - BitLocker: have the recovery key.
  - TPM-bound LUKS: have the passphrase.
  - Do not run this twice; sbctl adds the certificate again every time.

EOF

if command -v sbctl >/dev/null 2>&1; then
  sbctl status || true
  printf '\n'
else
  printf 'note: sbctl is not installed; install it before using --execute\n\n'
fi

if [ "$execute" -eq 0 ]; then
  cat <<EOF
Dry run. The commands are:

  install -Dm644 $CACHYOS_EAC_DB_CERT /var/lib/sbctl/keys/custom/db/cachyos-eac-ca.der
  sbctl enroll-keys --append --partial db --custom --ignore-immutable

Re-run with --execute to run them.
EOF
  exit 0
fi

command -v sbctl >/dev/null 2>&1 || die "sbctl is not installed"

install -Dm644 "$CACHYOS_EAC_DB_CERT" /var/lib/sbctl/keys/custom/db/cachyos-eac-ca.der
sbctl enroll-keys --append --partial db --custom --ignore-immutable

printf '\n'
sbctl list-enrolled-keys
cat <<'EOF'

The db section must now list "CachyOS EAC CA" next to your existing entries.

Next: cachyos-eac-install, then enable Secure Boot in the firmware if it is
still disabled.
EOF
