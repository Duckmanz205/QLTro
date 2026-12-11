# Bộ Script 4 Hệ CSDL NoSQL — Dự án TroSmart

Thư mục `scripts/` chứa các script khởi tạo cấu trúc, nạp dữ liệu mẫu, truy vấn và sao lưu/khôi phục cho 4 hệ CSDL (`MongoDB`, `Elasticsearch`, `Neo4j`, `Redis`).

## 1. Cấu trúc thư mục

```text
scripts/
├── README.md
├── run_all.ps1
├── mongodb/
│   ├── 01_create_insert.js         # Tạo 16 collection, validation, index và nạp dữ liệu mẫu
│   ├── 02_queries.js               # Các truy vấn cơ bản và nâng cao MongoDB
│   └── 03_backup_restore.ps1       # Export/import JSON/CSV và mongodump/mongorestore
├── elasticsearch/
│   ├── _es_helper.ps1              # Hàm gọi REST API Elasticsearch chuẩn UTF-8
│   ├── 01_create_insert.ps1        # Tạo 3 index, mapping tiếng Việt và nạp NDJSON
│   ├── 02_queries.ps1              # Các truy vấn tìm kiếm và thống kê Elasticsearch
│   ├── 03_backup_restore.ps1       # Export NDJSON, _reindex và snapshot/restore
│   └── data/                       # Dữ liệu NDJSON đồng bộ với MongoDB/Neo4j
├── neo4j/
│   ├── 01_create_insert.cypher     # Tạo index, ràng buộc và nạp đồ thị mẫu
│   ├── 02_queries.cypher           # Các truy vấn đồ thị và gợi ý phòng Neo4j
│   └── 03_backup_restore.ps1       # Export/LOAD CSV và dump/load database
└── redis/
    ├── 01_create_insert.redis      # Thiết lập cấu hình và nạp key/value mẫu
    ├── 02_queries.redis            # Các thao tác cơ bản và nâng cao Redis
    └── 03_backup_restore.ps1       # Export JSON, backup/restore RDB và thử nghiệm AOF
```

## 2. Cách chạy nhanh

1. Khởi động 4 container từ thư mục gốc:
   ```powershell
   docker compose up -d
   ```
2. Chạy khởi tạo, nạp dữ liệu và chạy truy vấn cho cả 4 hệ:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\run_all.ps1 -Db all -Step all
   ```
3. Chạy đầy đủ bao gồm cả kiểm tra sao lưu & khôi phục:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\run_all.ps1 -Db all -Step full
   ```
4. Chạy riêng từng hệ hoặc từng bước:
   ```powershell
   .\scripts\run_all.ps1 -Db mongodb -Step queries
   .\scripts\run_all.ps1 -Db elasticsearch -Step create_insert
   .\scripts\run_all.ps1 -Db neo4j -Step backup
   ```

> **Lưu ý khi máy Windows đang cài sẵn MongoDB Server local:**
> Nếu Windows Service `MongoDB` đang chạy trên `127.0.0.1:27017`, kết nối `localhost:27017` từ host sẽ đi vào service local thay vì container Docker (`[::1]:27017`). Khi chạy `PhongTroAPI`, có thể trỏ qua biến môi trường:
> ```powershell
> $env:ConnectionStrings__MongoDb = "mongodb://admin:adminpassword@[::1]:27017/?authSource=admin"
> ```

## 3. Chạy trực tiếp trên GUI Tool

- **MongoDB Compass / MongoSH:** `mongodb://admin:adminpassword@localhost:27017/?authSource=admin`, chọn DB `TroSmartDB`, chạy lệnh trong `02_queries.js`.
- **Elasticvue / Kibana Dev Tools:** `http://localhost:9200`, dán body JSON từ `02_queries.ps1`.
- **Neo4j Browser (`http://localhost:7474`):** Đăng nhập `neo4j / adminpassword`, chạy các truy vấn trong `02_queries.cypher`.
- **Redis Insight:** Kết nối `localhost:6379`, chạy các lệnh trong `02_queries.redis` trên Workbench.
