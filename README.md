# Skip Spike — Rust engine, Swift face, Android target

By N8toriousAi. Spike ruled 2026-12-14: can Swift give the visual
expressiveness of SwiftUI on Android without giving up Rust as the
authoritative engine?

## Architecture

| Layer | Technology | Responsibility |
|---|---|---|
| Foundation | Rust (`rust-engine/`) | Engine state: active toggle, heartbeat counter, version |
| Interface | Swift + SkipUI (Skip Fuse) | Declarative SwiftUI-style face (`overlay/`) |
| Rendering | Jetpack Compose | Native Android visuals via SkipFuseUI |
| Build | GitHub macOS CI | Skip needs macOS + Xcode; no Mac in the house |

Swift reaches Rust through a narrow C ABI (`rust_engine_toggle`,
`rust_engine_heartbeat`, `rust_engine_version`) loaded with
dlopen/dlsym from `librustengine.so` in jniLibs. State lives in Rust;
Swift only displays what Rust returns.

## How it builds

CI (`.github/workflows/skip-spike.yml`, pinned `macos-26` runner):
setup-skip + Swift Android SDK → `skip init --native-app` scaffolds the
official Fuse template → overlay replaces the face → Rust cross-compiles
for arm64-v8a + x86_64 into jniLibs → `skip export --debug` produces the
APK artifact.

## Kill criteria

1. CI build succeeds on the macOS runner.
2. APK contains Swift runtime libs + `librustengine.so`.
3. APK installs on Nathan's phone (device proof owed).
4. Rust round-trip visible in UI: version string, toggle, heartbeat.
5. Loop time (push → APK) acceptable for iteration.

## Status

Scaffold complete locally 2026-12-14. Repo creation blocked: GitHub
connector `create_repository` returns 403 (known); needs browser with
saved login. Nothing here is proven on device yet.
