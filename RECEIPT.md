# Skip Spike Receipt — 2026-12-14

Waste named: Waiting (macOS wall; CI loop is the price of Swift on Android
without a Mac).

## Kill criteria (stated upfront)

1. CI build succeeds on macOS runner — NOT YET RUN (repo blocked).
2. APK contains Swift runtime + librustengine.so — owed.
3. APK installs on Nathan's phone — device owed.
4. Rust round-trip visible in UI — owed (HOST half proven, below).
5. Loop time acceptable — not yet measured.

## Done

- Research: Skip Fuse = native Swift via official Swift SDK for Android,
  SwiftUI bridged to Compose (SkipFuseUI). Free/open source since 1.7.
  Requires macOS + Xcode for complete apps; Linux cannot. Official CI:
  `skiptools/actions/setup-skip@v1` + reusable skip-app workflow on
  macos-26; `skip export --debug` yields installable debug APK.
  Swift Android SDK must match host Swift — pinned runner, versions
  logged in CI.
- Scaffold in ~/workspace/skip-spike/: Rust engine crate (C ABI:
  toggle/is_active/heartbeat/version/free), Swift overlay face
  (glass card, diamond mark, toggle + heartbeat, dlopen bridge),
  build-rust.sh (arm64-v8a + x86_64 into jniLibs), CI workflow
  (checkout → setup-skip → skip init --native-app ai.n8torious.skipspike
  → overlay → Rust cross-build → skip export --debug → artifact +
  loop-time + .so inventory).
- HOST proof: cargo test 1/1 pass; release librustengine.so 406K,
  all five rust_engine_* symbols exported (nm -D).
- Journal appended: ~/workspace/app-language-research/JOURNAL.md.

## Blocked

Repo creation. Connector create_repository: 403 Resource not accessible
by integration (known). Fork of skiptools/skipapp-howdy: approval
declined by Nathan — not retried, not worked around. Subagent has no
live browser.

## Next step for parent

Browser with saved IN8torious login: create public repo `skip-spike`,
then push ~/workspace/skip-spike/ contents (README, overlay/,
rust-engine/ minus target/, scripts/, .github/). CI runs on push;
download artifact APK, verify badging/dex/.so inventory, deliver to
Nathan for device install + Rust round-trip check. Measure loop time
from workflow log (LOOP_START step prints seconds).

## Risks named

- dlopen("librustengine.so") basename resolution inside Android linker
  namespace unproven; UI surfaces dlerror honestly if it fails.
  Fallback: System.loadLibrary patch in generated Kotlin, or SwiftPM
  linkerSettings integration.
- Template ContentView replacement assumes skip init module layout
  Sources/SkipSpike/; CI logs ls of that dir before overlay.
- NDK discovery in build-rust.sh assumes runner Android SDK layout;
  fails loud with path printed.
