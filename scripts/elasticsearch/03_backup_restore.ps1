# ============================================================================
# HỆ CSDL: Elasticsearch 8.10 (Search & Analytics Engine)
# MỤC 5.6: IMPORT / EXPORT, REINDEX VÀ SNAPSHOT / RESTORE
# ============================================================================

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

. (Join-Path $PSScriptRoot "_es_helper.ps1")

$RootDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$BackupDir = Join-Path $RootDir "scripts\_backup\elasticsearch"
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "MỤC 5.6: IMPORT / EXPORT, REINDEX & SNAPSHOT / RESTORE (ELASTICSEARCH)" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# 1. Export toàn bộ index phong_search ra file NDJSON và kiểm thử _bulk import lại
Write-Host "`n--- [ES-BK01] Export phong_search ra NDJSON và _bulk import sang index kiểm thử ---" -ForegroundColor Yellow
$searchRes = Invoke-Es -Method POST -Path "/phong_search/_search" -Body '{"size":1000,"query":{"match_all":{}}}' -Quiet
$ndLines = New-Object System.Collections.Generic.List[string]
foreach ($hit in $searchRes.hits.hits) {
    $meta = @{ index = @{ _index = "phong_search_import_test"; _id = $hit._id } } | ConvertTo-Json -Compress
    $src  = $hit._source | ConvertTo-Json -Compress -Depth 6
    $ndLines.Add($meta)
    $ndLines.Add($src)
}
$exportFile = Join-Path $BackupDir "phong_search_export.ndjson"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($exportFile, ($ndLines -join "`n") + "`n", $utf8NoBom)
Write-Host "Đã export $($searchRes.hits.hits.Count) bản ghi ra: $exportFile"

try { Invoke-Es -Method DELETE -Path "/phong_search_import_test" -Quiet | Out-Null } catch {}
$bulkImport = Invoke-Es -Method POST -Path "/_bulk" -BodyFile $exportFile -NdJson -Quiet
if ($bulkImport.errors) { throw "_bulk import vào phong_search_import_test có lỗi" }
Invoke-Es -Method POST -Path "/phong_search_import_test/_refresh" -Quiet | Out-Null

$origCount = (Invoke-Es -Method GET -Path "/phong_search/_count" -Quiet).count
$impCount  = (Invoke-Es -Method GET -Path "/phong_search_import_test/_count" -Quiet).count
Write-Host "Số bản ghi phong_search: $origCount | phong_search_import_test: $impCount"
if ($origCount -ne $impCount) { throw "Import NDJSON không khớp số lượng" }
Invoke-Es -Method DELETE -Path "/phong_search_import_test" -Quiet | Out-Null

# 2. Sao chép chỉ mục nhanh bằng _reindex
Write-Host "`n--- [ES-BK02] Sao chép chỉ mục phong_search -> phong_search_clone bằng _reindex ---" -ForegroundColor Yellow
try { Invoke-Es -Method DELETE -Path "/phong_search_clone" -Quiet | Out-Null } catch {}
Invoke-Es -Method POST -Path "/_reindex?wait_for_completion=true" -Body '{"source":{"index":"phong_search"},"dest":{"index":"phong_search_clone"}}' -Quiet | Out-Null
Invoke-Es -Method POST -Path "/phong_search_clone/_refresh" -Quiet | Out-Null
$cloneCount = (Invoke-Es -Method GET -Path "/phong_search_clone/_count" -Quiet).count
Write-Host "Số bản ghi phong_search_clone sau _reindex: $cloneCount"
Invoke-Es -Method DELETE -Path "/phong_search_clone" -Quiet | Out-Null

# 3. Đăng ký snapshot repository, tạo snapshot, xóa index hoa_don_analytics -> restore -> đếm lại
Write-Host "`n--- [ES-BK03] Snapshot & Restore: xóa hoa_don_analytics -> khôi phục -> đếm lại ---" -ForegroundColor Yellow
docker exec -u 0 elasticsearch chown -R 1000:0 /usr/share/elasticsearch/backup
if ($LASTEXITCODE -ne 0) { throw "Không thể cấp quyền thư mục backup trong container Elasticsearch" }

Invoke-Es -Method PUT -Path "/_snapshot/trosmart_backup" -Body '{"type":"fs","settings":{"location":"/usr/share/elasticsearch/backup"}}' -Quiet | Out-Null
try { Invoke-Es -Method DELETE -Path "/_snapshot/trosmart_backup/snap_trosmart" -Quiet | Out-Null } catch {}

$snapPayload = '{"indices":"phong_search,hoa_don_analytics,co_so_geo","ignore_unavailable":true,"include_global_state":false}'
$snapRes = Invoke-Es -Method PUT -Path "/_snapshot/trosmart_backup/snap_trosmart?wait_for_completion=true" -Body $snapPayload -Quiet
Write-Host "Trạng thái snapshot: $($snapRes.snapshot.state)"

$beforeHd = (Invoke-Es -Method GET -Path "/hoa_don_analytics/_count" -Quiet).count
Write-Host "1) Số bản ghi hoa_don_analytics trước khi xóa: $beforeHd"

Invoke-Es -Method DELETE -Path "/hoa_don_analytics" -Quiet | Out-Null
Write-Host "2) Đã xóa hoàn toàn index hoa_don_analytics"

Invoke-Es -Method POST -Path "/_snapshot/trosmart_backup/snap_trosmart/_restore?wait_for_completion=true" -Body '{"indices":"hoa_don_analytics"}' -Quiet | Out-Null
Invoke-Es -Method POST -Path "/hoa_don_analytics/_refresh" -Quiet | Out-Null
$afterHd = (Invoke-Es -Method GET -Path "/hoa_don_analytics/_count" -Quiet).count
Write-Host "3) Số bản ghi hoa_don_analytics sau khi restore: $afterHd"

if ($beforeHd -ne $afterHd -or [int]$beforeHd -le 0) {
    throw "Kiểm chứng Elasticsearch Snapshot/Restore THẤT BẠI ($beforeHd vs $afterHd)"
}
Write-Host "[PASS] Khôi phục thành công $afterHd/$beforeHd bản ghi hoa_don_analytics!" -ForegroundColor Green
