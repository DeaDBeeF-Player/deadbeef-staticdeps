#!/bin/sh
set -e

# Ubuntu 20.04: the oldest release we support. Newer headers and libs need
# a newer GLib and glibc at run time.
DIST="focal"
ARCH="arm64"

GTK_VERSION="3.24"
OUT_DIR="$(pwd)/lib-arm64/gtk-${GTK_VERSION}"
DL_DIR="lib-arm64/.debs/gtk-${GTK_VERSION}-${DIST}"
mkdir -p "${DL_DIR}"
cd "${DL_DIR}"

BASE_URL="http://ports.ubuntu.com/ubuntu-ports"
PKG_INDEX="Packages.gz"

# --- download package index ---

if [ ! -f "$PKG_INDEX" ]; then
    echo "Downloading package index..."
    curl -L -o "$PKG_INDEX" \
        "$BASE_URL/dists/$DIST/main/binary-$ARCH/Packages.gz"
fi

# --- resolve package to exact .deb path ---

resolve_pkg() {
    pkg="$1"

    gzip -dc "$PKG_INDEX" \
    | awk -v pkg="$pkg" '
        $1 == "Package:" && $2 == pkg { found=1 }
        found && $1 == "Filename:" { print $2; exit }
    '
}

download_pkg() {
    pkg="$1"

    file_path="$(resolve_pkg "$pkg")"

    if [ -z "$file_path" ]; then
        echo "ERROR: package not found: $pkg"
        exit 1
    fi

    file="$(basename "$file_path")"

    if [ ! -f "$file" ]; then
        echo "Downloading $file ..."
        curl -L -C - -o "$file" "$BASE_URL/$file_path"
    else
        echo "Skipping $file"
    fi
}

# --- packages (same list you had) ---

download_pkg libgtk-3-0
download_pkg libgtk-3-dev

download_pkg libatk1.0-0
download_pkg libatk1.0-dev

download_pkg libcairo2
download_pkg libcairo2-dev
download_pkg libcairo-gobject2

download_pkg libgdk-pixbuf2.0-0
download_pkg libgdk-pixbuf2.0-dev

download_pkg libglib2.0-0
download_pkg libglib2.0-dev

download_pkg libglib2.0-bin
download_pkg libglib2.0-dev-bin

download_pkg libpango-1.0-0
download_pkg libpangocairo-1.0-0
download_pkg libpangoft2-1.0-0
download_pkg libpango1.0-dev

download_pkg libfreetype6

download_pkg libffi7
download_pkg libffi-dev

download_pkg libatk-bridge2.0-0
download_pkg libatk-bridge2.0-dev

download_pkg libcairo-script-interpreter2
download_pkg libpangoxft-1.0-0

download_pkg libharfbuzz0b
download_pkg libharfbuzz-dev
download_pkg libharfbuzz-gobject0
download_pkg libharfbuzz-icu0
download_pkg libgraphite2-3
download_pkg libgraphite2-dev

# --- extract ---

TRIPLET="aarch64-linux-gnu"
STAGE=".stage"

rm -rf "$STAGE" "$OUT_DIR"
mkdir -p "$STAGE"

for i in *.deb; do
    ar x "$i"

    if [ -f data.tar.xz ]; then
        tar -C "$STAGE" -xf data.tar.xz
        rm data.tar.xz
    elif [ -f data.tar.zst ]; then
        tar -C "$STAGE" --use-compress-program=unzstd -xf data.tar.zst
        rm data.tar.zst
    fi

    rm -f debian-binary control.tar.* || true
done

# --- keep only include and lib, flattened like gtk-3.10.8 ---

mkdir -p "$OUT_DIR/include" "$OUT_DIR/lib"
cp -a "$STAGE/usr/include/." "$OUT_DIR/include/"
cp -a "$STAGE/usr/lib/." "$OUT_DIR/lib/"

for d in "$OUT_DIR/include" "$OUT_DIR/lib"; do
    if [ -d "$d/$TRIPLET" ]; then
        cp -a "$d/$TRIPLET/." "$d/"
        rm -rf "$d/$TRIPLET"
    fi
done

rm -rf "$STAGE"
