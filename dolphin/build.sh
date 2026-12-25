#!/bin/sh
set -e

NAME=dolphin
VERSION=2612
ARCH=$(uname -m)

# clean up previous build
rm -rf "${NAME}-${VERSION}"

if [ -e "${NAME}-${VERSION}-git.tar.gz" ]; then

  # check integrity
  sha256sum -c checksums-sha256.txt

  # extract sources from tarball
  tar xf "${NAME}-${VERSION}-git.tar.gz"

else

  # checkout sources from GitHub
  git clone \
    --branch "${VERSION}" \
    --depth 1 \
    https://github.com/dolphin-emu/dolphin.git \
    "${NAME}-${VERSION}"

  # add submodules
  ( cd "${NAME}-${VERSION}"

    git -c submodule."Externals/Qt".update=none \
	-c submodule."Externals/FFmpeg-bin".update=none \
	-c submodule."Externals/libadrenotools".update=none \
	submodule update --init --recursive --depth 1
  )

  # create source tarball
  tar cvzf "${NAME}-${VERSION}-git.tar.gz" "${NAME}-${VERSION}/"

  # save checksum
  sha256sum "${NAME}-${VERSION}-git.tar.gz" > checksums-sha256.txt

fi

# configure
mkdir -p "${NAME}-${VERSION}/build"
cd "${NAME}-${VERSION}/build"

# use the bundled fmt: 2612 uses a date format that Debian's fmt 10.1 does not
# support (upstream still accepts fmt >= 10.1)
cmake --install-prefix=/opt/dolphin \
  -D ENABLE_TESTS=off \
  -D USE_SYSTEM_FMT=off \
  ..

# compile
make -j $(nproc)

# install
sudo make install

# use full paths in the menu entry
sudo sed -i \
  -e 's|^Exec=dolphin-emu$|Exec=/opt/dolphin/bin/dolphin-emu|' \
  -e 's|^Icon=dolphin-emu$|Icon=/opt/dolphin/share/icons/hicolor/256x256/apps/dolphin-emu.png|' \
  /opt/dolphin/share/applications/dolphin-emu.desktop

# create binary package
( cd /; tar cvzf "/tmp/${NAME}-${VERSION}-${ARCH}.tar.gz" opt/dolphin )
mv "/tmp/${NAME}-${VERSION}-${ARCH}.tar.gz" ../../
