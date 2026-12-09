PKG_CODE="SSTpcre2"
VERSION="10.47"
URL="https://github.com/PCRE2Project/pcre2/releases/download/pcre2-10.47/pcre2-10.47.tar.gz"
SHA256="c08ae2388ef333e8403e670ad70c0a11f1eed021fd88308d7e02f596fcd9dc16"

build_pcre2() {
    banner "Building: pcre2 ${VERSION}"
    local dest="${STAGING}/pcre2"
    rm -rf "$dest" "${WORK}/pcre2-${VERSION}"

    download "${URL}" "${SOURCES}/pcre2-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/pcre2-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/pcre2-${VERSION}.tar.gz"

    std_cross_build pcre2 "${WORK}/pcre2-${VERSION}" "$dest" \
        --enable-pcre2-8 \
        --enable-pcre2-16 \
        --enable-unicode \
        --enable-jit=no \
        --with-pic

    # Stage for downstream (grep needs pcre2)
    cp "${dest}${PREFIX}/lib"/libpcre2-*.* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp "${dest}${PREFIX}/include"/pcre2*.h "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/pcre2"
}
