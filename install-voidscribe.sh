#!/usr/bin/env bash
# Installs VoidScribe. Detects the system and picks the right method:
#   - apt-based (Ubuntu/Debian): installs deps and builds/installs normally.
#   - rpm-ostree atomic (Bazzite, Silverblue, Kinoite, ...): the base image
#     is read-only, so this builds and installs a Flatpak instead, using
#     dev.pairvol.VoidScribe.yml from this same repo.
# Safe to re-run later to pull updates and reinstall either way.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/pairvol/VoidScribe/main/install-voidscribe.sh | bash
# or, from an existing checkout:
#   ./install-voidscribe.sh
set -euo pipefail

REPO_URL="https://github.com/pairvol/VoidScribe.git"
REPO_DIR="${VOIDSCRIBE_REPO_DIR:-$HOME/VoidScribe}"
BIN_DIR="$HOME/.local/bin"

# Same check as lib/detect-os.sh in the Foundry repo -- kept inline here too
# so this script has no dependency on another repo being cloned first.
# /run/ostree-booted (or rpm-ostree being present) is true for any
# rpm-ostree atomic system, not just Bazzite specifically.
detect_install_method() {
    if [ -f /run/ostree-booted ] || command -v rpm-ostree >/dev/null 2>&1; then
        echo "flatpak"
    elif command -v apt >/dev/null 2>&1; then
        echo "apt"
    else
        echo "unsupported"
    fi
}

clone_or_update() {
    if [ -d "$REPO_DIR/.git" ]; then
        echo "Updating existing checkout at $REPO_DIR..."
        git -C "$REPO_DIR" pull --ff-only
    else
        echo "Cloning $REPO_URL to $REPO_DIR..."
        git clone "$REPO_URL" "$REPO_DIR"
    fi
}

METHOD="$(detect_install_method)"

case "$METHOD" in
  apt)
    # pandoc is intentionally not installed from apt here -- it's vendored in
    # vendor/pandoc/ and `make install` extracts it locally, no network needed
    # for that dependency. See vendor/pandoc/README.md.
    echo "Detected an apt-based system -- installing dependencies (GTK4, gjs, git)..."
    sudo apt update
    sudo apt install -y gjs gir1.2-gtk-4.0 git

    clone_or_update

    echo "Installing VoidScribe..."
    make -C "$REPO_DIR" install

    if ! grep -q '.local/bin' "$HOME/.bashrc" 2>/dev/null; then
      echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
    fi
    export PATH="$BIN_DIR:$PATH"

    echo "Installed. Run: voidscribe"
    echo "(If this ran via 'curl | bash', open a new shell or run 'source ~/.bashrc' first --"
    echo " PATH changes made in this script's process can't reach the shell that invoked it.)"
    ;;

  flatpak)
    echo "Detected an rpm-ostree atomic system (Bazzite, Silverblue, Kinoite, ...) --"
    echo "installing as a Flatpak instead of touching the read-only base image."

    if ! command -v flatpak >/dev/null 2>&1; then
      echo "flatpak is required and isn't installed. Bazzite ships it by default;" >&2
      echo "if this is a different atomic image, install it first." >&2
      exit 1
    fi
    if ! command -v flatpak-builder >/dev/null 2>&1; then
      echo "flatpak-builder is required to build this and isn't installed." >&2
      echo "Install it, then re-run this script:" >&2
      echo "  rpm-ostree install flatpak-builder && systemctl reboot" >&2
      exit 1
    fi

    flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    echo "Fetching the GNOME runtime (first run only, this is a real download)..."
    flatpak install --user -y flathub org.gnome.Platform//50 org.gnome.Sdk//50

    clone_or_update

    echo "Building and installing the Flatpak..."
    flatpak-builder --user --disable-rofiles-fuse --force-clean --install \
      "$REPO_DIR/build-dir" "$REPO_DIR/dev.pairvol.VoidScribe.yml"

    echo "Installed. Run: flatpak run dev.pairvol.VoidScribe"
    ;;

  *)
    echo "Unsupported system: no apt and no rpm-ostree/flatpak found." >&2
    echo "VoidScribe currently supports apt-based distros and rpm-ostree" >&2
    echo "atomic distros (Bazzite, Silverblue, Kinoite, ...) only." >&2
    exit 1
    ;;
esac
