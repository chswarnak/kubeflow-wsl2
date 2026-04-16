#!/bin/bash
# install-docker.sh — Install Docker Engine on Ubuntu WSL2 (no Docker Desktop)

set -e

echo "==> Removing old Docker packages..."
sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

echo "==> Installing dependencies..."
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg

echo "==> Adding Docker GPG key..."
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo "==> Adding Docker repository..."
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

echo "==> Installing Docker Engine..."
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "==> Starting Docker..."
sudo service docker start

echo "==> Adding user to docker group..."
sudo usermod -aG docker $USER

echo "==> Adding Docker auto-start to ~/.bashrc..."
cat >> ~/.bashrc << 'EOF'

# Auto-start Docker if not running
if service docker status 2>&1 | grep -q "not running"; then
  sudo service docker start
fi
EOF

echo "==> Verifying Docker installation..."
sudo docker run hello-world

echo ""
echo "✅ Docker installed successfully!"
echo "   Run: newgrp docker   (to apply group changes without logout)"
