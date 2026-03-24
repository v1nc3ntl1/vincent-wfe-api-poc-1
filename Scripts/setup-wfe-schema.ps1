<#
.SYNOPSIS
    Creates the Workflow Engine schema on all configured MSSQL tenant databases.

.DESCRIPTION
    This script reads the MSSQL container settings from `containers.json`, loads
    `Create wfe schema.sql`, removes any `USE ...` statements, splits the script
    on `GO`, and executes the batches inside the running Docker SQL Server
    container using the target database passed to `sqlcmd -d`.

.EXAMPLE
    .\setup-wfe-schema.ps1
#>

$ErrorActionPreference = "Stop"

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$sqlScriptPath = Join-Path $scriptPath "Create wfe schema.sql"
$containersJsonPath = Join-Path $scriptPath "containers.json"

if (-not (Test-Path $sqlScriptPath)) {
    throw "SQL script not found: $sqlScriptPath"
}

if (-not (Test-Path $containersJsonPath)) {
    throw "Containers configuration not found: $containersJsonPath"
}

$config = Get-Content $containersJsonPath -Raw | ConvertFrom-Json
$mssqlContainer = $config | Where-Object { $_.provider -eq "mssql" } | Select-Object -First 1

if (-not $mssqlContainer) {
    throw "No MSSQL container definition found in containers.json"
}

$containerName = $mssqlContainer.name
$user = $mssqlContainer.user
$password = $mssqlContainer.password
$databases = @($mssqlContainer.databases)
$sqlTemplate = Get-Content $sqlScriptPath -Raw

function Invoke-SqlBatch {
    param(
        [string]$Database,
        [string]$Batch
    )

    $escapedBatch = $Batch.Replace('"', '\"')

    docker exec $containerName /opt/mssql-tools18/bin/sqlcmd `
        -S localhost `
        -U $user `
        -P $password `
        -d $Database `
        -C `
        -b `
        -Q $escapedBatch

    if ($LASTEXITCODE -ne 0) {
        throw "sqlcmd failed for database '$Database' with exit code $LASTEXITCODE"
    }
}

foreach ($database in $databases) {
    Write-Host "Applying Workflow Engine schema to database: $database" -ForegroundColor Cyan

    $databaseScript = $sqlTemplate -replace '(?im)^USE\s+(\[[^\]]+\]|[^\s\r\n;]+)\s*$', ''
    $batches = [System.Text.RegularExpressions.Regex]::Split($databaseScript, "(?im)^GO\s*$") |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) }

    foreach ($batch in $batches) {
        Invoke-SqlBatch -Database $database -Batch $batch.Trim()
    }

    Write-Host "  Schema applied successfully to $database" -ForegroundColor Green
}

Write-Host "`nWorkflow Engine schema setup complete!" -ForegroundColor Green
