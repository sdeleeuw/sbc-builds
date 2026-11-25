#!/bin/sh
set -e

NAME=palemoon
VERSION=35.0.3
ARCH=$(uname -m)

# clean up previous build
rm -rf "${NAME}-${VERSION}"

if [ -e "${NAME}-${VERSION}-git.tar.gz" ]; then

  # check integrity
  sha256sum -c checksums-sha256.txt

  # extract sources from tarball
  tar xf "${NAME}-${VERSION}-git.tar.gz"

else

  # checkout sources from the official Pale Moon repository
  git clone \
    --branch "${VERSION}_Release" \
    --depth 1 \
    --recurse-submodules \
    https://repo.palemoon.org/MoonchildProductions/Pale-Moon.git \
    "${NAME}-${VERSION}"

  # create source tarball
  tar cvzf "${NAME}-${VERSION}-git.tar.gz" "${NAME}-${VERSION}/"

  # save checksum
  sha256sum "${NAME}-${VERSION}-git.tar.gz" > checksums-sha256.txt

fi

cd "${NAME}-${VERSION}"

# build configuration, following the official build instructions at
# https://developer.palemoon.org/build/linux/
cat > .mozconfig <<'EOF'
# Standard build options for Pale Moon
ac_add_options --enable-application=palemoon
ac_add_options --enable-optimize="-O2 -w"
ac_add_options --enable-default-toolkit=cairo-gtk3
ac_add_options --enable-jemalloc
ac_add_options --enable-strip
ac_add_options --enable-devtools
ac_add_options --enable-av1
ac_add_options --disable-webrtc
ac_add_options --disable-gamepad
ac_add_options --disable-tests
ac_add_options --disable-debug
ac_add_options --disable-necko-wifi
ac_add_options --disable-updater
ac_add_options --with-pthreads

# GTK2 is only pulled in for NPAPI plugin support; those plugins are not
# available on aarch64 anyway, so build without it.
ac_add_options --disable-npapi-gtk2

# Please see https://www.palemoon.org/redist.shtml for restrictions when
# using the official branding.
ac_add_options --enable-official-branding
export MOZILLA_OFFICIAL=1

export MOZ_PKG_SPECIAL=gtk3
EOF

# configure and compile
./mach build

# package
./mach package

# install
DIST_TARBALL=$(echo obj-*/dist/${NAME}-${VERSION}.linux-*-gtk3.tar.xz)
sudo mkdir -p /opt/${NAME}
sudo tar xJf "${DIST_TARBALL}" -C /opt/${NAME} --strip-components=1

# menu entry and icon
sudo mkdir -p /opt/${NAME}/share/applications /opt/${NAME}/share/icons/hicolor/256x256/apps
sudo cp palemoon/branding/official/palemoon.desktop /opt/${NAME}/share/applications/
sudo cp palemoon/branding/official/default256.png /opt/${NAME}/share/icons/hicolor/256x256/apps/palemoon.png

# use full paths in the menu entry
sudo sed -i \
  -e 's|^Exec=palemoon|Exec=/opt/palemoon/palemoon|' \
  -e 's|^Icon=palemoon$|Icon=/opt/palemoon/share/icons/hicolor/256x256/apps/palemoon.png|' \
  /opt/${NAME}/share/applications/palemoon.desktop

# create binary package
( cd /; tar cvzf "/tmp/${NAME}-${VERSION}-${ARCH}.tar.gz" opt/${NAME} )
mv "/tmp/${NAME}-${VERSION}-${ARCH}.tar.gz" ../
