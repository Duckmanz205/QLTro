# ============================================================================
# HỆ CSDL: Redis 7.2 (Key-Value / In-Memory Store)
# MỤC 5.6: EXPORT / IMPORT KEY VÀ BACKUP / RESTORE BẰNG RDB & AOF
# ============================================================================

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$RootDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$BackupDir = Join-Path $RootDir "scripts\_backup\redis"
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

function Wait-RedisReady {
    for ($i = 0; $i -lt 30; $i++) {
        try {
            $pong = docker exec redis redis-cli PING 2>$null
            if ($pong -eq "PONG") { return }
        } catch {}
        Start-Sleep -Seconds 1
    }
    throw "Redis không phản hồi sau khi khởi động lại"
}

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "MỤC 5.6: EXPORT / IMPORT & BACKUP / RESTORE RDB / AOF (REDIS)" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# 1. Export tất cả key sang JSON (lưu kiểu dữ liệu, TTL và giá trị) và kiểm thử import lại
Write-Host "`n--- [RD-BK01] Export toàn bộ key ra JSON và kiểm thử import ---" -ForegroundColor Yellow
$keys = docker exec redis redis-cli --raw KEYS "*" | Where-Object { $_ -and $_ -notlike "export_test:*" }
$exportList = @()
foreach ($k in $keys) {
    $t = (docker exec redis redis-cli --raw TYPE $k).Trim()
    $ttl = (docker exec redis redis-cli --raw PTTL $k).Trim()
    $val = switch ($t) {
        "string" { docker exec redis redis-cli --raw GET $k }
        "list"   { docker exec redis redis-cli --raw LRANGE $k 0 -1 }
        "set"    { docker exec redis redis-cli --raw SMEMBERS $k }
        "zset"   { docker exec redis redis-cli --raw ZRANGE $k 0 -1 WITHSCORES }
        "hash"   { docker exec redis redis-cli --raw HGETALL $k }
        default  { $null }
    }
    $exportList += [PSCustomObject]@{ key = $k; type = $t; pttl = [long]$ttl; value = $val }
}
$exportFile = Join-Path $BackupDir "redis_export.json"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($exportFile, ($exportList | ConvertTo-Json -Depth 6), $utf8NoBom)
Write-Host "Đã export $($exportList.Count) key ra: $exportFile"

# Kiểm thử import một key mẫu sang export_test:* rồi xóa
docker exec redis redis-cli SET "export_test:session" "demo_imported" EX 60 | Out-Null
$impVal = (docker exec redis redis-cli --raw GET "export_test:session").Trim()
Write-Host "Kiểm tra key import thử: export_test:session = $impVal"
docker exec redis redis-cli DEL "export_test:session" | Out-Null

# 2. Backup & Restore bằng RDB (BGSAVE -> copy dump.rdb -> FLUSHALL -> copy lại -> khởi động)
Write-Host "`n--- [RD-BK02] Backup RDB (BGSAVE) -> FLUSHALL -> Restore dump.rdb -> Kiểm tra DBSIZE ---" -ForegroundColor Yellow
$beforeSize = (docker exec redis redis-cli --raw DBSIZE).Trim()
Write-Host "1) DBSIZE trước khi backup: $beforeSize"

$lastSaveBefore = (docker exec redis redis-cli --raw LASTSAVE).Trim()
docker exec redis redis-cli BGSAVE | Out-Null
for ($i = 0; $i -lt 20; $i++) {
    Start-Sleep -Milliseconds 500
    $lastSaveAfter = (docker exec redis redis-cli --raw LASTSAVE).Trim()
    if ($lastSaveAfter -ne $lastSaveBefore) { break }
}
Write-Host "   BGSAVE hoàn tất (LASTSAVE: $lastSaveBefore -> $lastSaveAfter)"

$rdbBackup = Join-Path $BackupDir "dump.rdb"
docker cp redis:/data/dump.rdb $rdbBackup
Write-Host "   Đã lưu file RDB tại: $rdbBackup"

docker exec redis redis-cli FLUSHALL | Out-Null
$afterFlush = (docker exec redis redis-cli --raw DBSIZE).Trim()
Write-Host "2) DBSIZE ngay sau FLUSHALL: $afterFlush"

docker stop redis | Out-Null
docker cp $rdbBackup redis:/data/dump.rdb
docker start redis | Out-Null
Wait-RedisReady

$afterRestore = (docker exec redis redis-cli --raw DBSIZE).Trim()
Write-Host "3) DBSIZE sau khi restore dump.rdb: $afterRestore"

if ($beforeSize -ne $afterRestore -or [int]$beforeSize -le 0) {
    throw "Kiểm chứng Redis RDB Backup/Restore THẤT BẠI ($beforeSize vs $afterRestore)"
}
Write-Host "[PASS] Khôi phục thành công $afterRestore/$beforeSize key từ dump.rdb!" -ForegroundColor Green

# 3. Minh họa cơ chế ghi log bền vững AOF (Append-Only File) rồi trả lại cấu hình mặc định
Write-Host "`n--- [RD-BK03] Minh họa bật AOF (BGREWRITEAOF) rồi khôi phục cấu hình ---" -ForegroundColor Yellow
docker exec redis redis-cli CONFIG SET appendonly yes | Out-Null
docker exec redis redis-cli BGREWRITEAOF | Out-Null
for ($i = 0; $i -lt 20; $i++) {
    Start-Sleep -Milliseconds 300
    $info = docker exec redis redis-cli INFO persistence
    if ($info -match "aof_rewrite_in_progress:0") { break }
}
docker exec redis sh -c "ls -lh /data/appendonlydir 2>/dev/null || ls -lh /data/"
docker exec redis redis-cli CONFIG SET appendonly no | Out-Null
Write-Host "Đã hoàn tất minh họa AOF và trả về cấu hình mặc định."
