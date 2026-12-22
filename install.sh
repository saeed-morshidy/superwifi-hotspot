#!/bin/sh
# SuperWiFi installer for OpenWrt.
#
#   wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | sh
#
# It downloads the program, checks it and installs it. Nothing about your network changes until you run
#   sw setup
# Options:
#   SW_VERSION=v11.2   install a given release (v11.2 or later) instead of the latest
# Uninstall:   ... | sh -s -- --uninstall          (keeps your data)
#              ... | sh -s -- --uninstall --purge  (also deletes the data)
set -eu
# Everything runs inside main() so a piped script is read completely before it starts.
main() {
REPO=${SW_REPO:-saeed-morshidy/superwifi-hotspot}
VERSION=${SW_VERSION:-latest}
if [ -n "${SW_BASE_URL:-}" ]; then BASE=$SW_BASE_URL
elif [ "$VERSION" = latest ]; then BASE="https://github.com/$REPO/releases/latest/download"
else BASE="https://github.com/$REPO/releases/download/$VERSION"; fi

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" = 0 ] || die "run this as root on the router"
[ -f /etc/openwrt_release ] || die "this installer is for OpenWrt routers"

if [ "${1:-}" = --uninstall ]; then
	shift
	command -v superwifid >/dev/null || die "SuperWiFi is not installed"
	superwifid uninstall "$@"
	say "SuperWiFi is removed."
	exit 0
fi

case "$(uname -m)" in
	armv7*) ARCH=armv7 ;;
	aarch64|arm64) ARCH=arm64 ;;
	x86_64|amd64) ARCH=x86_64 ;;
	mips*) die "MIPS routers are not supported yet (ARMv7, ARM64 and x86_64 are)." ;;
	*) die "unsupported CPU: $(uname -m)" ;;
esac
MEM=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)
[ "$MEM" -ge 100 ] || say "only ${MEM} MiB RAM: 128 MiB or more is recommended"

fetch() {
	if command -v curl >/dev/null 2>&1; then curl -fsSL -o "$2" "$1"
	else wget -q -O "$2" "$1"; fi
}
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FILE=superwifi-linux-$ARCH.tar.gz
say "Downloading $FILE ($VERSION)"
fetch "$BASE/$FILE" "$TMP/$FILE" || die "download failed: $BASE/$FILE"
fetch "$BASE/SHA256SUMS" "$TMP/SHA256SUMS" || die "download failed: SHA256SUMS"
(cd "$TMP" && grep " $FILE\$" SHA256SUMS | sha256sum -c - >/dev/null) || die "checksum mismatch: download corrupted"
tar -xzf "$TMP/$FILE" -C "$TMP" superwifi/bin/superwifid

say "Installing"
"$TMP/superwifi/bin/superwifid" install "$TMP/$FILE" || die "SuperWiFi was not installed"
sw status
}
main "$@"
