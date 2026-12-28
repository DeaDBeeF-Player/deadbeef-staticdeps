#!/bin/bash
set -e

# The path of the certificates is given here, so that it doesn't depend on the packages of the build machine.
# Don't use --disable-verbose, it removes the reasons from error messages ("Error" instead of "Connection refused").
./configure --enable-shared --disable-static --with-mbedtls --with-zlib \
    --with-ca-bundle=/etc/ssl/certs/ca-certificates.crt \
    --without-libpsl --without-libidn2 --without-libssh2 --without-nghttp2 --without-brotli --without-zstd \
    --disable-ldap --disable-ldaps --disable-rtsp --disable-docs --disable-manual \
    $CONFIG_OPTS
make clean
make
