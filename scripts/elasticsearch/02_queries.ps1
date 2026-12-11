# Các câu lệnh truy vấn cơ bản và nâng cao Elasticsearch

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

. (Join-Path $PSScriptRoot "_es_helper.ps1")

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "TRUY VẤN CƠ BẢN (ELASTICSEARCH)" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# Thêm mới 1 phòng vào index tìm kiếm
Write-Host "`n--- Thêm mới 1 phòng vào phong_search ---" -ForegroundColor Yellow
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

# Tìm kiếm phòng theo từ khóa không dấu
Write-Host "`n--- Tìm kiếm phòng với từ khóa 'may lanh' ---" -ForegroundColor Yellow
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

# Lọc phòng trống theo khoảng giá, sắp xếp tăng dần và phân trang
Write-Host "`n--- Lọc phòng trống giá 2tr-3.5tr có phân trang ---" -ForegroundColor Yellow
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

# Cập nhật giá thuê phòng
Write-Host "`n--- Cập nhật giá thuê phòng ---" -ForegroundColor Yellow
$qB04 = '{"doc":{"giaThue":2950000.0}}'
Invoke-Es -Method POST -Path "/phong_search/_update/9001?refresh=true" -Body $qB04 | Out-Null

# Xóa phòng khỏi index tìm kiếm
Write-Host "`n--- Xóa phòng khỏi index ---" -ForegroundColor Yellow
Invoke-Es -Method DELETE -Path "/phong_search/_doc/9001?refresh=true" | Out-Null

# Đếm số phòng trống tại cơ sở 1
Write-Host "`n--- Đếm số phòng trống tại cơ sở 1 ---" -ForegroundColor Yellow
$qB06 = '{"query":{"bool":{"filter":[{"term":{"maCoSo":1}},{"term":{"trangThai":1}}]}}}'
Invoke-Es -Method POST -Path "/phong_search/_count" -Body $qB06 | Out-Null


Write-Host "`n=================================================================" -ForegroundColor Cyan
Write-Host "TRUY VẤN NÂNG CAO (ELASTICSEARCH)" -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# Tìm kiếm gần đúng (chịu lỗi chính tả) và tô sáng từ khóa
Write-Host "`n--- Tìm kiếm gần đúng và highlight từ khóa ---" -ForegroundColor Yellow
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

# Thống kê số lượng và giá phòng min/avg/max theo từng cơ sở
Write-Host "`n--- Thống kê giá phòng theo từng cơ sở ---" -ForegroundColor Yellow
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

# Thống kê số phòng theo từng phân khúc giá
Write-Host "`n--- Thống kê phân khúc giá phòng ---" -ForegroundColor Yellow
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

# Tổng hợp doanh thu và công nợ theo từng tháng
Write-Host "`n--- Tổng hợp doanh thu và công nợ theo tháng ---" -ForegroundColor Yellow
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

# Tìm cơ sở trọ trong bán kính 5km quanh Quận 1
Write-Host "`n--- Tìm cơ sở trong bán kính 5km quanh Quận 1 ---" -ForegroundColor Yellow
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

# Xếp hạng đề xuất phòng theo diện tích và giá thuê
Write-Host "`n--- Xếp hạng đề xuất phòng theo giá và diện tích ---" -ForegroundColor Yellow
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

# Lọc phòng có đủ Wifi + Máy lạnh và lấy 2 phòng rẻ nhất mỗi cơ sở
Write-Host "`n--- Lọc phòng nhiều tiện ích và lấy top rẻ nhất mỗi cơ sở ---" -ForegroundColor Yellow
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
