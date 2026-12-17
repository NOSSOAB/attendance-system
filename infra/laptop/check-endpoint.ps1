param(
    [uri]$Endpoint,
    [string]$StateDirectory = (Join-Path $env:LOCALAPPDATA 'SmartAttendanceLaptopPreview/monitor'),
    [switch]$Notify
)

$ErrorActionPreference = 'Stop'

function Get-PreviewReadinessUrl {
    $tailscale = Join-Path $env:ProgramFiles 'Tailscale/tailscale.exe'
    $config = & $tailscale serve status --json | Out-String | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0 -or !$config.Web) { throw 'Tailscale has no web route.' }
    $routes = @($config.Web.PSObject.Properties | Where-Object {
        $_.Name -match '^(?:[a-z0-9-]+\.)+ts\.net:443$' -and
        $_.Value.Handlers.PSObject.Properties['/'].Value.Proxy -match '^http://(127\.0\.0\.1|localhost):3008/?$'
    })
    if ($routes.Count -ne 1) { throw 'Expected one Tailscale HTTPS route to the laptop preview.' }
    [uri]('https://' + ($routes[0].Name -replace ':443$', '') + '/ready')
}

$check = [ordered]@{ checkedAtUtc = [DateTime]::UtcNow.ToString('o'); healthy = $false; httpStatus = $null; message = '' }
try {
    if (!$Endpoint) { $Endpoint = Get-PreviewReadinessUrl }
    $response = Invoke-WebRequest -Uri $Endpoint -UseBasicParsing -TimeoutSec 8
    $check.httpStatus = [int]$response.StatusCode
    $check.healthy = $response.StatusCode -eq 200 -and ($response.Content | ConvertFrom-Json).status -eq 'ok'
    $check.message = if ($check.healthy) { 'API and PostgreSQL ready' } else { 'Unexpected readiness response' }
} catch {
    if ($_.Exception.Response) { $check.httpStatus = [int]$_.Exception.Response.StatusCode }
    $check.message = if ($check.httpStatus) { "Readiness returned HTTP $($check.httpStatus)" } else { 'Readiness route unavailable' }
}

$null = New-Item -ItemType Directory -Path $StateDirectory -Force
$statusFile = Join-Path $StateDirectory 'status.json'
$previous = if (Test-Path -LiteralPath $statusFile) {
    Get-Content -LiteralPath $statusFile -Raw | ConvertFrom-Json
}
$json = $check | ConvertTo-Json -Compress
$pending = Join-Path $StateDirectory ("status-$([Guid]::NewGuid().ToString('N')).tmp")
Set-Content -LiteralPath $pending -Value $json -Encoding utf8
Move-Item -LiteralPath $pending -Destination $statusFile -Force
if (!$previous -or $previous.healthy -ne $check.healthy) {
    Add-Content -LiteralPath (Join-Path $StateDirectory 'changes.jsonl') -Value $json -Encoding utf8
    if ($Notify -and !$check.healthy) {
        try {
            Add-Type -AssemblyName System.Windows.Forms
            Add-Type -AssemblyName System.Drawing
            $icon = New-Object System.Windows.Forms.NotifyIcon
            try {
                $icon.Icon = [System.Drawing.SystemIcons]::Warning
                $icon.Visible = $true
                $icon.ShowBalloonTip(5000, 'SmartAttendance', $check.message, [System.Windows.Forms.ToolTipIcon]::Warning)
                Start-Sleep -Seconds 5
            } finally {
                $icon.Dispose()
            }
        } catch {
            Write-Warning "SmartAttendance: $($check.message)"
        }
    }
}
Write-Output $json
if (!$check.healthy) { exit 1 }
