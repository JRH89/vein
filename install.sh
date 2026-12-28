#!/bin/sh
# POSIX installer for Vein (https://github.com/JRH89/vein)
# Downloads the prebuilt release archive, verifies SHA-256 against SHA256SUMS.txt,
# and installs `vein` into ${VEIN_INSTALL_DIR:-$HOME/.local/bin}.
set -eu

REPO="${VEIN_REPO:-JRH89/vein}"
INSTALL_DIR="${VEIN_INSTALL_DIR:-$HOME/.local/bin}"

say() { printf '%s\n' "$*"; }
die() { printf 'vein-install: %s\n' "$*" >&2; exit 1; }

platform=$(uname -sm)
case "$platform" in
  "Linux x86_64") target="linux-x86_64" ;;
  "Darwin arm64") target="macos-arm64" ;;
  *) die "no prebuilt binary for $platform — build from source with: git clone https://github.com/$REPO && cd vein && blood build -o vein" ;;
esac

if [ -n "${VEIN_VERSION:-}" ]; then
  tag="$VEIN_VERSION"
  case "$tag" in
    v*) ;;
    *) tag="v$tag" ;;
  esac
  base="https://github.com/$REPO/releases/download/$tag"
else
  base="https://github.com/$REPO/releases/latest/download"
fi

archive="vein-$target.tar.gz"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/vein-install.XXXXXX")
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT

say "Downloading $archive from $REPO..."
curl -fsSL "$base/$archive" -o "$tmp/$archive" || die "failed to download $base/$archive"
curl -fsSL "$base/SHA256SUMS.txt" -o "$tmp/SHA256SUMS.txt" || die "failed to download SHA256SUMS.txt"

(
  cd "$tmp"
  grep "  $archive\$" SHA256SUMS.txt > archive.sha256 || die "no checksum entry for $archive"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -c archive.sha256 >/dev/null || die "SHA-256 verification failed"
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -c archive.sha256 >/dev/null || die "SHA-256 verification failed"
  else
    die "neither sha256sum nor shasum found on PATH"
  fi
)

tar -xzf "$tmp/$archive" -C "$tmp" || die "failed to extract $archive"
[ -x "$tmp/vein" ] || die "expected executable 'vein' inside archive"

mkdir -p "$INSTALL_DIR"
mv "$tmp/vein" "$INSTALL_DIR/vein"
chmod 0755 "$INSTALL_DIR/vein"

say "Installed vein to $INSTALL_DIR/vein"
"$INSTALL_DIR/vein" --version

case ":${PATH:-}:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    say ""
    say "Add $INSTALL_DIR to your PATH:"
    say "  export PATH=\"$INSTALL_DIR:\$PATH\""
    ;;
esac
