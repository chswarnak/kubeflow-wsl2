# Docker Engine on WSL2 (No Docker Desktop)

## Why not Docker Desktop?
Docker Desktop requires a license for commercial use and adds overhead.
Docker Engine runs natively inside Ubuntu WSL2 — lighter, faster, free.

## Installation

### 1. Remove any old packages
```bash
sudo apt-get remove docker docker-engine docker.io containerd runc
```

### 2. Set up Docker's official apt repository
```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg

sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

### 3. Install Docker Engine
```bash
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

### 4. Start Docker
```bash
sudo service docker start
```

### 5. Add your user to docker group
```bash
sudo usermod -aG docker $USER
newgrp docker
```

### 6. Auto-start Docker on WSL launch
Add to your `~/.bashrc`:
```bash
if service docker status 2>&1 | grep -q "not running"; then
  sudo service docker start
fi
```

Then:
```bash
source ~/.bashrc
```

### 7. Verify
```bash
docker run hello-world
```

## Optional: Enable systemd (Ubuntu 22.04+)
```bash
sudo nano /etc/wsl.conf
```
Add:
```ini
[boot]
systemd=true
```
Restart WSL from PowerShell: `wsl --shutdown`
