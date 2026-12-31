#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
compiler=${1:-clang}
work=$(mktemp -d)
cleanup() {
    (cd "$work" && ./buck2 kill) >/dev/null 2>&1 || true
    rm -rf "$work"
}
trap cleanup EXIT

mkdir -p "$work/vendor/port"
tar --exclude=.git --exclude=buck-out --exclude=.buckconfig.local -cf - . |
    tar -xf - -C "$work/vendor/port"
cp -r .buckconfig buck2 toolchains tests/consumer.c "$work/"
cd "$work"
cat > MODULE.bzl <<'MODULE'
module("consumer", deps = {"dep": local("vendor/port", package = "buckmod/brotli")})
MODULE
cat > BUCK <<'BUCK'
[
    cxx_test(
        name = style,
        srcs = ["consumer.c"],
        deps = ["dep//:brotlienc", "dep//:brotlidec"],
        link_style = style,
    )
    for style in ["static", "shared"]
]
BUCK
./buck2 mod resolve
./buck2 mod check
./buck2 mod inspect dep --targets
./buck2 targets dep//tests: > test-targets
test ! -s test-targets
args=(-c "cxx.compiler=$compiler" -j "${JOBS:-8}")
./buck2 test //: "${args[@]}"
for style in static shared; do
    exe=$(./buck2 build "//:$style" "${args[@]}" --show-full-simple-output)
    env -u LD_LIBRARY_PATH "$exe"
    env -u LD_LIBRARY_PATH ldd "$exe" > "$style.ldd"
done
for soname in libbrotlienc.so.1 libbrotlidec.so.1 libbrotlicommon.so.1; do
    resolved=$(awk -v name="$soname" '$1 == name {print $3}' shared.ldd)
    if [[ $resolved != "$work/buck-out/"* ]] || grep -Fq "$soname " static.ldd; then
        echo "Unexpected linkage for $soname" >&2
        cat static.ldd shared.ldd >&2
        exit 1
    fi
    readelf -d "$resolved" > needed
    if grep -E 'NEEDED.*lib(std[+][+]|c[+][+](abi)?)[.]so' needed; then
        echo "Unexpected C++ runtime dependency in $soname" >&2
        exit 1
    fi
done
