PKG_CODE="SSTlpng"
VERSION="1.6.59"
URL="https://download.sourceforge.net/libpng/libpng-${VERSION}.tar.gz"
SHA256="86a3e4b501f7f50e392c4e456ea158893e9a595b1c63eb88c7bb9f6cf8772dad"

build_libpng() {
    banner "Building: libpng ${VERSION}"
    local dest="${STAGING}/libpng"
    rm -rf "$dest" "${WORK}/libpng-${VERSION}"

    # libpng depends on zlib
    ensure_deps libpng || return 1

    download "${URL}" "${SOURCES}/libpng-${VERSION}.tar.gz" || return 1
    verify_sha256 "${SOURCES}/libpng-${VERSION}.tar.gz" "${SHA256}" || return 1
    tar -xf "${SOURCES}/libpng-${VERSION}.tar.gz" -C "$WORK" || return 1

    std_cross_build libpng "${WORK}/libpng-${VERSION}" "$dest" \
        --disable-static \
        --with-zlib-prefix="${SYSROOT}${PREFIX}" || return 1

    # Stage headers, libraries and pkg-config files for downstream builds.
    local sysroot_prefix="${SYSROOT}${PREFIX}"
    mkdir -p "${sysroot_prefix}/include" "${sysroot_prefix}/lib/pkgconfig" || return 1
    cp -pP "${dest}${PREFIX}/lib"/libpng*.so* "${sysroot_prefix}/lib/" || return 1
    cp -pRP "${dest}${PREFIX}/include/"* "${sysroot_prefix}/include/" || return 1
    cp -pP "${dest}${PREFIX}/lib/pkgconfig"/libpng*.pc "${sysroot_prefix}/lib/pkgconfig/" || return 1

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/libpng"
}
