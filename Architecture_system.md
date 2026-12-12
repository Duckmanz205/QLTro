# Architecture System - TroSmart (QLTro)

## 1. Overview
TroSmart is a smart hostel/room rental management system built with a **Client-Server** architecture backed by **4 Multi-Model NoSQL databases** orchestrated via Docker Compose.

```
[Flutter Mobile/Web App (trosmart)]
          |  HTTP / REST + JWT (port 5137)
          v
[ASP.NET Core 8 Web API (PhongTroAPI/PhongTroAPI)]
   ├── MongoDB 6.0 (:27017)      -> Primary operational data (TroSmartDB)
   ├── Elasticsearch 8.10 (:9200)-> Full-text search & analytics (phong_search, hoa_don_analytics)
   ├── Neo4j 5.12 (:7687/:7474)  -> Graph relationships ([:XEM], [:THUE]) & recommendations
   └── Redis 7.2 (:6379)         -> Session store (session:{token}), cache & notifications
```

## 2. Infrastructure (`docker-compose.yml` & `.env.example`)
- **mongodb** (`mongo:6.0`): Host port `${MONGO_PORT:-27017}:27017`, root credentials `admin` / `adminpassword`, persistent volume `mongodb_data`.
- **neo4j** (`neo4j:5.12.0`): Host ports `${NEO4J_HTTP_PORT:-7474}:7474` (HTTP), `${NEO4J_BOLT_PORT:-7687}:7687` (Bolt), credentials `neo4j` / `adminpassword`, volume `neo4j_data`.
- **redis** (`redis:7.2`): Host port `${REDIS_PORT:-6379}:6379`, no password, volume `redis_data`.
- **elasticsearch** (`docker.elastic.co/elasticsearch/elasticsearch:8.10.2`): Host port `${ELASTIC_PORT:-9200}:9200`, `discovery.type=single-node`, `xpack.security.enabled=false`, heap `512m`, volume `es_data`.
- Root `.env.example` documents `API_PORT`, `MONGO_HOST`/`MONGO_PORT`, `NEO4J_HOST`/`NEO4J_HTTP_PORT`/`NEO4J_BOLT_PORT`, `REDIS_HOST`/`REDIS_PORT`, `ELASTIC_HOST`/`ELASTIC_PORT`, and optional `ConnectionStrings__MongoDb`.

## 3. Backend API (`PhongTroAPI/PhongTroAPI`)
- **Framework**: ASP.NET Core 8 (`net8.0`), Swagger enabled in Development, listening on `http://0.0.0.0:${API_PORT:-5137}` (`Program.cs` loads root `.env` if present and applies `API_PORT`/`PORT` and `*_HOST`/`*_PORT` connection overrides without overriding explicit `ConnectionStrings__*` env vars).
- **DataAccess**: `MongoDbContext`, `Neo4jDbContext`, `RedisDbContext`, `ElasticDbContext` (NEST `7.17.5` with API versioning header for ES 8 compatibility).
- **Repositories**:
  - `Repositories/Mongo/`: `ChiSoRepository`, `CoSoRepository`, `CounterRepository`, `HoaDonRepository`, `HopDongRepository`, `KhachThueRepository`, `LichHenRepository`, `NganHangRepository`, `NguoiQuanLyRepository`, `OGhepRepository`, `PhongRepository`, `SuCoRepository`, `TaiKhoanRepository`, `ThongBaoRepository`, `TienIchRepository`, `TinNhanRepository`.
  - `Repositories/Elastic/`: `SearchRepository` (full-text fuzzy room search + `tookMs` metadata), `AnalyticsRepository`.
  - `Repositories/Neo4j/`: `GraphRepository`.
  - `Repositories/Redis/`: `CacheRepository`, `NotificationRepository`, `SessionRepository`.
- **Services & Key Search/Graph/Backup Endpoints**: `GraphService`, `HopDongService`, `HoSoService`, `InvoiceService`, `LichHenService`, `OGhepService`, `SyncService`. `SearchController` exposes `/api/search/phong`, `/api/search/phong/view`, `/api/search/recommendations/{maKhach}`, `/api/search/recommendations/{maKhach}/view`, and `POST /api/search/view` (`[:XEM]` tracking). `BackupController` exposes `/api/backup/status`, `/api/backup/create`, `/api/backup/restore/{fileName}`, and `DELETE /api/backup/{fileName}` (full-only Extended JSON snapshots in `Backups/`, without exposing internal collection lists).
- **SeedData**: `DataSeeder` runs on startup (`MongoSeeder` loads `SeedData/Data/*.json`, `ElasticSeeder` syncs to ES, `Neo4jSeeder` creates graph nodes/edges).
- **Static Files**: Uploaded media and PDFs served from `wwwroot/uploads/` (`co_so`, `phong`, `contracts`, `su_co`, `payment_proofs`).

## 4. Frontend App (`trosmart`)
- **Framework**: Flutter (`3.41.0`) / Dart (`3.11.0`), Android (`com.example.trosmart`, Java 17 target, Gradle `8.14`).
- **Structure**:
  - `lib/shared/`: `api_constants.dart` (defaults to `10.0.2.2:5137` on Android emulator and `localhost:5137` on Web/Desktop, with `--dart-define=API_BASE_URL` / `API_SCHEME` / `API_HOST` / `API_PORT` overrides; exposes `baseOrigin` and `formatImageUrl` which normalizes host, port, and relative `/uploads/...` paths), `app_theme.dart`, `pdf_download_io.dart`.
  - `lib/services/` & `lib/logic/{auth,admin,user}/`: REST API communication (including `search_recommendation_service.dart` for search/recommendations and `backup_service.dart` for full backup/restore) and state controllers.
  - `lib/models/`: Data DTOs for admin, user, and shared domain entities.
  - `lib/views/{auth,admin,user}/` & `lib/widgets/`: Screens (including `AD_SaoLuuDuLieu.dart` under Admin Drawer) and reusable UI components.
  - `assets/images/`: `co_so/`, `phong/`, `login/`.

## 5. Database Scripts (`scripts/`)
- Organized by database engine under `scripts/{mongodb,elasticsearch,neo4j,redis}/` with unified runner `scripts/run_all.ps1` and reference guide `scripts/README.md`:
  - `01_create_insert.*`: Schema validation / mappings / constraints / key conventions + consistent seed dataset across all 4 engines.
  - `02_queries.*`: Basic CRUD/filter/pagination queries and advanced domain/analytics/graph/cache queries.
  - `03_backup_restore.ps1`: Import/export and backup/restore verification scripts (artifacts stored in `scripts/_backup/`, gitignored).
