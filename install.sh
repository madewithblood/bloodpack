#!/bin/sh
# BloodPack installer — downloads the latest release binary and verifies its checksum.
set -eu

REPO="${BLOODPACK_REPO:-madewithblood/bloodpack}"
INSTALL_DIR="${BLOODPACK_INSTALL_DIR:-$HOME/.local/bin}"
VERSION="${BLOODPACK_VERSION:-}"

say() { printf '%s\n' "$*" >&2; }
die() { say "bloodpack install: $*"; exit 1; }

os="$(uname -s)"
arch="$(uname -m)"
case "$os" in
  Linux)
    case "$arch" in
      x86_64|amd64) asset="bloodpack-linux-x86_64" ;;
      aarch64|arm64) asset="bloodpack-linux-arm64" ;;
      *) die "unsupported Linux architecture: $arch" ;;
    esac
    ;;
  Darwin)
    case "$arch" in
      arm64) asset="bloodpack-macos-arm64" ;;
      *) die "BloodPack currently supports Apple Silicon macOS only (got $arch)" ;;
    esac
    ;;
  *) die "unsupported OS: $os" ;;
esac

if [ -n "$VERSION" ]; then
  tag="$VERSION"
  case "$tag" in v*) ;; *) tag="v$tag" ;; esac
else
  say "Fetching latest release tag from GitHub..."
  latest_json="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest")" \
    || die "could not reach GitHub releases API"
  tag="$(printf '%s' "$latest_json" | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  [ -n "$tag" ] || die "could not determine latest release tag"
fi

base="https://github.com/$REPO/releases/download/$tag"
tmpdir="$(mktemp -d "${TMPDIR:-/tmp}/bloodpack.XXXXXX")"
trap 'rm -rf "$tmpdir"' EXIT

say "Downloading BloodPack $tag ($asset)..."
curl -fsSL "$base/$asset" -o "$tmpdir/$asset" || die "download failed"
curl -fsSL "$base/SHA256SUMS.txt" -o "$tmpdir/SHA256SUMS.txt" || die "checksum download failed"

expected="$(awk -v f="$asset" '$2 == f || $2 == "./"f { print $1; exit }' "$tmpdir/SHA256SUMS.txt")"
[ -n "$expected" ] || die "checksum for $asset not found in SHA256SUMS.txt"
if command -v sha256sum >/dev/null 2>&1; then
  actual="$(sha256sum "$tmpdir/$asset" | awk '{print $1}')"
else
  actual="$(shasum -a 256 "$tmpdir/$asset" | awk '{print $1}')"
fi
[ "$actual" = "$expected" ] || die "checksum mismatch (expected $expected, got $actual)"

mkdir -p "$INSTALL_DIR"
install -m 0755 "$tmpdir/$asset" "$INSTALL_DIR/bloodpack"
say "Installed $INSTALL_DIR/bloodpack ($tag)"

case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *) say "Add this directory to your PATH: export PATH=\"$INSTALL_DIR:\$PATH\"" ;;
esac

"$INSTALL_DIR/bloodpack" --version
