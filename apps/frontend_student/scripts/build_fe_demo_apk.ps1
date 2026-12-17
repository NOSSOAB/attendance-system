param(
    [switch]$EmulatorX64
)

$ErrorActionPreference = 'Stop'
$projectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$repositoryRoot = Resolve-Path (Join-Path $projectRoot '..\..')
$previousDemoBuild = $env:FE_DEMO_BUILD
$previousEmulatorAbi = $env:EMULATOR_TEST_ABI

try {
    $env:FE_DEMO_BUILD = 'true'
    if ($EmulatorX64) { $env:EMULATOR_TEST_ABI = 'true' }
    else { Remove-Item Env:EMULATOR_TEST_ABI -ErrorAction SilentlyContinue }

    Push-Location $projectRoot
    try {
        flutter pub get
        if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
        $target = if ($EmulatorX64) { 'android-x64' } else { 'android-arm64' }
        flutter build apk --profile --target-platform $target `
            --dart-define=FE_DEMO_MODE=true `
            --dart-define=BLE_ATTENDANCE_ENABLED=false `
            --dart-define=MOBILE_FACE_AUTH=false
        if ($LASTEXITCODE -ne 0) { throw 'flutter build apk failed' }
    } finally {
        Pop-Location
    }

    $source = Join-Path $projectRoot 'build\app\outputs\flutter-apk\app-profile.apk'
    $dist = Join-Path $repositoryRoot 'dist'
    New-Item -ItemType Directory -Path $dist -Force | Out-Null
    $suffix = if ($EmulatorX64) { 'x64-emulator' } else { 'arm64' }
    $output = Join-Path $dist "smartattendance-ui-demo-v1.0.13-$suffix-profile.apk"
    Copy-Item -LiteralPath $source -Destination $output -Force
    Write-Output $output
} finally {
    if ($null -eq $previousDemoBuild) { Remove-Item Env:FE_DEMO_BUILD -ErrorAction SilentlyContinue }
    else { $env:FE_DEMO_BUILD = $previousDemoBuild }
    if ($null -eq $previousEmulatorAbi) { Remove-Item Env:EMULATOR_TEST_ABI -ErrorAction SilentlyContinue }
    else { $env:EMULATOR_TEST_ABI = $previousEmulatorAbi }
}
