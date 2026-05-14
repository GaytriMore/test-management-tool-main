param(
    [Parameter(Mandatory = $true)]
    [string]$InJson,
    [string]$OutTxt = (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'endpoint_sweep_request_response_sanitized.txt')
)

$j = Get-Content -LiteralPath $InJson -Raw -Encoding utf8 | ConvertFrom-Json

function Sanitize([string]$s) {
    if ([string]::IsNullOrEmpty($s)) { return '' }
    $s = [regex]::Replace($s, 'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+', '[REDACTED_JWT]')
    $s = [regex]::Replace($s, '\$2a\$12\$[A-Za-z0-9./]{50,}', '[REDACTED_BCRYPT]')
    $s = [regex]::Replace($s, '("password"\s*:\s*")([^"]+)(")', '${1}[REDACTED_PASSWORD]$3')
    $s = [regex]::Replace($s, '("currentPassword"\s*:\s*")([^"]+)(")', '${1}[REDACTED_PASSWORD]$3')
    $s = [regex]::Replace($s, '("newPassword"\s*:\s*")([^"]+)(")', '${1}[REDACTED_PASSWORD]$3')
    return $s
}

$sb = [System.Text.StringBuilder]::new()
foreach ($item in $j) {
    $req = Sanitize([string]$item.request)
    $resp = [string]$item.response
    $trim = $resp.TrimStart()
    $isJson = $trim.StartsWith('{') -or $trim.StartsWith('[')
    if (-not $isJson -and $resp.Length -gt 200) {
        $resp = "[non-JSON body, length=$($resp.Length) chars]"
    }
    $resp = Sanitize($resp)
    [void]$sb.AppendLine('================================================================================')
    [void]$sb.AppendLine("name: $($item.name)")
    [void]$sb.AppendLine("$($item.method) $($item.path)  ->  HTTP $($item.status)")
    [void]$sb.AppendLine('request:')
    [void]$sb.AppendLine($(if ($req) { $req } else { '(empty)' }))
    [void]$sb.AppendLine('response:')
    [void]$sb.AppendLine($(if ($null -ne $item.response -and $item.response -ne '') { $resp } else { '(empty)' }))
    [void]$sb.AppendLine('')
}

$dir = Split-Path -Parent $OutTxt
if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
$sb.ToString() | Set-Content -LiteralPath $OutTxt -Encoding utf8
Write-Host "Wrote $OutTxt"
