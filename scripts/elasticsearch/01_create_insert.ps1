# ============================================================================
# HỆ CSDL: Elasticsearch 8.10 (Search & Analytics Engine)
# MỤC 5.2 & 5.3: TẠO INDEX, ANALYZER TIẾNG VIỆT, MAPPING VÀ NẠP DỮ LIỆU HÀNG LOẠT
# ============================================================================

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

. (Join-Path $PSScriptRoot "_es_helper.ps1")

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "MỤC 5.2 & 5.3: TẠO INDEX, MAPPING & NẠP DỮ LIỆU (ELASTICSEARCH)" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# --- [5.2] Xóa các index cũ nếu tồn tại ---
foreach ($idx in @("phong_search", "hoa_don_analytics", "co_so_geo")) {
    try {
        Invoke-Es -Method DELETE -Path "/$idx" -Quiet | Out-Null
        Write-Host "Đã xóa index cũ: $idx"
    } catch {
        # Bỏ qua nếu index chưa tồn tại (404)
    }
}

# 1. Tạo index phong_search với custom analyzer vi_folding (bỏ dấu tiếng Việt)
Write-Host "`n--- [5.2] Tạo index phong_search (custom analyzer vi_folding + mapping chuẩn ứng dụng) ---" -ForegroundColor Yellow
$phongMapping = @'
{
  "settings": {
    "number_of_shards": 1,
    "number_of_replicas": 0,
    "analysis": {
      "analyzer": {
        "vi_folding": {
          "type": "custom",
          "tokenizer": "standard",
          "filter": ["lowercase", "asciifolding"]
        }
      }
    }
  },
  "mappings": {
    "properties": {
      "id":           { "type": "integer" },
      "tenPhong":     { "type": "text", "analyzer": "vi_folding", "fields": { "keyword": { "type": "keyword" } } },
      "giaThue":      { "type": "double" },
      "dienTich":     { "type": "double" },
      "soNguoiToiDa": { "type": "integer" },
      "moTa":         { "type": "text", "analyzer": "vi_folding" },
      "trangThai":    { "type": "integer" },
      "maCoSo":       { "type": "integer" },
      "tienIch":      { "type": "integer" }
    }
  }
}
'@
Invoke-Es -Method PUT -Path "/phong_search" -Body $phongMapping | Out-Null

# 2. Tạo index hoa_don_analytics phục vụ thống kê doanh thu, công nợ theo kỳ
Write-Host "`n--- [5.2] Tạo index hoa_don_analytics ---" -ForegroundColor Yellow
$hoaDonMapping = @'
{
  "settings": { "number_of_shards": 1, "number_of_replicas": 0 },
  "mappings": {
    "properties": {
      "id":          { "type": "integer" },
      "maPhong":     { "type": "integer" },
      "maCoSo":      { "type": "integer" },
      "tongTien":    { "type": "double" },
      "daThanhToan": { "type": "double" },
      "conNo":       { "type": "double" },
      "trangThai":   { "type": "integer" },
      "ngayLap":     { "type": "date" }
    }
  }
}
'@
Invoke-Es -Method PUT -Path "/hoa_don_analytics" -Body $hoaDonMapping | Out-Null

# 3. Tạo index co_so_geo (mở rộng minh họa tìm kiếm theo bán kính địa lý geo_point)
Write-Host "`n--- [5.2] Tạo index co_so_geo (geo_point mở rộng minh họa) ---" -ForegroundColor Yellow
$coSoGeoMapping = @'
{
  "settings": {
    "number_of_shards": 1,
    "number_of_replicas": 0,
    "analysis": {
      "analyzer": {
        "vi_folding": {
          "type": "custom",
          "tokenizer": "standard",
          "filter": ["lowercase", "asciifolding"]
        }
      }
    }
  },
  "mappings": {
    "properties": {
      "id":       { "type": "integer" },
      "tenCoSo":  { "type": "text", "analyzer": "vi_folding", "fields": { "keyword": { "type": "keyword" } } },
      "diaChi":   { "type": "text", "analyzer": "vi_folding" },
      "loaiHinh": { "type": "keyword" },
      "danhGia":  { "type": "float" },
      "location": { "type": "geo_point" },
      "tienIch":  { "type": "keyword" }
    }
  }
}
'@
Invoke-Es -Method PUT -Path "/co_so_geo" -Body $coSoGeoMapping | Out-Null

# --- [5.3] Nạp dữ liệu hàng loạt qua _bulk API ---
Write-Host "`n--- [5.3] Nạp dữ liệu từ các file NDJSON qua _bulk API ---" -ForegroundColor Yellow
$dataDir = Join-Path $PSScriptRoot "data"
foreach ($f in @("phong_search.ndjson", "hoa_don_analytics.ndjson", "co_so_geo.ndjson")) {
    $filePath = Join-Path $dataDir $f
    $bulkRes = Invoke-Es -Method POST -Path "/_bulk" -BodyFile $filePath -NdJson -Quiet
    if ($bulkRes.errors) {
        throw "Lỗi khi _bulk nạp file $f"
    }
    Write-Host "  Đã nạp thành công: $f (items=$($bulkRes.items.Count), errors=$($bulkRes.errors))"
}

Invoke-Es -Method POST -Path "/_refresh" -Quiet | Out-Null

Write-Host "`n--- Thống kê số document trên từng index ---" -ForegroundColor Yellow
foreach ($idx in @("phong_search", "hoa_don_analytics", "co_so_geo")) {
    $cnt = Invoke-Es -Method GET -Path "/$idx/_count" -Quiet
    Write-Host "  - $($idx.PadRight(20)): $($cnt.count) documents"
}
