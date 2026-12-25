#!/bin/sh
set -e

NAME=ppsspp
VERSION=2.0.2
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
    --branch "v${VERSION}" \
    --depth 1 \
    --recurse-submodules \
    https://github.com/hrydgard/ppsspp.git \
    "${NAME}-${VERSION}"

  # create source tarball
  tar cvzf "${NAME}-${VERSION}-git.tar.gz" "${NAME}-${VERSION}/"

  # save checksum
  sha256sum "${NAME}-${VERSION}-git.tar.gz" > checksums-sha256.txt

fi

# configure
mkdir -p "${NAME}-${VERSION}/build"
cd "${NAME}-${VERSION}/build"

# USING_GLES2 without USING_EGL: SDL3 creates the OpenGL ES context, on Wayland
# as well as KMSDRM (the separate EGL code is not needed)
cmake --install-prefix /opt/ppsspp \
  -D USING_GLES2=on \
  -D USING_X11_VULKAN=off \
  ..

# compile
make -j $(nproc)

# install
sudo make install

# use full paths in the menu entry
sudo sed -i \
  -e 's|^Exec=PPSSPPSDL$|Exec=/opt/ppsspp/bin/PPSSPPSDL|' \
  -e 's|^Icon=ppsspp$|Icon=/opt/ppsspp/share/icons/hicolor/512x512/apps/ppsspp.png|' \
  /opt/ppsspp/share/applications/PPSSPPSDL.desktop

# create binary package
( cd /; tar cvzf "/tmp/${NAME}-${VERSION}-${ARCH}.tar.gz" opt/ppsspp )
mv "/tmp/${NAME}-${VERSION}-${ARCH}.tar.gz" ../../
