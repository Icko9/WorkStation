#!/bin/bash
# Workstation SSH Client Setup - macOS / Linux
# Run: curl -fsSL <your-hosted-url>/setup.sh | bash
# Or:  bash setup-client-unix.sh

set -e
echo "=== Workstation SSH Client Setup ==="

# 1. Install cloudflared
if ! command -v cloudflared &>/dev/null; then
    echo "Installing cloudflared..."
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        if command -v brew &>/dev/null; then
            brew install cloudflared
        else
            echo "Install Homebrew first: https://brew.sh"
            exit 1
        fi
    else
        # Linux (Debian/Ubuntu)
        curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | sudo tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null
        echo "deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/cloudflared.list
        sudo apt update && sudo apt install -y cloudflared
    fi
    echo "cloudflared installed: $(cloudflared --version)"
else
    echo "cloudflared already installed: $(cloudflared --version)"
fi

# 2. Generate SSH key if needed
if [ ! -f "$HOME/.ssh/id_ed25519" ]; then
    echo "Generating SSH key..."
    ssh-keygen -t ed25519 -f "$HOME/.ssh/id_ed25519" -N ""
    echo "SSH key generated"
else
    echo "SSH key already exists"
fi

# 3. Configure SSH
mkdir -p "$HOME/.ssh"
if ! grep -q "Host workstation" "$HOME/.ssh/config" 2>/dev/null; then
    cat >> "$HOME/.ssh/config" << 'EOF'

Host workstation
    HostName ssh.balkandevops.com
    User igjako
    ProxyCommand cloudflared access ssh --hostname %h
EOF
    chmod 600 "$HOME/.ssh/config"
    echo "SSH config added"
else
    echo "SSH config already exists"
fi

# 4. Show public key
echo ""
echo "=== SETUP COMPLETE ==="
echo ""
echo "Your public key (copy this to the server):"
echo ""
cat "$HOME/.ssh/id_ed25519.pub"
echo ""
echo "To add it to the server, SSH in locally and run:"
echo "  echo '<paste-key-here>' >> ~/.ssh/authorized_keys"
echo ""
echo "Then connect with: ssh workstation"
