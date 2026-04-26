# Hyperion: Linux & Cloud Deployment 🚀

This directory is a **self-contained deployment package**. It includes all the necessary source code, orchestration, and environment configuration to run **Hyperion** on Linux CLI or Cloud environments, independent of the Windows project files.

## 🌟 Features
- **Containerized Build**: Multi-stage Dockerfile optimizes for size and performance.
- **Auto-Fixing FFI**: Build system automatically adapts to Linux CUDA paths without modifying original source code.
- **One-Click Deploy**: Production-ready `docker-compose` configuration.
- **Premium CLI**: Native shell wrapper for lifecycle management and interactive chat.

## 🛠️ Quick Start

### 1. Automated Setup
Run the setup script to ensure your Linux environment has the correct NVIDIA drivers and Docker runtime:
```bash
chmod +x setup.sh
./setup.sh
```

### 2. Launching the Runtime
Use the CLI wrapper to start the service:
```bash
chmod +x hyperion-cli.sh
./hyperion-cli.sh start
```

### 3. Verification
Check the status of the runtime:
```bash
./hyperion-cli.sh status
```

## 💬 Interactive Chat
Hyperion provides an Ollama-compatible API. You can chat directly from the CLI:
```bash
./hyperion-cli.sh chat llama3
```

## 📁 Model Management
Place your `.gguf` model files in the `./models` directory. They are automatically mounted into the container.

---
**Zero Bloat · Raw Metal · Linux Ready**
