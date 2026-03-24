#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Complete setup and test script for Workflow Engine API with multitenancy.

.DESCRIPTION
    This script:
    1. Cleans up all workflow data from tenant databases
    2. Copies the SimpleWF scheme to all tenants
    3. Tests the workflow API for all three tenants

.PARAMETER SkipCleanup
    Skip the database cleanup step

.PARAMETER SkipSchemeSync
    Skip the scheme synchronization step

.PARAMETER ApiBaseUrl
    Base URL for the Workflow API (default: https://localhost:7264)

.EXAMPLE
    ./setup-and-test.ps1
    
.EXAMPLE
    ./setup-and-test.ps1 -SkipCleanup -ApiBaseUrl "http://localhost:5221"
#>

param(
    [switch]$SkipCleanup,
  [switch]$SkipSchemeSync,
    [string]$ApiBaseUrl = "http://localhost:5108"
)

$ErrorActionPreference = "Continue"

# Configuration
$ContainerName = "wfe-mssql-a"
$SqlPassword = "P@ssw0rd"
$ApiIsSingleTenant = $true
#$Tenants = @("mssql_tenant1a", "mssql_tenant2a", "mssql_tenant3a")
#$Databases = @("tenant1a", "tenant2a", "tenant3a")
$Tenants = @("mssql_tenant1a")
$Databases = @("tenant1a")
$TestIdentityId = "B3E478F1-77BA-4E8B-84C5-056363AE258D"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Workflow Engine API - Setup and Test Script" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Authenticating with Workflow API..." -ForegroundColor Yellow

try {
    $token = Invoke-RestMethod -Method Get -Uri "$ApiBaseUrl/auth?name=admin&password=admin"
    if ([string]::IsNullOrWhiteSpace($token)) {
        throw "Authentication endpoint returned an empty token."
    }

    Write-Host "  Authentication successful!" -ForegroundColor Green
}
catch {
    throw "Failed to authenticate against $ApiBaseUrl/auth: $($_.Exception.Message)"
}

# Function to execute SQL command
function Invoke-SqlCommand {
    param([string]$Query)
    docker exec $ContainerName /opt/mssql-tools18/bin/sqlcmd -S localhost -U SA -P $SqlPassword -C -Q $Query
}

# Step 1: Clean up databases
if (-not $SkipCleanup) {
    Write-Host "Step 1: Cleaning up workflow data from all tenant databases..." -ForegroundColor Yellow
    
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
"@
  Invoke-SqlCommand -Query $cleanupQuery | Out-Null
  }
 Write-Host "  Database cleanup complete!" -ForegroundColor Green
} else {
    Write-Host "Step 1: Skipping database cleanup (--SkipCleanup specified)" -ForegroundColor Yellow
}

Write-Host ""

# Step 2: Sync SimpleWF scheme to all tenants
if (-not $SkipSchemeSync) {
    Write-Host "Step 2: Synchronizing SimpleWF scheme to all tenant databases..." -ForegroundColor Yellow
 
    # Copy from tenant1 to tenant2 and tenant3
    foreach ($db in @("tenant2a", "tenant3a")) {
   Write-Host "  Syncing to $db..." -ForegroundColor Gray
        
    # Delete existing and insert from tenant1
        $syncQuery = @"
DELETE FROM $db.dbo.WorkflowScheme WHERE Code = 'SimpleWF';
INSERT INTO $db.dbo.WorkflowScheme (Code, Scheme, CanBeInlined, InlinedSchemes, Tags)
SELECT Code, Scheme, CanBeInlined, InlinedSchemes, Tags 
FROM tenant1a.dbo.WorkflowScheme 
WHERE Code = 'SimpleWF';
"@
 Invoke-SqlCommand -Query $syncQuery | Out-Null
    }
    Write-Host "  Scheme synchronization complete!" -ForegroundColor Green
} else {
    Write-Host "Step 2: Skipping scheme synchronization (--SkipSchemeSync specified)" -ForegroundColor Yellow
}

Write-Host ""

# Step 3: Test API for each tenant
Write-Host "Step 3: Testing Workflow API for all tenants..." -ForegroundColor Yellow
Write-Host ""

$results = @()

