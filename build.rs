// build.rs — Compiles C++ lookahead router and generates FFI bindings.
// No CUDA runtime is linked. We use raw driver API (libcuda) only.

use std::env;
use std::path::PathBuf;

fn main() {
    // ---------------------------------------------------------------
    // 1. Compile the C++ Asymmetric Lookahead Router
    // ---------------------------------------------------------------
    cc::Build::new()
        .cpp(true)
        .file("cpp/router.cpp")
        .flag_if_supported("-std=c++17")
        .flag_if_supported("-O3")
        .flag_if_supported("-march=native")
        .flag_if_supported("-fno-exceptions") // lean binary
        .flag_if_supported("-fno-rtti")
        .include("cpp")
        .compile("hyperion_router");

    // ---------------------------------------------------------------
    // 2. (Bindgen step removed - using manual FFI definitions in Rust)
    // ---------------------------------------------------------------

    // ---------------------------------------------------------------
    // 3. Link directives
    // ---------------------------------------------------------------
    // Link against the CUDA Driver API (NOT the runtime API).
    println!("cargo:rustc-link-search=native=C:/Program Files/NVIDIA GPU Computing Toolkit/CUDA/v13.0/lib/x64");
    println!("cargo:rustc-link-lib=dylib=cuda");
    println!("cargo:rustc-link-lib=dylib=nvrtc"); // for PTX JIT

    // Re-run if C++ sources change.
    println!("cargo:rerun-if-changed=cpp/router.h");
    println!("cargo:rerun-if-changed=cpp/router.cpp");
}
