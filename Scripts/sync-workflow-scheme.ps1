#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Synchronize the SimpleWF workflow scheme across all tenant databases.

.DESCRIPTION
    This script copies the SimpleWF workflow scheme from tenant1 to
    tenant2 and tenant3, ensuring all tenants have the same scheme.

.PARAMETER SourceDatabase
    The source database to copy the scheme from (default: tenant1)

.EXAMPLE
    ./sync-workflow-scheme.ps1
#>

param(
    [string]$ContainerName = "wfe-mssql-a",
    [string]$SqlPassword = "P@ssw0rd",
 [string]$SourceDatabase = "tenant1"
)

$TargetDatabases = @("tenant2", "tenant3")

Write-Host "Synchronizing SimpleWF scheme from $SourceDatabase to other tenants..." -ForegroundColor Yellow

foreach ($targetDb in $TargetDatabases) {
    Write-Host "  Syncing to $targetDb..." -ForegroundColor Gray
    
    $syncQuery = @"
-- Delete existing scheme in target
DELETE FROM $targetDb.dbo.WorkflowScheme WHERE Code = 'SimpleWF';

-- Copy scheme from source
INSERT INTO $targetDb.dbo.WorkflowScheme (Code, Scheme, CanBeInlined, InlinedSchemes, Tags)
SELECT Code, Scheme, CanBeInlined, InlinedSchemes, Tags 
FROM $SourceDatabase.dbo.WorkflowScheme 
WHERE Code = 'SimpleWF';

-- Also clear any cached process schemes
DELETE FROM $targetDb.dbo.WorkflowProcessScheme WHERE SchemeCode = 'SimpleWF';

PRINT 'Synced SimpleWF to $targetDb';
"@
    
    docker exec $ContainerName /opt/mssql-tools18/bin/sqlcmd -S localhost -U SA -P $SqlPassword -C -Q $syncQuery
}

Write-Host ""
Write-Host "Scheme synchronization complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Verifying scheme exists in all databases:" -ForegroundColor Cyan

$verifyQuery = @"
SELECT 'tenant1' as DB, COUNT(*) as SchemeCount FROM tenant1.dbo.WorkflowScheme WHERE Code = 'SimpleWF'
UNION ALL
SELECT 'tenant2' as DB, COUNT(*) as SchemeCount FROM tenant2.dbo.WorkflowScheme WHERE Code = 'SimpleWF'
UNION ALL
SELECT 'tenant3' as DB, COUNT(*) as SchemeCount FROM tenant3.dbo.WorkflowScheme WHERE Code = 'SimpleWF';
"@

docker exec $ContainerName /opt/mssql-tools18/bin/sqlcmd -S localhost -U SA -P $SqlPassword -C -Q $verifyQuery
