# Hàm hỗ trợ gọi REST API Elasticsearch chuẩn UTF-8

function Import-RepoDotEnv {
    $rootDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
    $envFile = Join-Path $rootDir ".env"
    if (-not (Test-Path $envFile)) { return }

    foreach ($rawLine in Get-Content $envFile -Encoding UTF8) {
        $line = $rawLine.Trim()
        if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith("#")) { continue }
        $eqIdx = $line.IndexOf("=")
        if ($eqIdx -le 0) { continue }

        $key = $line.Substring(0, $eqIdx).Trim()
        $val = $line.Substring($eqIdx + 1).Trim()
        if ($val.Length -ge 2 -and (
            ($val.StartsWith('"') -and $val.EndsWith('"')) -or
            ($val.StartsWith("'") -and $val.EndsWith("'"))
        )) {
            $val = $val.Substring(1, $val.Length - 2)
        }

        if ([string]::IsNullOrEmpty([Environment]::GetEnvironmentVariable($key))) {
            [Environment]::SetEnvironmentVariable($key, $val, "Process")
        }
    }
}

Import-RepoDotEnv

if (-not [string]::IsNullOrWhiteSpace($env:ELASTIC_URL)) {
    $script:EsBaseUrl = $env:ELASTIC_URL.TrimEnd("/")
} else {
    $esHost = if (-not [string]::IsNullOrWhiteSpace($env:ELASTIC_HOST)) { $env:ELASTIC_HOST.Trim() } else { "localhost" }
    $esPort = if (-not [string]::IsNullOrWhiteSpace($env:ELASTIC_PORT)) { $env:ELASTIC_PORT.Trim() } else { "9200" }
    $script:EsBaseUrl = "http://${esHost}:${esPort}"
}

function Invoke-Es {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet("GET", "POST", "PUT", "DELETE", "HEAD")]
        [string]$Method,

        [Parameter(Mandatory = $true)]
        [string]$Path,

        [string]$Body = $null,

        [string]$BodyFile = $null,

        [switch]$NdJson,

        [switch]$Quiet
    )

    $uri = if ($Path.StartsWith("http")) { $Path } else { "$($script:EsBaseUrl)$Path" }
    $contentType = if ($NdJson) { "application/x-ndjson; charset=utf-8" } else { "application/json; charset=utf-8" }

    $params = @{
        Method      = $Method
        Uri         = $uri
        ErrorAction = "Stop"
    }

    if ($BodyFile) {
        $params["Body"] = [System.IO.File]::ReadAllBytes($BodyFile)
        $params["ContentType"] = $contentType
    } elseif ($null -ne $Body -and $Body -ne "") {
        $params["Body"] = [System.Text.Encoding]::UTF8.GetBytes($Body)
        $params["ContentType"] = $contentType
    }

    $resp = Invoke-RestMethod @params
    if (-not $Quiet -and $null -ne $resp) {
        $resp | ConvertTo-Json -Depth 12 | Write-Host
    }
    return $resp
}
