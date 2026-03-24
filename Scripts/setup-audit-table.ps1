<#
.SYNOPSIS
    Creates the AuditRecords table on all tenant databases.

.DESCRIPTION
    This script runs the create-audit-table.sql script on each tenant database
    defined in the containers.json configuration.

.EXAMPLE
    .\setup-audit-table.ps1
#>

$ErrorActionPreference = "Stop"

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$sqlScript = Join-Path $scriptPath "create-audit-table.sql"
$containersJson = Join-Path $scriptPath "containers.json"

if (-not (Test-Path $sqlScript)) {
    Write-Error "SQL script not found: $sqlScript"
    exit 1
}

if (-not (Test-Path $containersJson)) {
    Write-Error "Containers configuration not found: $containersJson"
    exit 1
}

$config = Get-Content $containersJson | ConvertFrom-Json
$sqlContent = Get-Content $sqlScript -Raw

# SQL Server connection details (from Docker container)
$server = "localhost,14330"
$user = "SA"
$password = "P@ssw0rd"

$databases = @("tenant1a", "tenant2a", "tenant3a")

foreach ($db in $databases) {
  Write-Host "Creating AuditRecords table in database: $db" -ForegroundColor Cyan
    
    try {
  docker exec wfe-mssql-a /opt/mssql-tools18/bin/sqlcmd `
 -S localhost `
            -U $user `
            -P $password `
   -d $db `
  -C `
    -Q $sqlContent
   
        Write-Host "  Successfully created/verified AuditRecords table in $db" -ForegroundColor Green
    }
    catch {
        Write-Warning "  Failed to create table in $db : $_"
    }
}

Write-Host "`nAudit table setup complete!" -ForegroundColor Green
