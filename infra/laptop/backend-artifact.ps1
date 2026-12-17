$script:LaptopBackendDirectory = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../apps/backend'))
$script:LaptopArtifactDirectory = Join-Path $script:LaptopBackendDirectory '.temp/laptop-artifacts'

function Get-LaptopBackendArtifact {
    param([Parameter(Mandatory)][string]$Id)

    if ($Id -cnotmatch '^\d{8}T\d{6}Z-[a-f0-9]{8}$') { throw 'Invalid backend artifact ID.' }
    $directory = Join-Path $script:LaptopArtifactDirectory $Id
    $output = Join-Path $directory 'app'
    $entry = Join-Path $output 'src/main.js'
    if (!(Test-Path -LiteralPath $entry -PathType Leaf)) { throw "Backend artifact $Id is missing." }

    $fingerprint = @(
        foreach ($file in Get-ChildItem -LiteralPath $output -Recurse -File | Sort-Object FullName) {
            $relativePath = [IO.Path]::GetRelativePath($output, $file.FullName).Replace('\', '/')
            "$relativePath $((Get-FileHash -LiteralPath $file.FullName).Hash)"
        }
        $lockFile = Join-Path $script:LaptopBackendDirectory 'package-lock.json'
        "package-lock.json $((Get-FileHash -LiteralPath $lockFile).Hash)"
    ) -join "`n"
    $checksum = [Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($fingerprint))
    [pscustomobject]@{ Id = $Id; Directory = $directory; Entry = $entry; Sha256 = [Convert]::ToHexString($checksum) }
}

function New-LaptopBackendArtifact {
    $id = "$(Get-Date -AsUTC -Format 'yyyyMMddTHHmmssZ')-$([Guid]::NewGuid().ToString('N').Substring(0, 8))"
    $directory = Join-Path $script:LaptopArtifactDirectory $id
    $output = Join-Path $directory 'app'
    $config = Join-Path $script:LaptopBackendDirectory "tsconfig.laptop.$id.json"
    $null = New-Item -ItemType Directory -Path $directory -Force
    @{
        extends = './tsconfig.build.json'
        compilerOptions = @{ outDir = $output; tsBuildInfoFile = (Join-Path $output 'backend.tsbuildinfo') }
    } | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $config -Encoding utf8

    Push-Location $script:LaptopBackendDirectory
    try {
        & npm.cmd run build -- --path (Split-Path -Leaf $config) | Out-Host
        if ($LASTEXITCODE -ne 0) { throw 'The laptop backend build failed.' }
    } finally {
        Pop-Location
        Remove-Item -LiteralPath $config
    }
    Get-LaptopBackendArtifact -Id $id
}

function Save-LaptopTestedArtifact {
    param([Parameter(Mandatory)]$Artifact, [Parameter(Mandatory)][string]$ReportPath)

    $reportFile = Join-Path $Artifact.Directory 'video-test-results.json'
    Copy-Item -LiteralPath $ReportPath -Destination $reportFile
    $selectionFile = Join-Path $script:LaptopArtifactDirectory 'tested.json'
    $pendingFile = "$selectionFile.$([Guid]::NewGuid().ToString('N')).tmp"
    @{
        Id = $Artifact.Id
        Sha256 = $Artifact.Sha256
        TestedAtUtc = [DateTime]::UtcNow.ToString('o')
        Report = $reportFile
    } | ConvertTo-Json | Set-Content -LiteralPath $pendingFile -Encoding utf8
    [IO.File]::Move($pendingFile, $selectionFile, $true)
}

function Get-LaptopTestedArtifact {
    $selectionFile = Join-Path $script:LaptopArtifactDirectory 'tested.json'
    if (!(Test-Path -LiteralPath $selectionFile -PathType Leaf)) {
        throw 'There is no tested laptop backend artifact. Run the recorded-video benchmark first.'
    }
    $selection = Get-Content -LiteralPath $selectionFile -Raw | ConvertFrom-Json
    $artifact = Get-LaptopBackendArtifact -Id $selection.Id
    if ($artifact.Sha256 -ne $selection.Sha256) {
        throw 'The tested backend artifact or its dependency lock has changed.'
    }
    $artifact
}
