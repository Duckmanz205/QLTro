# ============================================================================
# HỆ CSDL: Elasticsearch 8.10 (Search & Analytics Engine)
# MỤC 5.4 & 5.5: TRUY VẤN CƠ BẢN VÀ TRUY VẤN NÂNG CAO
# ============================================================================

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

. (Join-Path $PSScriptRoot "_es_helper.ps1")

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "MỤC 5.4: TRUY VẤN CƠ BẢN (ELASTICSEARCH)" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# [ES-B01] Nghiệp vụ: Đồng bộ chỉ mục một phòng trọ mới thêm vào hệ thống tìm kiếm (bản ghi tạm)
Write-Host "`n--- [ES-B01] Thêm mới document phòng tạm id=9001 vào phong_search ---" -ForegroundColor Yellow
$doc9001 = @'
{
  "id": 9001,
  "tenPhong": "A901",
  "giaThue": 2850000.0,
  "dienTich": 28.0,
  "soNguoiToiDa": 2,
  "moTa": "Phòng kiểm thử thoáng mát có máy lạnh, ban công rộng",
  "trangThai": 1,
  "maCoSo": 1,
  "tienIch": [1, 2, 8]
}
'@
Invoke-Es -Method PUT -Path "/phong_search/_doc/9001?refresh=true" -Body $doc9001 | Out-Null

# [ES-B02] Nghiệp vụ: Tìm kiếm phòng theo từ khóa tiếng Việt không dấu (gõ 'may lanh' khớp 'máy lạnh')
Write-Host "`n--- [ES-B02] Tìm kiếm toàn văn không dấu với từ khóa 'may lanh' ---" -ForegroundColor Yellow
$qB02 = @'
{
  "size": 5,
  "_source": ["id", "tenPhong", "giaThue", "maCoSo", "moTa"],
  "query": {
    "match": {
      "moTa": "may lanh"
    }
  }
}
'@
Invoke-Es -Method POST -Path "/phong_search/_search" -Body $qB02 | Out-Null

# [ES-B03] Nghiệp vụ: Lọc phòng đang trống theo khoảng giá thuê, sắp xếp tăng dần và phân trang
Write-Host "`n--- [ES-B03] Lọc phòng trống giá 2tr-3.5tr, sắp xếp giá tăng dần và phân trang ---" -ForegroundColor Yellow
$qB03 = @'
{
  "from": 0,
  "size": 5,
  "_source": ["id", "tenPhong", "giaThue", "dienTich", "maCoSo", "trangThai"],
  "query": {
    "bool": {
      "filter": [
        { "term": { "trangThai": 1 } },
        { "range": { "giaThue": { "gte": 2000000, "lte": 3500000 } } }
      ]
    }
  },
  "sort": [
    { "giaThue": { "order": "asc" } }
  ]
}
'@
Invoke-Es -Method POST -Path "/phong_search/_search" -Body $qB03 | Out-Null

# [ES-B04] Nghiệp vụ: Cập nhật giá thuê của phòng sau khi chủ trọ điều chỉnh giá
Write-Host "`n--- [ES-B04] Cập nhật giá thuê phòng tạm 9001 (_update) ---" -ForegroundColor Yellow
$qB04 = '{"doc":{"giaThue":2950000.0}}'
Invoke-Es -Method POST -Path "/phong_search/_update/9001?refresh=true" -Body $qB04 | Out-Null

# [ES-B05] Nghiệp vụ: Xóa phòng khỏi chỉ mục tìm kiếm khi phòng bị xóa
Write-Host "`n--- [ES-B05] Xóa document phòng tạm 9001 (DELETE) ---" -ForegroundColor Yellow
Invoke-Es -Method DELETE -Path "/phong_search/_doc/9001?refresh=true" | Out-Null

# [ES-B06] Nghiệp vụ: Đếm nhanh số lượng phòng đang trống thuộc cơ sở 1
Write-Host "`n--- [ES-B06] Đếm số phòng trống tại cơ sở 1 (_count) ---" -ForegroundColor Yellow
$qB06 = '{"query":{"bool":{"filter":[{"term":{"maCoSo":1}},{"term":{"trangThai":1}}]}}}'
Invoke-Es -Method POST -Path "/phong_search/_count" -Body $qB06 | Out-Null


Write-Host "`n=================================================================" -ForegroundColor Cyan
Write-Host "MỤC 5.5: TRUY VẤN NÂNG CAO (ELASTICSEARCH)" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# [ES-A01] Nghiệp vụ: Tìm kiếm mờ chịu lỗi gõ sai chính tả trên tên phòng và mô tả kèm tô sáng từ khóa
Write-Host "`n--- [ES-A01] Multi-match + fuzziness AUTO + highlight từ khóa ---" -ForegroundColor Yellow
$qA01 = @'
{
  "size": 5,
  "_source": ["id", "tenPhong", "giaThue", "moTa"],
  "query": {
    "multi_match": {
      "query": "ban cng may lanh",
      "fields": ["tenPhong^2", "moTa"],
      "fuzziness": "AUTO"
    }
  },
  "highlight": {
    "fields": {
      "moTa": {}
    }
  }
}
'@
Invoke-Es -Method POST -Path "/phong_search/_search" -Body $qA01 | Out-Null

