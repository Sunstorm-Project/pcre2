#!/bin/sh
# pcre2/test.sh — runs on the Solaris 7 VM after pkgadd of SSTpcre2.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"

LIB_8=${SST_PREFIX}/lib/libpcre2-8.so
HEADER=${SST_PREFIX}/include/pcre2.h
PCRE2TEST=${SST_PREFIX}/bin/pcre2test
PCRE2GREP=${SST_PREFIX}/bin/pcre2grep

[ -f "$LIB_8"  ] || { echo "FAIL: $LIB_8 not found"; exit 1; }
[ -f "$HEADER" ] || { echo "FAIL: $HEADER not found"; exit 1; }
file "$LIB_8" | grep -qi sparc \
    || { echo "FAIL: $LIB_8 is not SPARC ELF"; exit 1; }

# pcre2grep: match the classic regex a+b+c
if [ -x "$PCRE2GREP" ]; then
    file "$PCRE2GREP" | grep -qi sparc \
        || { echo "FAIL: $PCRE2GREP is not SPARC ELF"; exit 1; }

    result=$(printf 'abc\nxyz\naabc\nbbc\n' | $PCRE2GREP 'a+b+c' | wc -l | tr -d ' \t')
    [ "$result" = "2" ] \
        || { echo "FAIL: pcre2grep match count ($result != 2)"; exit 1; }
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

# 8-bit API core symbols.
for sym in pcre2_compile_8 pcre2_match_8 pcre2_code_free_8; do
    if ! inspect "$LIB_8" | grep -q "$sym"; then
        echo "FAIL: libpcre2-8.so missing symbol $sym"
        exit 1
    fi
done

echo "PASS: pcre2 library + grep smoke test"
