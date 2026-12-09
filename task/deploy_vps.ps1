<#
.SYNOPSIS
    Tu dong cai dat va trien khai TroSmart (4 NoSQL DBs + PhongTroAPI + Tailscale + systemd) len VPS Ubuntu moi.
.EXAMPLE
    .\task\deploy_vps.ps1 -VpsHost 103.x.x.x
.EXAMPLE
    .\task\deploy_vps.ps1 -VpsHost 103.x.x.x -SshKeyPath C:\Users\MsVy\.ssh\id_ed25519
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$VpsHost,

    [string]$VpsUser = "root",

    [string]$SshKeyPath = ""
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $RepoRoot

Write-Host "=== [1/4] Kiem tra thu muc du an ===" -ForegroundColor Cyan
if (-not (Test-Path "docker-compose.yml") -or -not (Test-Path "PhongTroAPI\PhongTroAPI\PhongTroAPI.csproj")) {
    throw "Khong tim thay docker-compose.yml hoac PhongTroAPI trong $RepoRoot"
}
if (-not (Test-Path "PhongTroAPI\PhongTroAPI\SeedData\Data\TaiKhoan.json")) {
    Write-Warning "Chua thay PhongTroAPI\PhongTroAPI\SeedData\Data\TaiKhoan.json - DB co the se khong co du lieu mau!"
}

$SshCommonArgs = @("-o", "StrictHostKeyChecking=accept-new")
if ($SshKeyPath -ne "") {
    if (-not (Test-Path $SshKeyPath)) {
        throw "Khong tim thay SSH key: $SshKeyPath"
    }
    $SshCommonArgs += @("-i", $SshKeyPath)
}

$ArchivePath = Join-Path $PSScriptRoot "qltro-backend.tar.gz"
if (Test-Path $ArchivePath) {
    Remove-Item $ArchivePath -Force
}

Write-Host "=== [2/4] Dong goi va gui code len $VpsUser@$VpsHost ===" -ForegroundColor Cyan
tar --exclude="PhongTroAPI/PhongTroAPI/bin" --exclude="PhongTroAPI/PhongTroAPI/obj" -czf $ArchivePath docker-compose.yml PhongTroAPI
if ($LASTEXITCODE -ne 0) { throw "Nen file tar that bai!" }

$RemoteTarget = "${VpsUser}@${VpsHost}"
& scp @SshCommonArgs $ArchivePath "${RemoteTarget}:~/qltro-backend.tar.gz"
if ($LASTEXITCODE -ne 0) {
    Remove-Item $ArchivePath -Force -ErrorAction SilentlyContinue
    throw "Upload scp len VPS that bai!"
}
Remove-Item $ArchivePath -Force -ErrorAction SilentlyContinue

Write-Host "=== [3/4] Cai dat Docker, .NET 8, Tailscale, 4 DB va systemd tren VPS ===" -ForegroundColor Cyan
$RemoteScript = @'
set -e
export DEBIAN_FRONTEND=noninteractive
export PATH="/snap/bin:$PATH"

echo "--> 1. Giai phong apt lock neu dang cap nhat nen..."
systemctl stop unattended-upgrades apt-daily.service apt-daily-upgrade.service 2>/dev/null || true
dpkg --configure -a || true

echo "--> 2. Cau hinh vm.max_map_count va Swap 2GB..."
CUR_MAP=$(sysctl -n vm.max_map_count)
if [ "$CUR_MAP" -lt 262144 ]; then
  grep -q "^vm.max_map_count=" /etc/sysctl.conf && sed -i 's/^vm.max_map_count=.*/vm.max_map_count=262144/' /etc/sysctl.conf || echo "vm.max_map_count=262144" >> /etc/sysctl.conf
  sysctl -w vm.max_map_count=262144
fi

if [ "$(swapon --show | wc -l)" -eq 0 ] && [ ! -f /swapfile ]; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

echo "--> 3. Cai dat curl, tmux, ufw..."
apt-get -o DPkg::Lock::Timeout=180 update
apt-get -o DPkg::Lock::Timeout=180 install -y curl tmux ufw

if ! command -v docker >/dev/null 2>&1; then
  echo "--> 4. Cai dat Docker..."
  curl -fsSL https://get.docker.com | sh
fi

if ! dotnet --list-sdks 2>/dev/null | grep -q "^8\.0\."; then
  echo "--> 5. Cai dat .NET 8.0 SDK..."
  if apt-cache show dotnet-sdk-8.0 >/dev/null 2>&1; then
    apt-get -o DPkg::Lock::Timeout=180 install -y dotnet-sdk-8.0
  else
    snap install dotnet-sdk --classic --channel=8.0/stable
    snap alias dotnet-sdk.dotnet dotnet || true
  fi
fi

