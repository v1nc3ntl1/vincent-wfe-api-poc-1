#!/usr/bin/env pwsh
<#
.SYNOPSIS
 Clean up all workflow data from tenant databases.

.DESCRIPTION
    This script removes all workflow process instances, transition history,
    and cached schemes from all tenant databases, leaving only the base
    workflow scheme definitions intact.

.PARAMETER ContainerName
  Name of the Docker container running SQL Server (default: -a)

.EXAMPLE
    ./cleanup-databases.ps1
#>

param(
    [string]$ContainerName = "wfe-mssql-a",
    [string]$SqlPassword = "P@ssw0rd"
)

$Databases = @("tenant1", "tenant2", "tenant3")

Write-Host "Cleaning up workflow data from all tenant databases..." -ForegroundColor Yellow

foreach ($db in $Databases) {
    Write-Host "  Cleaning $db..." -ForegroundColor Gray
    
    $cleanupQuery = @"
USE $db;
DELETE FROM WorkflowProcessTimer;
DELETE FROM WorkflowProcessInstanceStatus;
DELETE FROM WorkflowProcessInstancePersistence;
DELETE FROM WorkflowProcessTransitionHistory;
DELETE FROM WorkflowProcessInstance;
DELETE FROM WorkflowProcessScheme;
DELETE FROM WorkflowInbox;
DELETE FROM WorkflowProcessAssignment;
DELETE FROM WorkflowApprovalHistory;
PRINT 'Cleaned $db';
"@
    
    docker exec $ContainerName /opt/mssql-tools18/bin/sqlcmd -S localhost -U SA -P $SqlPassword -C -Q $cleanupQuery
}

Write-Host ""
Write-Host "Database cleanup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Note: The WorkflowScheme table (containing SimpleWF) was preserved." -ForegroundColor Cyan
Write-Host "      Restart the Workflow API application to clear any in-memory caches." -ForegroundColor Cyan
