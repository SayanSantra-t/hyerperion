# --- Build Stage ---
FROM nvidia/cuda:12.4.1-devel-ubuntu22.04 AS builder

# Install Rust
RUN apt-get update && apt-get install -y \
    curl build-essential pkg-config libssl-dev \
    && curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
ENV PATH="/root/.cargo/bin:${PATH}"

# Create app directory
WORKDIR /app

# Copy the hyperion project files
COPY Cargo.toml build.rs /app/hyperion/
COPY src /app/hyperion/src
COPY cpp /app/hyperion/cpp
WORKDIR /app/hyperion

# Fix Windows-specific hardcoded path in build.rs for Linux build
# This DOES NOT edit the original file on the host, only the copy in the container.
RUN sed -i 's|println!("cargo:rustc-link-search=native=C:/Program Files/NVIDIA GPU Computing Toolkit/CUDA/v13.0/lib/x64");|println!("cargo:rustc-link-search=native=/usr/local/cuda/lib64/stubs");|' build.rs

# Build the project
RUN cargo build --release

# --- Runtime Stage ---
FROM nvidia/cuda:12.4.1-runtime-ubuntu22.04

WORKDIR /app

# Install necessary libraries (nvidia-smi is usually in the base image)
RUN apt-get update && apt-get install -y \
    libssl3 \
    && rm -rf /var/lib/apt/lists/*

# Copy binary from builder
COPY --from=builder /app/hyperion/target/release/hyperion /usr/local/bin/hyperion

# Create models directory
RUN mkdir -p /app/models

# Expose Ollama-compatible port
EXPOSE 11434

# Set default log level
ENV RUST_LOG=hyperion=info,tower_http=debug

# Entry point
ENTRYPOINT ["hyperion"]
