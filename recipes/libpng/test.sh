#!/bin/sh
# libpng/test.sh — runs on the Solaris 7 VM after pkgadd of SSTlpng.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"

LIB=${SST_PREFIX}/lib/libpng16.so
LIB_COMPAT=${SST_PREFIX}/lib/libpng.so
HEADER=${SST_PREFIX}/include/libpng16/png.h
CONFIG_BIN=${SST_PREFIX}/bin/libpng-config

[ -f "$LIB"       ] || { echo "FAIL: $LIB not found"; exit 1; }
[ -e "$LIB_COMPAT" ] || { echo "FAIL: $LIB_COMPAT symlink/lib missing"; exit 1; }
[ -f "$HEADER"    ] || { echo "FAIL: $HEADER not found"; exit 1; }
file "$LIB" | grep -qi sparc \
    || { echo "FAIL: $LIB is not SPARC ELF"; exit 1; }

# libpng-config is useful for downstream packages — check it runs.
if [ -x "$CONFIG_BIN" ]; then
    file "$CONFIG_BIN" | grep -qi "ascii\|text\|script" \
        || { echo "FAIL: $CONFIG_BIN is not a script"; exit 1; }
    $CONFIG_BIN --version | head -1
fi

inspect() {
    if command -v nm >/dev/null 2>&1; then
        nm -D "$1" 2>/dev/null || nm "$1" 2>/dev/null
    elif [ -x ${SST_PREFIX}/bin/nm ]; then
        ${SST_PREFIX}/bin/nm "$1" 2>/dev/null
    else
        strings "$1"
    fi
}

for sym in png_create_read_struct png_create_write_struct png_read_info png_write_info png_set_IHDR; do
    if ! inspect "$LIB" | grep -q "$sym"; then
        echo "FAIL: libpng16.so missing symbol $sym"
        exit 1
    fi
done

echo "PASS: libpng library + header + config smoke test"
