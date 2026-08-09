[CmdletBinding()]
param(
    [string]$CodexHome = (Join-Path $env:USERPROFILE ".codex"),
    [string]$CcSwitchHome = (Join-Path $env:USERPROFILE ".cc-switch")
)

$authPath = Join-Path $CodexHome "auth.json"
$configPath = Join-Path $CodexHome "config.toml"
$dbPath = Join-Path $CcSwitchHome "cc-switch.db"

$result = [ordered]@{
    authFileExists = Test-Path -LiteralPath $authPath
    authMode = $null
    authShape = "missing"
    configFileExists = Test-Path -LiteralPath $configPath
    configUsesLocalProxy = $false
    configHasBearerProjection = $false
    ccSwitchRunning = $false
    warning = "SQLite state is not read by this script; inspect it with the release-specific UI or a reviewed backup procedure."
}

if ($result.authFileExists) {
    try {
        $auth = Get-Content -LiteralPath $authPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $result.authMode = $auth.auth_mode
        if ($auth.tokens) { $result.authShape = "oauth-shaped" }
        elseif ($auth.OPENAI_API_KEY) { $result.authShape = "api-key-shaped" }
        else { $result.authShape = "unknown" }
    } catch {
        $result.authShape = "invalid-json"
    }
}

if ($result.configFileExists) {
    $config = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8
    $result.configUsesLocalProxy = $config -match "127\.0\.0\.1:15721"
    $result.configHasBearerProjection = $config -match "experimental_bearer_token\s*="
}

$result.ccSwitchRunning = [bool](Get-Process -Name "cc-switch" -ErrorAction SilentlyContinue)
$result | ConvertTo-Json
