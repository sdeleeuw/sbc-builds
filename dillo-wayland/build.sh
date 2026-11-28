#!/bin/sh
set -e

DILLO_VERSION=3.3.0
DILLO_TARBALL=dillo-${DILLO_VERSION}.tar.gz
DILLO_DOWNLOAD_URL="https://dillo-browser.org/release/${DILLO_VERSION}/${DILLO_TARBALL}"

FLTK_VERSION=1.4.5
FLTK_TARBALL=fltk-${FLTK_VERSION}-source.tar.gz
FLTK_DOWNLOAD_URL="https://github.com/fltk/fltk/releases/download/release-${FLTK_VERSION}/${FLTK_TARBALL}"

ARCH=$(uname -m)
INSTALL_PREFIX=/opt/dillo-wayland
PACKAGE_NAME=dillo-wayland-${DILLO_VERSION}-${ARCH}.tar.gz

# download sources

test -e ${FLTK_TARBALL} \
  || wget "${FLTK_DOWNLOAD_URL}"

test -e ${DILLO_TARBALL} \
  || wget "${DILLO_DOWNLOAD_URL}"

# verify checksums

test -e checksums-sha256.txt \
  && sha256sum -c checksums-sha256.txt

# ==== FLTK ====

rm -rf fltk-${FLTK_VERSION}
tar xf ${FLTK_TARBALL}

( cd fltk-${FLTK_VERSION}

  # configure
  cmake . -B build \
    -DFLTK_BACKEND_X11=OFF \
    -DFLTK_BUILD_SHARED_LIBS=ON \
    -DCMAKE_INSTALL_PREFIX=${INSTALL_PREFIX}

  # compile
  cmake --build build -j $(nproc)

  # install
  sudo cmake --install build
)

# ==== Dillo ====

# clean up previous build
rm -rf dillo-${DILLO_VERSION}
tar xf ${DILLO_TARBALL}

( cd dillo-${DILLO_VERSION}

  # configure
  FLTK_CONFIG=${INSTALL_PREFIX}/bin/fltk-config \
  ./configure \
    --prefix=${INSTALL_PREFIX} \
    --enable-experimental-fltk \
    --disable-xembed

  # compile
  make -j $(nproc)

  # install
  sudo make install
)

# use full paths in the menu entry
sudo sed -i \
  -e "s|^Exec=dillo |Exec=${INSTALL_PREFIX}/bin/dillo |" \
  -e "s|^Icon=dillo$|Icon=${INSTALL_PREFIX}/share/icons/hicolor/128x128/apps/dillo.png|" \
  ${INSTALL_PREFIX}/share/applications/dillo.desktop

# create binary package

sudo mv ${INSTALL_PREFIX}/bin/dillo ${INSTALL_PREFIX}/bin/dillo.real
sudo cp ./dillo-wrapper.sh ${INSTALL_PREFIX}/bin/dillo
( cd /; tar cvzf /tmp/${PACKAGE_NAME} ${INSTALL_PREFIX} )
mv /tmp/${PACKAGE_NAME} ./
