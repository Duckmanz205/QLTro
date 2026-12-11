# Script export/import và backup/restore MongoDB

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$RootDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$BackupDir = Join-Path $RootDir "scripts\_backup\mongodb"
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

$MongoUri = "mongodb://admin:adminpassword@localhost:27017/TroSmartDB?authSource=admin"
$MongoAuthArgs = @("--username", "admin", "--password", "adminpassword", "--authenticationDatabase", "admin")

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "IMPORT / EXPORT & BACKUP / RESTORE (MONGODB)" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# Export danh sách phòng ra JSON và CSV
Write-Host "`n--- Export danh sách phòng ra JSON và CSV ---" -ForegroundColor Yellow
docker exec mongodb mongoexport @MongoAuthArgs --db=TroSmartDB --collection=Phong --out=/tmp/phong_export.json --jsonArray
if ($LASTEXITCODE -ne 0) { throw "mongoexport JSON thất bại" }
docker exec mongodb mongoexport @MongoAuthArgs --db=TroSmartDB --collection=Phong --type=csv --fields="_id,MaCoSo,SoPhong,DienTich,GiaThue,TrangThai" --out=/tmp/phong_export.csv
if ($LASTEXITCODE -ne 0) { throw "mongoexport CSV thất bại" }

docker cp mongodb:/tmp/phong_export.json (Join-Path $BackupDir "phong_export.json")
docker cp mongodb:/tmp/phong_export.csv (Join-Path $BackupDir "phong_export.csv")
Write-Host "Đã lưu file export tại: $BackupDir"

# Import file JSON vào collection mới để đối chiếu số lượng
Write-Host "`n--- Import JSON và đối chiếu số bản ghi ---" -ForegroundColor Yellow
docker exec mongodb mongosh $MongoUri --quiet --eval "db.Phong_import_test.drop()"
docker exec mongodb mongoimport @MongoAuthArgs --db=TroSmartDB --collection=Phong_import_test --file=/tmp/phong_export.json --jsonArray
if ($LASTEXITCODE -ne 0) { throw "mongoimport thất bại" }

$origPhong = (docker exec mongodb mongosh $MongoUri --quiet --eval "print(db.Phong.countDocuments())").Trim()
$impPhong  = (docker exec mongodb mongosh $MongoUri --quiet --eval "print(db.Phong_import_test.countDocuments())").Trim()
Write-Host "Số bản ghi Phong gốc: $origPhong | Phong_import_test: $impPhong"
if ($origPhong -ne $impPhong) { throw "Số bản ghi import không khớp ($origPhong vs $impPhong)" }
docker exec mongodb mongosh $MongoUri --quiet --eval "db.Phong_import_test.drop(); db.Phong_import_test.countDocuments();" | Out-Null

# Sao lưu toàn bộ dữ liệu TroSmartDB
Write-Host "`n--- Sao lưu toàn bộ database TroSmartDB ---" -ForegroundColor Yellow
docker exec mongodb mongodump @MongoAuthArgs --db=TroSmartDB --gzip --archive=/tmp/trosmart_backup.archive.gz
if ($LASTEXITCODE -ne 0) { throw "mongodump thất bại" }
docker cp mongodb:/tmp/trosmart_backup.archive.gz (Join-Path $BackupDir "trosmart_backup.archive.gz")
Write-Host "Đã lưu archive backup: $(Join-Path $BackupDir 'trosmart_backup.archive.gz')"

# Xóa HoaDon rồi khôi phục lại từ bản sao lưu và đếm lại
Write-Host "`n--- Kiểm tra xóa HoaDon, khôi phục và đếm lại ---" -ForegroundColor Yellow
$beforeCount = (docker exec mongodb mongosh $MongoUri --quiet --eval "print(db.HoaDon.countDocuments())").Trim()
Write-Host "1) Số bản ghi HoaDon trước khi xóa: $beforeCount"

docker exec mongodb mongosh $MongoUri --quiet --eval "db.HoaDon.drop()" | Out-Null
$afterDrop = (docker exec mongodb mongosh $MongoUri --quiet --eval "print(db.HoaDon.countDocuments())").Trim()
Write-Host "2) Số bản ghi HoaDon ngay sau khi drop: $afterDrop"

docker exec mongodb mongorestore @MongoAuthArgs --gzip --archive=/tmp/trosmart_backup.archive.gz --nsInclude="TroSmartDB.HoaDon" --drop
if ($LASTEXITCODE -ne 0) { throw "mongorestore thất bại" }

$afterRestore = (docker exec mongodb mongosh $MongoUri --quiet --eval "print(db.HoaDon.countDocuments())").Trim()
Write-Host "3) Số bản ghi HoaDon sau khi restore: $afterRestore"

# Dọn file tạm trong container
docker exec mongodb rm -f /tmp/phong_export.json /tmp/phong_export.csv /tmp/trosmart_backup.archive.gz

if ($beforeCount -ne $afterRestore -or [int]$beforeCount -le 0) {
    throw "Kiểm chứng MongoDB Backup/Restore THẤT BẠI ($beforeCount vs $afterRestore)"
}
Write-Host "[PASS] Khôi phục thành công $afterRestore/$beforeCount bản ghi HoaDon!" -ForegroundColor Green
