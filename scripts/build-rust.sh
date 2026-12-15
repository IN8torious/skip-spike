#!/bin/bash
# Cross-compile the Rust engine for Android ABIs and stage .so files
# into the Skip app's jniLibs. Runs on the macOS CI runner.
set -euo pipefail

APP_DIR="${1:-app}"
NDK_CLANG_DIR="$(find "${ANDROID_HOME:-$HOME/Library/Android/sdk}/ndk" \
  -path '*toolchains/llvm/prebuilt/*/bin' -type d 2>/dev/null | sort | tail -1)"
if [ -z "$NDK_CLANG_DIR" ]; then
  echo "::error::Android NDK clang not found under ANDROID_HOME=${ANDROID_HOME:-unset}"
  exit 1
fi
echo "NDK clang: $NDK_CLANG_DIR"

build_abi() {
  local target="$1" abi="$2" clang_prefix="$3"
  export "CARGO_TARGET_$(echo "$target" | tr 'a-z-' 'A-Z_')_LINKER=${NDK_CLANG_DIR}/${clang_prefix}24-clang"
  cargo build --manifest-path rust-engine/Cargo.toml --release --target "$target"
  mkdir -p "$APP_DIR/Android/app/src/main/jniLibs/$abi"
  cp "rust-engine/target/$target/release/librustengine.so" \
     "$APP_DIR/Android/app/src/main/jniLibs/$abi/"
  ls -lh "$APP_DIR/Android/app/src/main/jniLibs/$abi/librustengine.so"
}

build_abi aarch64-linux-android arm64-v8a aarch64-linux-android
build_abi x86_64-linux-android x86_64 x86_64-linux-android
