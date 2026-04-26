#!/bin/bash

# Hyperion Linux/Cloud Setup Script
# Wows the user with a clean, automated setup process.

set -e

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  HYPERION LINUX SETUP"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 1. Check for NVIDIA Drivers
if ! command -v nvidia-smi &> /dev/null; then
    echo "❌ Error: NVIDIA drivers not detected. Please install NVIDIA drivers first."
    exit 1
fi
echo "✅ NVIDIA Drivers detected."

# 2. Check for Docker
if ! command -v docker &> /dev/null; then
    echo "📦 Installing Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    sudo usermod -aG docker $USER
    echo "✅ Docker installed. (You may need to logout and login again)"
else
    echo "✅ Docker detected."
fi

# 3. Check for NVIDIA Container Toolkit
if ! docker info | grep -q "Runtimes:.*nvidia"; then
    echo "🚀 Installing NVIDIA Container Toolkit..."
    curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg \
      && curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
        sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
        sudo tee /etc/edge/sources.list.d/nvidia-container-toolkit.list
    sudo apt-get update && sudo apt-get install -y nvidia-container-toolkit
    sudo nvidia-ctk runtime configure --runtime=docker
    sudo systemctl restart docker
    echo "✅ NVIDIA Container Toolkit installed."
else
    echo "✅ NVIDIA Container Toolkit detected."
fi

# 4. Prepare models directory
mkdir -p ./models
echo "📂 Models directory ready at ./models"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  SETUP COMPLETE!"
echo "  Run Hyperion with: docker-compose up -d"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
