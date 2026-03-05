# WorkStation

Remote access to a home Ubuntu Server LTS workstation via Cloudflare Tunnel — no port forwarding, no public IP needed.

## Architecture

```
Client (anywhere) → ssh.balkandevops.com → Cloudflare Edge → cloudflared tunnel → localhost:22
```

- **Server:** Ubuntu 24.04 LTS (precision5540, i7, 16GB RAM, 500GB SSD)
- **Tunnel:** Cloudflare Tunnel (outbound-only, zero open ports)
- **Access:** SSH + VS Code Remote-SSH

---

## Quick Start (New Device)

### Windows

```powershell
# Option 1: Run the setup script
powershell -ExecutionPolicy Bypass -File setup-client-windows.ps1

# Option 2: Manual
Invoke-WebRequest -Uri "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe" -OutFile "$env:USERPROFILE\cloudflared.exe"
```

### macOS / Linux

```bash
# Option 1: Run the setup script
bash setup-client-unix.sh

# Option 2: Manual
# macOS
brew install cloudflared

# Ubuntu/Debian
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | sudo tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null
echo "deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/cloudflared.list
sudo apt update && sudo apt install -y cloudflared
```

### SSH Config

Add this to `~/.ssh/config` (Linux/macOS) or `C:\Users\<you>\.ssh\config` (Windows):

```
Host workstation
    HostName ssh.balkandevops.com
    User igjako
    ProxyCommand cloudflared access ssh --hostname %h
```

> **Windows:** Use the full path to cloudflared in ProxyCommand:
> `ProxyCommand C:\Users\<you>\cloudflared.exe access ssh --hostname %h`

### SSH Key

Generate a key if you don't have one:

```bash
ssh-keygen -t ed25519
```

Then add your public key to the server. From a device that already has access:

```bash
ssh workstation "echo '<your-public-key>' >> ~/.ssh/authorized_keys"
```

### Connect

```bash
ssh workstation
```

---

## VS Code Remote-SSH

1. Install the **Remote - SSH** extension in VS Code
2. `Ctrl+Shift+P` → **Remote-SSH: Connect to Host** → `workstation`
3. You're now editing directly on the server

---

## Server Setup (Already Done)

For reference, here's what's running on the server:

### Cloudflare Tunnel

```bash
# Installed as systemd service
sudo systemctl status cloudflared

# Config at /etc/cloudflared/config.yml
# Tunnel: workstation (01379da7-03d8-4bcc-b6f7-ffd4677adfa9)
# Routes: ssh.balkandevops.com → ssh://localhost:22
```

### Services Running

| Service       | Status                        |
|---------------|-------------------------------|
| SSH (sshd)    | Enabled, port 22              |
| cloudflared   | Enabled, systemd service      |
| k3s           | Running with workloads        |

### Useful Server Commands

```bash
# Check tunnel status
sudo systemctl status cloudflared

# View tunnel logs
sudo journalctl -u cloudflared -f

# Restart tunnel
sudo systemctl restart cloudflared

# List tunnel connections
cloudflared tunnel info workstation
```

---

## Security

- **No open ports** — Cloudflare Tunnel is outbound-only
- **SSH key authentication** — password auth can be disabled
- **Cloudflare Access** (optional) — add email OTP or SSO via Zero Trust dashboard

### Harden Further (Optional)

```bash
# Disable password auth (key-only)
sudo sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sudo systemctl restart sshd
```

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `connection refused` | Check `sudo systemctl status cloudflared` on server |
| `Permission denied (publickey)` | Your SSH key isn't in `~/.ssh/authorized_keys` on the server |
| `ProxyCommand not found` | Use full path to cloudflared in SSH config |
| Tunnel goes down after reboot | Verify: `sudo systemctl is-enabled cloudflared` |
| Slow connection | Normal latency is ~20-50ms overhead via Cloudflare edge |

---

## Files

| File | Description |
|---|---|
| `setup-client-windows.ps1` | One-click setup for Windows clients |
| `setup-client-unix.sh` | One-click setup for macOS/Linux clients |
| `README.md` | This file |
