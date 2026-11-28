#!/bin/sh
set -e

NAME=mesa
# stay on 26.2.x: mesa 26.3 needs wayland-protocols >= 1.49 and
# wayland-scanner >= 1.24, Debian 13 has 1.44 and 1.23
VERSION=26.2.8
ARCH=$(uname -m)

# download sources
test -e ${NAME}-${VERSION}.tar.xz || \
  wget "https://archive.mesa3d.org/${NAME}-${VERSION}.tar.xz" \
    -O ${NAME}-${VERSION}.tar.xz

# check integrity
sha256sum -c checksums-sha256.txt

# clean up previous build
rm -rf ${NAME}-${VERSION}

# extract tarball
tar xf ${NAME}-${VERSION}.tar.xz

# setup
cd ${NAME}-${VERSION}
meson setup build/ \
  -Dprefix=/opt/${NAME}-${VERSION} \
  -Dplatforms=x11,wayland \
  -Dgallium-drivers=panfrost,zink \
  -Dvulkan-drivers=panfrost

# compile
meson compile -C build/

# install (used via LD_LIBRARY_PATH=/opt/mesa-${VERSION}/lib, never on its own)
sudo meson install -C build/

# create binary package
( cd /; tar cvzf "/tmp/${NAME}-${VERSION}-${ARCH}.tar.gz" opt/${NAME}-${VERSION} )
mv "/tmp/${NAME}-${VERSION}-${ARCH}.tar.gz" ../
