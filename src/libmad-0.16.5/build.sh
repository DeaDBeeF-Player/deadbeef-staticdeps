#!/bin/bash
set -e

# ACCURACY: 120 dB instead of 81, compared with a floating point decoder, for about 5% more time
# Release: with NDEBUG, damaged files must not end the player
cmake -DCMAKE_INSTALL_PREFIX:PATH=$PREFIX \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DBUILD_SHARED_LIBS=OFF \
    -DEXAMPLE=OFF \
    -DOPTIMIZE=ACCURACY \
    .
make clean
make VERBOSE=1
