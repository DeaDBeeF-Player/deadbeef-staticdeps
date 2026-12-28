#!/bin/bash
set -e

# The README asks for CMake 3.20.2, but CMakeLists.txt only for 3.5.1: that is for its tests and programs, which aren't
# built here. The libraries build with the 3.16 of Ubuntu 20.04.

# All cryptography of TLS has a state which is common to the process, and it's only protected with these options. The
# player has connections in several threads. They have to be in the installed headers, therefore not in CFLAGS.
python3 scripts/config.py set MBEDTLS_THREADING_C
python3 scripts/config.py set MBEDTLS_THREADING_PTHREAD

cmake -DCMAKE_INSTALL_PREFIX:PATH=$PREFIX \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DUSE_SHARED_MBEDTLS_LIBRARY=ON \
    -DUSE_STATIC_MBEDTLS_LIBRARY=OFF \
    -DLINK_WITH_PTHREAD=ON \
    -DENABLE_PROGRAMS=OFF \
    -DENABLE_TESTING=OFF \
    -DMBEDTLS_FATAL_WARNINGS=OFF \
    .
make clean
make VERBOSE=1
