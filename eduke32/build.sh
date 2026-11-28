#!/bin/sh
set -e

NAME=eduke32
VERSION=20261126-10673-0baaeaab4
ARCH=$(uname -m)

# download sources
test -e ${NAME}_src_${VERSION}.tar.xz || \
  wget "https://dukeworld.com/eduke32/synthesis/${VERSION}/${NAME}_src_${VERSION}.tar.xz" \
    -O ${NAME}_src_${VERSION}.tar.xz

# check integrity
sha256sum -c checksums-sha256.txt

# clean up previous build
rm -rf ${NAME}_${VERSION}

# extract tarball
tar xf ${NAME}_src_${VERSION}.tar.xz

# compile
cd ${NAME}_${VERSION}
make -j $(nproc)

# install (upstream has no install rules)
sudo mkdir -p /opt/eduke32/bin
sudo cp eduke32 mapster32 /opt/eduke32/bin/

# create binary package
( cd /; tar cvzf "/tmp/${NAME}-${VERSION}-${ARCH}.tar.gz" opt/eduke32 )
mv "/tmp/${NAME}-${VERSION}-${ARCH}.tar.gz" ../
