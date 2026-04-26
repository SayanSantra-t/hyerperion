# Hyperion

**Lean, concurrent local LLM runtime with dynamic VRAM scaling and JIT PTX compilation.**

> A zero-bloat Ollama alternative. No cuBLAS. No CUDA Runtime. Raw metal.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    REST API (Ollama-compat)                  │
│                  /api/generate  /api/chat                    │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │ Model        │  │ Async        │  │ VRAM Traffic     │  │
│  │ Registry     │  │ Scheduler    │  │ Controller       │  │
│  │ (GGUF)       │  │ (Tokio)      │  │ (95% ceiling)    │  │
│  └──────┬───────┘  └──────┬───────┘  └────────┬─────────┘  │
│         │                 │                    │             │
│         │     ┌───────────┴────────────┐       │             │
│         │     │  C++ Lookahead Router  │       │             │
│         │     │  (CPU heuristics, FFI) │       │             │
│         │     └───────────┬────────────┘       │             │
│         │                 │                    │             │
│  ┌──────┴─────────────────┴────────────────────┴──────────┐ │
│  │           PTX JIT Compiler (TVM IR → PTX)              │ │
│  │         No cuBLAS · No CUDA Runtime · Raw PTX          │ │
│  └────────────────────────────────────────────────────────┘ │
│                                                             │
│  ┌─────────────────┐  ┌───────────────────────────────────┐ │
│  │ GPU VRAM        │  │ CPU RAM Spillover (mmap)          │ │
│  │ (Direct alloc)  │  │ (Zero-copy pre-fetch)             │ │
│  └─────────────────┘  └───────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

## Phases

### Phase 1: Core API & Registry
- Ollama-compatible REST API (`/api/generate`, `/api/chat`, `/api/tags`)
- GGUF model file parser (zero-copy mmap, v2/v3)
- Drop-in frontend compatibility (same port 11434)

### Phase 2: Dynamic VRAM Traffic Controller
- Queries GPU at startup for total available VRAM
- Enforces 95% VRAM ceiling — zero OOM crashes
- Atomic CAS-based allocation tracking
- Anonymous mmap spillover to CPU RAM when ceiling exceeded
- Async scheduler with semaphore-based backpressure (max 64 concurrent tasks)

### Phase 3: Asymmetric Lookahead Router
- C++ heuristic engine (CPU-only, compiled with -O3 -march=native)
- Predicts transformer layer activation 50ms ahead
- Features: context entropy, repetition score, positional energy
- Online learning via EMA-weighted feedback loop
- Zero-copy mmap pre-fetch hints for targeted weight loading

### Phase 4: JIT PTX Synthesizer
- TVM IR graph builder for full transformer decoder layers
- Direct PTX assembly generation (no cuBLAS/cuDNN/CUDA runtime)
- Auto-tuned tile sizes based on GPU compute capability
- FlashAttention-2 style fused attention kernel
- DashMap kernel cache for JIT compilation deduplication
- Memory bandwidth profiling for optimal block sizing

## Building

### Prerequisites
- Rust 1.75+ (nightly recommended for optimal codegen)
- C++17 compiler (MSVC/GCC/Clang)
- NVIDIA GPU drivers (for `nvidia-smi` detection)
- Optional: CUDA Toolkit (for NVRTC runtime PTX compilation)
- Optional: Apache TVM (for extended IR compilation)

### Build
```bash
cargo build --release
```

### Run
```bash
# Place .gguf model files in ./models/
cargo run --release
# Server starts on http://localhost:11434
```

### Use with any Ollama-compatible frontend
```bash
# Works with Open WebUI, Continue.dev, etc.
curl http://localhost:11434/api/generate \
  -d '{"model": "llama3", "prompt": "Hello"}'
```

## Project Structure

```
hyperion/
├── Cargo.toml              # Lean dependencies, no bloat
├── build.rs                # C++ compilation + FFI bindgen
├── src/
│   ├── main.rs             # Entry point, wires all phases
│   ├── api/
│   │   ├── routes.rs       # Axum handlers (Ollama-compat)
│   │   └── types.rs        # Request/response types
│   ├── registry/
│   │   ├── mod.rs          # Model catalog (thread-safe)
│   │   └── gguf.rs         # GGUF format parser
│   ├── memory/
│   │   ├── vram.rs         # VRAM controller (95% ceiling)
│   │   └── spill.rs        # CPU mmap spillover
│   ├── queue/
│   │   └── scheduler.rs    # Async VRAM-aware scheduler
│   ├── compute/
│   │   ├── tvm.rs          # TVM IR graph builder
│   │   └── ptx.rs          # JIT PTX compiler
│   └── ffi/
│       └── router.rs       # Rust ↔ C++ FFI wrapper
└── cpp/
    ├── router.h            # Lookahead router ABI
    ├── router.cpp          # CPU heuristic engine
    └── CMakeLists.txt      # Standalone C++ build
```

## License

MIT
