# ============================================================================
# HÀM HỖ TRỢ GỌI REST API ELASTICSEARCH CHUẨN UTF-8 TRÊN POWERSHELL 5.1
# ============================================================================

$script:EsBaseUrl = "http://localhost:9200"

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