if ! command -v tailscale >/dev/null 2>&1; then
  echo "--> 6. Cai dat Tailscale..."
  curl -fsSL https://tailscale.com/install.sh | sh || apt-get -o DPkg::Lock::Timeout=180 install -y tailscale tailscale-archive-keyring
fi

if ! tailscale status >/dev/null 2>&1; then
  echo "--> Hay mo link Tailscale ben duoi tren trinh duyet de xac nhan VPS nay:"
  tailscale up --ssh
else
  tailscale set --ssh || true
fi

TS_IP=$(tailscale ip -4 | head -n 1)

echo "--> 7. Bat Firewall (chi cho SSH va Tailscale)..."
ufw allow 22/tcp >/dev/null 2>&1 || true
ufw allow in on tailscale0 >/dev/null 2>&1 || true
ufw --force enable

echo "--> 8. Giai nen code va bat 4 NoSQL containers..."
rm -rf ~/QLTro
mkdir -p ~/QLTro
tar -xzf ~/qltro-backend.tar.gz -C ~/QLTro
cd ~/QLTro
docker compose up -d

echo "--> 9. Cho 4 DB khoi dong xong..."
for i in $(seq 1 45); do
  ES_OK=0; NEO_OK=0; REDIS_OK=0; MONGO_OK=0
  curl -sf http://localhost:9200 >/dev/null 2>&1 && ES_OK=1
  curl -sf http://localhost:7474 >/dev/null 2>&1 && NEO_OK=1
  docker exec redis redis-cli ping 2>/dev/null | grep -q PONG && REDIS_OK=1
  docker exec mongodb mongosh -u admin -p adminpassword --authenticationDatabase admin --eval "db.adminCommand('ping')" --quiet >/dev/null 2>&1 && MONGO_OK=1
  echo "    Kiem tra lan $i: ES=$ES_OK NEO=$NEO_OK REDIS=$REDIS_OK MONGO=$MONGO_OK"
  if [ "$ES_OK" -eq 1 ] && [ "$NEO_OK" -eq 1 ] && [ "$REDIS_OK" -eq 1 ] && [ "$MONGO_OK" -eq 1 ]; then
    break
  fi
  sleep 4
done

if [ "$ES_OK" -ne 1 ] || [ "$NEO_OK" -ne 1 ] || [ "$REDIS_OK" -ne 1 ] || [ "$MONGO_OK" -ne 1 ]; then
  echo "LOI: Mot trong 4 DB chua san sang!"
  docker compose logs --tail=30
  exit 1
fi

echo "--> 10. Build PhongTroAPI va tao systemd service..."
DOTNET_BIN=$(command -v dotnet)
cd ~/QLTro/PhongTroAPI/PhongTroAPI
$DOTNET_BIN restore
$DOTNET_BIN build

cat << EOF > /etc/systemd/system/trosmart-api.service
[Unit]
Description=TroSmart PhongTroAPI ASP.NET Core 8 Service
After=network-online.target docker.service
Wants=network-online.target docker.service
StartLimitIntervalSec=0

[Service]
Type=simple
User=root
WorkingDirectory=/root/QLTro/PhongTroAPI/PhongTroAPI
Environment=HOME=/root
Environment=DOTNET_CLI_HOME=/root
Environment=ASPNETCORE_ENVIRONMENT=Development
Environment=ASPNETCORE_URLS=http://0.0.0.0:5137
ExecStart=${DOTNET_BIN} /root/QLTro/PhongTroAPI/PhongTroAPI/bin/Debug/net8.0/PhongTroAPI.dll
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now trosmart-api.service

for i in $(seq 1 20); do
  if curl -sf http://localhost:5137/swagger/index.html >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

echo ""
echo "========================================================="
echo " HOAN TAT TRIET DE TREN VPS MOI!"
echo " Tailscale IP : ${TS_IP}"
echo " Swagger      : http://${TS_IP}:5137/swagger"
echo " MongoDB      : mongodb://admin:adminpassword@${TS_IP}:27017/?authSource=admin"
echo " Redis        : ${TS_IP}:6379"
echo " Neo4j        : http://${TS_IP}:7474 (neo4j / adminpassword)"
echo " Elasticsearch: http://${TS_IP}:9200"
echo "---------------------------------------------------------"
echo " Lenh chay Flutter len Samsung:"
echo "   cd trosmart"
echo "   flutter run --dart-define=API_HOST=${TS_IP}"
echo "========================================================="
'@

$RemoteScriptUnix = $RemoteScript.Replace("`r`n", "`n")
$RemoteScriptUnix | & ssh @SshCommonArgs $RemoteTarget "bash -s"
if ($LASTEXITCODE -ne 0) {
    throw "Cai dat tren VPS that bai voi ma loi $LASTEXITCODE"
}

Write-Host "=== [4/4] Xong! Hay kiem tra thong tin ket noi o tren ===" -ForegroundColor Green
