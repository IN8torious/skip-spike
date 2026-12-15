//! Authoritative engine state for the Skip spike.
//! Swift (Skip Fuse / SkipUI) is only the face; state lives here, in Rust,
//! behind a narrow C ABI that Swift reaches via dlopen/dlsym.

use std::ffi::CString;
use std::os::raw::c_char;
use std::sync::atomic::{AtomicBool, AtomicI64, Ordering};

static ACTIVE: AtomicBool = AtomicBool::new(false);
static HEARTBEATS: AtomicI64 = AtomicI64::new(0);

/// Toggle engine active state. Returns the new state (1 = active, 0 = idle).
#[no_mangle]
pub extern "C" fn rust_engine_toggle() -> i32 {
    let now = !ACTIVE.load(Ordering::SeqCst);
    ACTIVE.store(now, Ordering::SeqCst);
    if now { 1 } else { 0 }
}

/// Current active state (1 = active, 0 = idle).
#[no_mangle]
pub extern "C" fn rust_engine_is_active() -> i32 {
    if ACTIVE.load(Ordering::SeqCst) { 1 } else { 0 }
}

/// Increment and return the heartbeat counter. Proves state persists
/// across calls inside the Rust library, not in Swift.
#[no_mangle]
pub extern "C" fn rust_engine_heartbeat() -> i64 {
    HEARTBEATS.fetch_add(1, Ordering::SeqCst) + 1
}

/// Version string. Caller must free with rust_engine_free_string.
#[no_mangle]
pub extern "C" fn rust_engine_version() -> *mut c_char {
    CString::new("rust-engine 0.1.0 (N8toriousAi)").unwrap().into_raw()
}

/// Free a string returned by this library.
///
/// # Safety
/// `ptr` must come from rust_engine_version and be freed exactly once.
#[no_mangle]
pub unsafe extern "C" fn rust_engine_free_string(ptr: *mut c_char) {
    if !ptr.is_null() {
        drop(CString::from_raw(ptr));
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn state_round_trips() {
        let a = rust_engine_toggle();
        assert_eq!(a, rust_engine_is_active());
        let b = rust_engine_toggle();
        assert_ne!(a, b);
        let h1 = rust_engine_heartbeat();
        let h2 = rust_engine_heartbeat();
        assert_eq!(h2, h1 + 1);
    }
}
