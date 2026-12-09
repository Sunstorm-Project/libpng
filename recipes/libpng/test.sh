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
[ -f "$LIB_COMPAT" ] || { echo "FAIL: $LIB_COMPAT symlink/lib missing"; exit 1; }
[ -f "$HEADER"    ] || { echo "FAIL: $HEADER not found"; exit 1; }
file "$LIB" | grep -i sparc >/dev/null \
    || { echo "FAIL: $LIB is not SPARC ELF"; exit 1; }

# libpng-config is useful for downstream packages — check it runs.
test -x "$CONFIG_BIN" || exit 1
version=`"$CONFIG_BIN" --version`
test -n "$version"

if [ -x /usr/ccs/bin/nm ]; then
    NM=/usr/ccs/bin/nm
elif command -v nm >/dev/null 2>&1; then
    NM=nm
else
    echo "FAIL: nm is required to check libpng symbols"
    exit 1
fi
for sym in png_create_read_struct png_create_write_struct png_read_info png_write_info png_set_IHDR; do
    if "$NM" -D "$LIB" 2>/dev/null | grep "[ |]${sym}\$" >/dev/null ||
       "$NM" "$LIB" 2>/dev/null | grep "[ |]${sym}\$" >/dev/null; then
        continue
    fi
    echo "FAIL: libpng16.so missing symbol $sym"
    exit 1
done

echo "PASS: libpng library + header + config smoke test"