# [ES-A02] Nghiệp vụ: Thống kê số lượng phòng và mức giá min/avg/max theo từng cơ sở trọ
Write-Host "`n--- [ES-A02] Aggregation thống kê giá phòng theo từng cơ sở (terms + stats) ---" -ForegroundColor Yellow
$qA02 = @'
{
  "size": 0,
  "aggs": {
    "theo_co_so": {
      "terms": { "field": "maCoSo", "order": { "_key": "asc" } },
      "aggs": {
        "thong_ke_gia": {
          "stats": { "field": "giaThue" }
        }
      }
    }
  }
}
'@
Invoke-Es -Method POST -Path "/phong_search/_search" -Body $qA02 | Out-Null

# [ES-A03] Nghiệp vụ: Thống kê phân bổ phòng trọ theo từng phân khúc giá thuê
Write-Host "`n--- [ES-A03] Range aggregation phân khúc giá phòng ---" -ForegroundColor Yellow
$qA03 = @'
{
  "size": 0,
  "aggs": {
    "phan_khuc_gia": {
      "range": {
        "field": "giaThue",
        "ranges": [
          { "key": "Dưới 2.5 triệu",   "to": 2500000 },
          { "key": "Từ 2.5 - 3.5 triệu", "from": 2500000, "to": 3500000 },
          { "key": "Trên 3.5 triệu",  "from": 3500000 }
        ]
      }
    }
  }
}
'@
Invoke-Es -Method POST -Path "/phong_search/_search" -Body $qA03 | Out-Null

# [ES-A04] Nghiệp vụ: Tổng hợp doanh thu đã thu và công nợ còn lại theo từng tháng phục vụ biểu đồ thống kê
Write-Host "`n--- [ES-A04] Date histogram doanh thu & công nợ theo tháng trên hoa_don_analytics ---" -ForegroundColor Yellow
$qA04 = @'
{
  "size": 0,
  "aggs": {
    "doanh_thu_theo_thang": {
      "date_histogram": {
        "field": "ngayLap",
        "calendar_interval": "month",
        "format": "yyyy-MM"
      },
      "aggs": {
        "tong_phai_thu": { "sum": { "field": "tongTien" } },
        "da_thu":        { "sum": { "field": "daThanhToan" } },
        "con_no":        { "sum": { "field": "conNo" } }
      }
    }
  }
}
'@
Invoke-Es -Method POST -Path "/hoa_don_analytics/_search" -Body $qA04 | Out-Null

# [ES-A05] Nghiệp vụ: Tìm các cơ sở trọ gần vị trí trung tâm Quận 1 trong bán kính 5km, sắp xếp gần nhất trước (mở rộng minh họa)
Write-Host "`n--- [ES-A05] Tìm cơ sở trong bán kính 5km quanh Quận 1 (geo_distance) ---" -ForegroundColor Yellow
$qA05 = @'
{
  "query": {
    "bool": {
      "filter": {
        "geo_distance": {
          "distance": "5km",
          "location": { "lat": 10.7769, "lon": 106.7009 }
        }
      }
    }
  },
  "sort": [
    {
      "_geo_distance": {
        "location": { "lat": 10.7769, "lon": 106.7009 },
        "order": "asc",
        "unit": "km"
      }
    }
  ]
}
'@
Invoke-Es -Method POST -Path "/co_so_geo/_search" -Body $qA05 | Out-Null

# [ES-A06] Nghiệp vụ: Xếp hạng đề xuất phòng tốt nhất dựa trên điểm kết hợp giá rẻ và diện tích rộng
Write-Host "`n--- [ES-A06] Chấm điểm đề xuất phòng theo giá và diện tích (function_score) ---" -ForegroundColor Yellow
$qA06 = @'
{
  "size": 5,
  "_source": ["id", "tenPhong", "giaThue", "dienTich", "maCoSo"],
  "query": {
    "function_score": {
      "query": { "term": { "trangThai": 1 } },
      "functions": [
        {
          "field_value_factor": {
            "field": "dienTich",
            "factor": 0.1,
            "modifier": "sqrt"
          }
        },
        {
          "filter": { "range": { "giaThue": { "lte": 2500000 } } },
          "weight": 2.0
        }
      ],
      "score_mode": "sum",
      "boost_mode": "replace"
    }
  }
}
'@
Invoke-Es -Method POST -Path "/phong_search/_search" -Body $qA06 | Out-Null

# [ES-A07] Nghiệp vụ: Lọc phòng có đồng thời nhiều tiện ích bắt buộc (Wifi + Máy lạnh) và lấy 2 phòng rẻ nhất mỗi cơ sở
Write-Host "`n--- [ES-A07] Lọc đa tiện ích đồng thời + top_hits mỗi cơ sở ---" -ForegroundColor Yellow
$qA07 = @'
{
  "size": 0,
  "query": {
    "bool": {
      "filter": [
        { "term": { "trangThai": 1 } },
        { "term": { "tienIch": 1 } },
        { "term": { "tienIch": 2 } }
      ]
    }
  },
  "aggs": {
    "theo_co_so": {
      "terms": { "field": "maCoSo" },
      "aggs": {
        "top_re_nhat": {
          "top_hits": {
            "size": 2,
            "sort": [{ "giaThue": { "order": "asc" } }],
            "_source": ["id", "tenPhong", "giaThue", "tienIch"]
          }
        }
      }
    }
  }
}
'@
Invoke-Es -Method POST -Path "/phong_search/_search" -Body $qA07 | Out-Null
