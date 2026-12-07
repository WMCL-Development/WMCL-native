#!/usr/bin/env bash
# Builds WMCL's minimal AWT/X11 JNI stub for Android (arm64 / x86_64).
set -euo pipefail

usage() {
    echo "Usage: $0 --out DIR --ndk NDK_DIR" >&2
    exit 2
}

out= ndk=
while (( $# )); do
    (( $# >= 2 )) || usage
    case "$1" in
        --out) out=$2 ;;
        --ndk) ndk=$2 ;;
        *) usage ;;
    esac
    shift 2
done
[[ -n "$out" && -n "$ndk" ]] || usage

repo=$(cd -- "$(dirname -- "$0")/.." && pwd -P)
source_c="$repo/src/xawt_stub.c"
[[ -f "$source_c" ]] || { echo "missing $source_c" >&2; exit 2; }

host_tag=$([[ $(uname -s) == Linux ]] && echo linux-x86_64 || echo darwin-x86_64)
case "${ARCH:-arm64}" in
    arm64)  target_triple="aarch64-linux-android26" ;;
    x86_64) target_triple="x86_64-linux-android26" ;;
    *) echo "unsupported ARCH: ${ARCH}" >&2; exit 2 ;;
esac

cc="$ndk/toolchains/llvm/prebuilt/$host_tag/bin/${target_triple}-clang"
[[ -x "$cc" ]] || { echo "NDK compiler not found: $cc" >&2; exit 2; }

mkdir -p -- "$out"
tmp=$(mktemp -d "$out/.xawt.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT

"$cc" -shared -fPIC -O2 -s -std=c11 \
    -Wall -Wextra -Werror -Wno-unused-parameter \
    -Wl,-soname,libawt_xawt.so \
    -Wl,-z,max-page-size=16384 \
    -o "$tmp/libawt_xawt.so" "$source_c"

mv -f -- "$tmp/libawt_xawt.so" "$out/libawt_xawt.so"
sha256sum -- "$out/libawt_xawt.so"
