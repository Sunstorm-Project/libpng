PKG_CODE="SSTlpng"
VERSION="1.6.59"
URL="https://download.sourceforge.net/libpng/libpng-${VERSION}.tar.gz"
SHA256="86a3e4b501f7f50e392c4e456ea158893e9a595b1c63eb88c7bb9f6cf8772dad"

build_libpng() {
    banner "Building: libpng ${VERSION}"
    local dest="${STAGING}/libpng"
    rm -rf "$dest" "${WORK}/libpng-${VERSION}"

    # libpng depends on zlib
    ensure_deps libpng

    download "${URL}" "${SOURCES}/libpng-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/libpng-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/libpng-${VERSION}.tar.gz"

    std_cross_build libpng "${WORK}/libpng-${VERSION}" "$dest" \
        --disable-static \
        --with-zlib-prefix="${SYSROOT}${PREFIX}"

    # Stage headers and libs for downstream
    cp -rP "${dest}${PREFIX}/lib"/libpng*.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -rP "${dest}${PREFIX}/lib"/libpng*.a   "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${dest}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${dest}${PREFIX}/lib/pkgconfig"/libpng*.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/libpng"
}
