# ============================================================================
# HỆ CSDL: Neo4j 5.12 (Graph Database)
# MỤC 5.6: EXPORT / IMPORT CSV VÀ BACKUP / RESTORE DỮ LIỆU ĐỒ THỊ
# ============================================================================

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$RootDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$BackupDir = Join-Path $RootDir "scripts\_backup\neo4j"
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

function Wait-Neo4jReady {
    for ($i = 0; $i -lt 45; $i++) {
        try {
            $null = docker exec neo4j cypher-shell -u neo4j -p adminpassword "RETURN 1;" 2>$null
            if ($LASTEXITCODE -eq 0) { return }
        } catch {}
        Start-Sleep -Seconds 2
    }
    throw "Neo4j không phản hồi sau khi khởi động lại"
}

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "MỤC 5.6: EXPORT / LOAD CSV & DUMP / LOAD (NEO4J)" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# 1. Export danh sách :Phong ra CSV và nạp thử qua LOAD CSV
Write-Host "`n--- [NJ-BK01] Export :Phong ra CSV và kiểm thử LOAD CSV ---" -ForegroundColor Yellow
$exportCypher = "MATCH (p:Phong)-[:THUOC]->(c:CoSo) RETURN p.id AS id, p.soPhong AS soPhong, p.giaThue AS giaThue, p.dienTich AS dienTich, p.trangThai AS trangThai, c.id AS maCoSo ORDER BY p.id;"
$rawLines = docker exec neo4j cypher-shell -u neo4j -p adminpassword --format plain $exportCypher
if ($LASTEXITCODE -ne 0) { throw "Export Neo4j thất bại" }

$cleanCsvLines = $rawLines | ForEach-Object { ($_ -replace ',\s+', ',').Trim() } | Where-Object { $_ -ne "" }
$csvPath = Join-Path $BackupDir "phong_export.csv"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($csvPath, $cleanCsvLines, $utf8NoBom)
Write-Host "Đã lưu file CSV export: $csvPath ($($cleanCsvLines.Count - 1) bản ghi)"

docker cp $csvPath neo4j:/var/lib/neo4j/import/phong_export.csv
docker exec neo4j cypher-shell -u neo4j -p adminpassword "MATCH (n:PhongImportTest) DETACH DELETE n;" | Out-Null
$loadCypher = @"
LOAD CSV WITH HEADERS FROM 'file:///phong_export.csv' AS row
CREATE (:PhongImportTest {
  id: toInteger(row.id),
  soPhong: row.soPhong,
  giaThue: toFloat(row.giaThue),
  dienTich: toFloat(row.dienTich),
  trangThai: row.trangThai,
  maCoSo: toInteger(row.maCoSo)
});
"@
docker exec neo4j cypher-shell -u neo4j -p adminpassword $loadCypher | Out-Null
$origPhong = (docker exec neo4j cypher-shell -u neo4j -p adminpassword --format plain "MATCH (p:Phong) RETURN count(p) AS c;" | Where-Object { $_ -match '^\s*\d+\s*$' } | Select-Object -Last 1).Trim()
$impPhong  = (docker exec neo4j cypher-shell -u neo4j -p adminpassword --format plain "MATCH (p:PhongImportTest) RETURN count(p) AS c;" | Where-Object { $_ -match '^\s*\d+\s*$' } | Select-Object -Last 1).Trim()
Write-Host "Số nút Phong gốc: $origPhong | PhongImportTest (LOAD CSV): $impPhong"
docker exec neo4j cypher-shell -u neo4j -p adminpassword "MATCH (n:PhongImportTest) DETACH DELETE n;" | Out-Null
if ($origPhong -ne $impPhong) { throw "LOAD CSV không khớp số lượng nút ($origPhong vs $impPhong)" }

# 2. Backup & Restore bằng neo4j-admin database dump / load
Write-Host "`n--- [NJ-BK02] Dump toàn bộ DB -> Xóa toàn bộ đồ thị -> Load lại -> Đếm lại ---" -ForegroundColor Yellow
$beforeNodes = (docker exec neo4j cypher-shell -u neo4j -p adminpassword --format plain "MATCH (n) RETURN count(n) AS c;" | Where-Object { $_ -match '^\s*\d+\s*$' } | Select-Object -Last 1).Trim()
$beforeRels  = (docker exec neo4j cypher-shell -u neo4j -p adminpassword --format plain "MATCH ()-[r]->() RETURN count(r) AS c;" | Where-Object { $_ -match '^\s*\d+\s*$' } | Select-Object -Last 1).Trim()
Write-Host "1) Trước backup: $beforeNodes nút, $beforeRels quan hệ"

Write-Host "   Đang dừng container neo4j để chạy neo4j-admin database dump..."
docker stop neo4j | Out-Null
docker run --rm --volumes-from neo4j -v "${BackupDir}:/backups" neo4j:5.12.0 neo4j-admin database dump neo4j --to-path=/backups --overwrite-destination=true
if ($LASTEXITCODE -ne 0) {
    docker start neo4j | Out-Null
    throw "neo4j-admin database dump thất bại"
}
docker start neo4j | Out-Null
Wait-Neo4jReady
Write-Host "   Đã tạo file dump: $(Join-Path $BackupDir 'neo4j.dump')"

# Xóa toàn bộ nút và quan hệ để kiểm chứng restore
docker exec neo4j cypher-shell -u neo4j -p adminpassword "MATCH (n) DETACH DELETE n;" | Out-Null
$afterDelNodes = (docker exec neo4j cypher-shell -u neo4j -p adminpassword --format plain "MATCH (n) RETURN count(n) AS c;" | Where-Object { $_ -match '^\s*\d+\s*$' } | Select-Object -Last 1).Trim()
Write-Host "2) Sau khi xóa toàn bộ đồ thị: $afterDelNodes nút"

Write-Host "   Đang dừng container neo4j để chạy neo4j-admin database load..."
docker stop neo4j | Out-Null
docker run --rm --volumes-from neo4j -v "${BackupDir}:/backups" neo4j:5.12.0 sh -c "neo4j-admin database load neo4j --from-path=/backups --overwrite-destination=true && chown -R neo4j:neo4j /data"
if ($LASTEXITCODE -ne 0) {
    docker start neo4j | Out-Null
    throw "neo4j-admin database load thất bại"
}
docker start neo4j | Out-Null
Wait-Neo4jReady

$afterRestoreNodes = (docker exec neo4j cypher-shell -u neo4j -p adminpassword --format plain "MATCH (n) RETURN count(n) AS c;" | Where-Object { $_ -match '^\s*\d+\s*$' } | Select-Object -Last 1).Trim()
$afterRestoreRels  = (docker exec neo4j cypher-shell -u neo4j -p adminpassword --format plain "MATCH ()-[r]->() RETURN count(r) AS c;" | Where-Object { $_ -match '^\s*\d+\s*$' } | Select-Object -Last 1).Trim()
Write-Host "3) Sau khi restore: $afterRestoreNodes nút, $afterRestoreRels quan hệ"

if ($beforeNodes -ne $afterRestoreNodes -or $beforeRels -ne $afterRestoreRels -or [int]$beforeNodes -le 0) {
    throw "Kiểm chứng Neo4j Dump/Load THẤT BẠI ($beforeNodes/$beforeRels vs $afterRestoreNodes/$afterRestoreRels)"
}
Write-Host "[PASS] Khôi phục thành công $afterRestoreNodes nút và $afterRestoreRels quan hệ!" -ForegroundColor Green
