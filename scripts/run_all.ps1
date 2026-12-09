# ============================================================================
# RUNNER TỔNG HỢP CHẠY BỘ SCRIPT 4 HỆ CSDL NoSQL - TROSMART
# Cách dùng:
#   .\scripts\run_all.ps1 -Db all -Step all
#   .\scripts\run_all.ps1 -Db all -Step full
#   .\scripts\run_all.ps1 -Db mongodb -Step queries
# ============================================================================

param(
    [ValidateSet("mongodb", "elasticsearch", "neo4j", "redis", "all")]
    [string]$Db = "all",

    [ValidateSet("create_insert", "queries", "backup", "all", "full")]
    [string]$Step = "all"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$ScriptRoot = $PSScriptRoot

function Write-Header([string]$Title) {
    Write-Host "`n#################################################################" -ForegroundColor Magenta
    Write-Host "# $Title" -ForegroundColor Magenta
    Write-Host "#################################################################" -ForegroundColor Magenta
}

function Invoke-DockerScript {
    param(
        [string]$Container,
        [string]$LocalPath,
        [string]$RemoteName,
        [string]$ExecCmd
    )
    $remotePath = "/tmp/$RemoteName"
    docker cp $LocalPath "${Container}:${remotePath}"
    if ($LASTEXITCODE -ne 0) { throw "docker cp thất bại cho $LocalPath" }
    try {
        docker exec $Container sh -c $ExecCmd
        if ($LASTEXITCODE -ne 0) { throw "Thực thi thất bại trong container ${Container}: $RemoteName (exit=$LASTEXITCODE)" }
    } finally {
        docker exec $Container rm -f $remotePath 2>$null | Out-Null
    }
}

$runCreate = $Step -in @("create_insert", "all", "full")
$runQuery  = $Step -in @("queries", "all", "full")
$runBackup = $Step -in @("backup", "full")

$dbs = if ($Db -eq "all") { @("mongodb", "elasticsearch", "neo4j", "redis") } else { @($Db) }

foreach ($target in $dbs) {
    switch ($target) {
        "mongodb" {
            if ($runCreate) {
                Write-Header "MONGODB - 01_create_insert.js (Mục 5.2 & 5.3)"
                $f = Join-Path $ScriptRoot "mongodb\01_create_insert.js"
                Invoke-DockerScript -Container "mongodb" -LocalPath $f -RemoteName "mg_01.js" `
                    -ExecCmd 'mongosh "mongodb://admin:adminpassword@localhost:27017/TroSmartDB?authSource=admin" --quiet --file /tmp/mg_01.js'
            }
            if ($runQuery) {
                Write-Header "MONGODB - 02_queries.js (Mục 5.4 & 5.5)"
                $f = Join-Path $ScriptRoot "mongodb\02_queries.js"
                Invoke-DockerScript -Container "mongodb" -LocalPath $f -RemoteName "mg_02.js" `
                    -ExecCmd 'mongosh "mongodb://admin:adminpassword@localhost:27017/TroSmartDB?authSource=admin" --quiet --file /tmp/mg_02.js'
            }
            if ($runBackup) {
                Write-Header "MONGODB - 03_backup_restore.ps1 (Mục 5.6)"
                & (Join-Path $ScriptRoot "mongodb\03_backup_restore.ps1")
                if ($LASTEXITCODE -ne 0) { throw "MongoDB backup script lỗi" }
            }
        }
        "elasticsearch" {
            if ($runCreate) {
                Write-Header "ELASTICSEARCH - 01_create_insert.ps1 (Mục 5.2 & 5.3)"
                & (Join-Path $ScriptRoot "elasticsearch\01_create_insert.ps1")
                if ($LASTEXITCODE -ne 0) { throw "Elasticsearch create_insert lỗi" }
            }
            if ($runQuery) {
                Write-Header "ELASTICSEARCH - 02_queries.ps1 (Mục 5.4 & 5.5)"
                & (Join-Path $ScriptRoot "elasticsearch\02_queries.ps1")
                if ($LASTEXITCODE -ne 0) { throw "Elasticsearch queries lỗi" }
            }
            if ($runBackup) {
                Write-Header "ELASTICSEARCH - 03_backup_restore.ps1 (Mục 5.6)"
                & (Join-Path $ScriptRoot "elasticsearch\03_backup_restore.ps1")
                if ($LASTEXITCODE -ne 0) { throw "Elasticsearch backup lỗi" }
            }
        }
        "neo4j" {
            if ($runCreate) {
                Write-Header "NEO4J - 01_create_insert.cypher (Mục 5.2 & 5.3)"
                $f = Join-Path $ScriptRoot "neo4j\01_create_insert.cypher"
                Invoke-DockerScript -Container "neo4j" -LocalPath $f -RemoteName "nj_01.cypher" `
                    -ExecCmd 'cypher-shell -u neo4j -p adminpassword -f /tmp/nj_01.cypher'
            }
            if ($runQuery) {
                Write-Header "NEO4J - 02_queries.cypher (Mục 5.4 & 5.5)"
                $f = Join-Path $ScriptRoot "neo4j\02_queries.cypher"
                Invoke-DockerScript -Container "neo4j" -LocalPath $f -RemoteName "nj_02.cypher" `
                    -ExecCmd 'cypher-shell -u neo4j -p adminpassword -f /tmp/nj_02.cypher'
            }
            if ($runBackup) {
                Write-Header "NEO4J - 03_backup_restore.ps1 (Mục 5.6)"
                & (Join-Path $ScriptRoot "neo4j\03_backup_restore.ps1")
                if ($LASTEXITCODE -ne 0) { throw "Neo4j backup lỗi" }
            }
        }
        "redis" {
            if ($runCreate) {
                Write-Header "REDIS - 01_create_insert.redis (Mục 5.2 & 5.3)"
                $f = Join-Path $ScriptRoot "redis\01_create_insert.redis"
                Invoke-DockerScript -Container "redis" -LocalPath $f -RemoteName "rd_01.redis" `
                    -ExecCmd "sed 's/\r$//' /tmp/rd_01.redis | grep -v '^[[:space:]]*#' | grep -v '^[[:space:]]*$' | redis-cli"
            }
            if ($runQuery) {
                Write-Header "REDIS - 02_queries.redis (Mục 5.4 & 5.5)"
                $f = Join-Path $ScriptRoot "redis\02_queries.redis"
                Invoke-DockerScript -Container "redis" -LocalPath $f -RemoteName "rd_02.redis" `
                    -ExecCmd "sed 's/\r$//' /tmp/rd_02.redis | grep -v '^[[:space:]]*#' | grep -v '^[[:space:]]*$' | redis-cli"
            }
            if ($runBackup) {
                Write-Header "REDIS - 03_backup_restore.ps1 (Mục 5.6)"
                & (Join-Path $ScriptRoot "redis\03_backup_restore.ps1")
                if ($LASTEXITCODE -ne 0) { throw "Redis backup lỗi" }
            }
        }
    }
}

Write-Host "`n[HOÀN TẤT] Đã thực thi xong bộ script cho: $($dbs -join ', ') (Step=$Step)" -ForegroundColor Green
