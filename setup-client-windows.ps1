# Workstation SSH Client Setup - Windows
# Run this in PowerShell on any Windows machine to connect to your workstation

Write-Host "=== Workstation SSH Client Setup ===" -ForegroundColor Cyan

# 1. Download cloudflared
$cloudflaredPath = "$env:USERPROFILE\cloudflared.exe"
if (-not (Test-Path $cloudflaredPath)) {
    Write-Host "Downloading cloudflared..." -ForegroundColor Yellow
    Invoke-WebRequest -Uri "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe" -OutFile $cloudflaredPath -UseBasicParsing
    Write-Host "Downloaded to $cloudflaredPath" -ForegroundColor Green
} else {
    Write-Host "cloudflared already exists at $cloudflaredPath" -ForegroundColor Green
}

# 2. Add to PATH if not already there
$userPath = [System.Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath -notlike "*$env:USERPROFILE*") {
    [System.Environment]::SetEnvironmentVariable("Path", "$userPath;$env:USERPROFILE", "User")
    $env:Path += ";$env:USERPROFILE"
    Write-Host "Added to PATH" -ForegroundColor Green
}

# 3. Generate SSH key if needed
$keyPath = "$env:USERPROFILE\.ssh\id_ed25519"
if (-not (Test-Path $keyPath)) {
    Write-Host "Generating SSH key..." -ForegroundColor Yellow
    ssh-keygen -t ed25519 -f $keyPath -N '""'
    Write-Host "SSH key generated" -ForegroundColor Green
} else {
    Write-Host "SSH key already exists" -ForegroundColor Green
}

# 4. Configure SSH
$sshConfigPath = "$env:USERPROFILE\.ssh\config"
$sshDir = "$env:USERPROFILE\.ssh"
if (-not (Test-Path $sshDir)) { New-Item -ItemType Directory -Path $sshDir -Force | Out-Null }

$existingConfig = if (Test-Path $sshConfigPath) { Get-Content $sshConfigPath -Raw } else { "" }
if ($existingConfig -notlike "*Host workstation*") {
    $configEntry = @"

Host workstation
    HostName ssh.balkandevops.com
    User igjako
    ProxyCommand $cloudflaredPath access ssh --hostname %h
"@
    Add-Content -Path $sshConfigPath -Value $configEntry
    Write-Host "SSH config added" -ForegroundColor Green
} else {
    Write-Host "SSH config already exists" -ForegroundColor Green
}

# 5. Show public key to copy to server
Write-Host ""
Write-Host "=== SETUP COMPLETE ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "Your public key (copy this to the server):" -ForegroundColor Yellow
Write-Host ""
Get-Content "$keyPath.pub"
Write-Host ""
Write-Host "To add it to the server, run on the server:" -ForegroundColor Yellow
Write-Host "echo '<paste-key-here>' >> ~/.ssh/authorized_keys"
Write-Host ""
Write-Host "Then connect with: ssh workstation" -ForegroundColor Cyan
