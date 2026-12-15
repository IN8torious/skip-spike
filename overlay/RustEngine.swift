import Foundation
#if os(Android)
import Glibc
#else
import Darwin
#endif

/// Narrow C-ABI bridge to the Rust engine (librustengine.so, packaged in
/// jniLibs). State is authoritative in Rust; Swift only reads results.
/// Loaded via dlopen so the spike needs no link-time SwiftPM integration.
final class RustEngine {
    static let shared = RustEngine()

    typealias ToggleFn = @convention(c) () -> Int32
    typealias HeartbeatFn = @convention(c) () -> Int64
    typealias VersionFn = @convention(c) () -> UnsafeMutablePointer<CChar>?
    typealias FreeFn = @convention(c) (UnsafeMutablePointer<CChar>?) -> Void

    private var toggleFn: ToggleFn?
    private var heartbeatFn: HeartbeatFn?
    private var versionFn: VersionFn?
    private var freeFn: FreeFn?
    private(set) var loadError: String?

    private init() {
        #if os(Android)
        guard let handle = dlopen("librustengine.so", RTLD_NOW) else {
            loadError = String(cString: dlerror())
            return
        }
        func sym<T>(_ name: String, as type: T.Type) -> T? {
            guard let p = dlsym(handle, name) else { return nil }
            return unsafeBitCast(p, to: T.self)
        }
        toggleFn = sym("rust_engine_toggle", as: ToggleFn.self)
        heartbeatFn = sym("rust_engine_heartbeat", as: HeartbeatFn.self)
        versionFn = sym("rust_engine_version", as: VersionFn.self)
        freeFn = sym("rust_engine_free_string", as: FreeFn.self)
        if toggleFn == nil || heartbeatFn == nil || versionFn == nil {
            loadError = "rust symbols missing"
        }
        #else
        loadError = "Rust engine is Android-only in this spike"
        #endif
    }

    var isLoaded: Bool { loadError == nil }

    func toggle() -> Bool { (toggleFn?() ?? 0) != 0 }
    func heartbeat() -> Int64 { heartbeatFn?() ?? -1 }

    func version() -> String {
        guard let versionFn, let ptr = versionFn() else { return "unavailable" }
        defer { freeFn?(ptr) }
        return String(cString: ptr)
    }
}