foreach ($tenant in $Tenants) {
    Write-Host "Testing tenant: $tenant" -ForegroundColor Cyan
    Write-Host "----------------------------------------" -ForegroundColor Cyan
    
    $result = [PSCustomObject]@{
        Tenant = $tenant
        ProcessId = $null
        CreateInstance = "Failed"
        GetCommands = "Failed"
     ExecuteCommand = "Failed"
        FinalStatus = "Unknown"
    }
    
    try {
 # Generate a new process ID
        $processId = [guid]::NewGuid().ToString()
 $result.ProcessId = $processId
        
 Write-Host "  Process ID: $processId" -ForegroundColor Gray
        
        # 1. Create workflow instance
        Write-Host "  1. Creating workflow instance..." -ForegroundColor Gray
      $createBody = @{
       processId = $processId
       schemeCode = "SimpleWF"
        } | ConvertTo-Json

        $headers = @{
            accept = "application/json"
            Authorization = "Bearer $token"
        }

        if (-not $ApiIsSingleTenant) {
            $headers["Workflow-Api-Tenant-ID"] = $tenant
        }
   
        $createResponse = Invoke-RestMethod -Method Post `
            -Uri "$ApiBaseUrl/workflow-api/rpc/create-instance" `
            -Headers $headers `
       -ContentType "application/json" `
            -Body $createBody
        
        $result.CreateInstance = "Success"
        Write-Host "     Instance created successfully!" -ForegroundColor Green
     
        # 2. Get available commands
   Write-Host "  2. Getting available commands..." -ForegroundColor Gray
        $commandsBody = @{
      processId = $processId
         identityIds = @($TestIdentityId)
        } | ConvertTo-Json
        
   $commandsResponse = Invoke-RestMethod -Method Post `
       -Uri "$ApiBaseUrl/workflow-api/rpc/get-available-commands" `
 -Headers $headers `
        -ContentType "application/json" `
            -Body $commandsBody
        
    $result.GetCommands = "Success"
    $availableCommands = $commandsResponse.availableCommands
        Write-Host "     Available commands: $($availableCommands.Count)" -ForegroundColor Green
        
        if ($availableCommands.Count -gt 0) {
   $cmd = $availableCommands[0]
      Write-Host "     First command: $($cmd.name) (for activity: $($cmd.validForActivityName))" -ForegroundColor Gray
 
      # 3. Execute command
   Write-Host "  3. Executing command '$($cmd.name)'..." -ForegroundColor Gray
        $executeBody = @{
     command = $cmd
                identityId = $TestIdentityId
      impersonatedIdentityId = $null
  checkRestrictions = $false
            } | ConvertTo-Json -Depth 10
      
            try {
         $executeResponse = Invoke-RestMethod -Method Post `
 -Uri "$ApiBaseUrl/workflow-api/rpc/execute-command" `
      -Headers $headers `
             -ContentType "application/json" `
         -Body $executeBody
     
             $result.ExecuteCommand = "Success"
       Write-Host "     Command executed successfully!" -ForegroundColor Green
         } catch {
        # Command may succeed even if response fails (known issue with Type serialization)
    Write-Host "     Command returned error (checking actual status)..." -ForegroundColor Yellow
                $result.ExecuteCommand = "Error (checking status)"
            }
            
     # 4. Verify final status
       Write-Host "  4. Verifying process status..." -ForegroundColor Gray
            $statusBody = @{ processId = $processId } | ConvertTo-Json
      
   $statusResponse = Invoke-RestMethod -Method Post `
            -Uri "$ApiBaseUrl/workflow-api/rpc/get-process-status" `
          -Headers $headers `
       -ContentType "application/json" `
      -Body $statusBody
      
            $result.FinalStatus = $statusResponse.processStatus
      Write-Host "     Process status: $($statusResponse.processStatus)" -ForegroundColor Green
         
    # Check if workflow actually transitioned (command worked)
       if ($result.ExecuteCommand -eq "Error (checking status)") {
           # Query database to check activity
                $dbName = $tenant -replace "mssql_", ""
        $activityQuery = "USE $dbName; SELECT ActivityName FROM WorkflowProcessInstance WHERE Id = '$processId';"
       $activityResult = Invoke-SqlCommand -Query $activityQuery
           
         if ($activityResult -match "ManagerSigning") {
          $result.ExecuteCommand = "Success (verified via DB)"
       Write-Host "     Command actually succeeded (workflow transitioned to ManagerSigning)!" -ForegroundColor Green
      }
         }
        }
    } catch {
        Write-Host "     Error: $($_.Exception.Message)" -ForegroundColor Red
    }
    
    $results += $result
    Write-Host ""
}

# Summary
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  SUMMARY           " -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

$results | Format-Table -AutoSize

Write-Host ""
Write-Host "Setup and test complete!" -ForegroundColor Green
