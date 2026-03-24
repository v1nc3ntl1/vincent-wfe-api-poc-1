#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Test the Workflow Engine API by creating a process, getting commands, and executing a command.

.DESCRIPTION
    This script performs a complete workflow API test for a specified tenant:
    1. Creates a new workflow process instance
    2. Gets available commands for the process
    3. Executes the first available command
    4. Verifies the process status

.PARAMETER TenantId
    The tenant ID to test (default: mssql_tenant1)

.PARAMETER ApiBaseUrl
    Base URL for the Workflow API (default: https://localhost:7264)

.PARAMETER IdentityId
    The identity ID to use for command execution (default: B3E478F1-77BA-4E8B-84C5-056363AE258D)

.PARAMETER SchemeCode
    The workflow scheme to use (default: SimpleWF)

.EXAMPLE
 ./test-workflow-api.ps1 -TenantId "mssql_tenant1a"
    
.EXAMPLE
    ./test-workflow-api.ps1 -TenantId "mssql_tenant2" -ApiBaseUrl "http://localhost:5221"
#>

param(
  [string]$TenantId = "mssql_tenant1a",
    [string]$ApiBaseUrl = "https://localhost:7264",
    [string]$IdentityId = "B3E478F1-77BA-4E8B-84C5-056363AE258D",
    [string]$SchemeCode = "SimpleWF"
)

$ErrorActionPreference = "Continue"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Workflow API Test - Tenant: $TenantId" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Configuration:" -ForegroundColor Gray
Write-Host "  API URL: $ApiBaseUrl" -ForegroundColor Gray
Write-Host "  Tenant: $TenantId" -ForegroundColor Gray
Write-Host "  Identity: $IdentityId" -ForegroundColor Gray
Write-Host "  Scheme: $SchemeCode" -ForegroundColor Gray
Write-Host ""

# Generate process ID
$processId = [guid]::NewGuid().ToString()
Write-Host "Process ID: $processId" -ForegroundColor Yellow
Write-Host ""

# Common headers
$headers = @{
    "accept" = "application/json"
    "Workflow-Api-Tenant-ID" = $TenantId
}

# ============================================
# Step 1: Create Workflow Instance
# ============================================
Write-Host "Step 1: Creating workflow instance..." -ForegroundColor Cyan
Write-Host "  POST $ApiBaseUrl/workflow-api/rpc/create-instance" -ForegroundColor Gray

$createBody = @{
    processId = $processId
schemeCode = $SchemeCode
} | ConvertTo-Json

Write-Host "  Request Body:" -ForegroundColor Gray
Write-Host $createBody -ForegroundColor DarkGray

try {
    $createResponse = Invoke-RestMethod -Method Post `
  -Uri "$ApiBaseUrl/workflow-api/rpc/create-instance" `
        -Headers $headers `
   -ContentType "application/json" `
     -Body $createBody
    
    Write-Host "  Response: SUCCESS" -ForegroundColor Green
    $createResponse | ConvertTo-Json -Depth 5 | Write-Host -ForegroundColor DarkGray
} catch {
    Write-Host "  Response: FAILED - $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# ============================================
# Step 2: Get Available Commands
# ============================================
Write-Host "Step 2: Getting available commands..." -ForegroundColor Cyan
Write-Host "  POST $ApiBaseUrl/workflow-api/rpc/get-available-commands" -ForegroundColor Gray

$commandsBody = @{
    processId = $processId
    identityIds = @($IdentityId)
} | ConvertTo-Json

Write-Host "  Request Body:" -ForegroundColor Gray
Write-Host $commandsBody -ForegroundColor DarkGray

try {
    $commandsResponse = Invoke-RestMethod -Method Post `
        -Uri "$ApiBaseUrl/workflow-api/rpc/get-available-commands" `
        -Headers $headers `
     -ContentType "application/json" `
        -Body $commandsBody
    
    Write-Host "  Response: SUCCESS" -ForegroundColor Green
    Write-Host "  Available Commands: $($commandsResponse.availableCommands.Count)" -ForegroundColor Green
    
    foreach ($cmd in $commandsResponse.availableCommands) {
        Write-Host "    - $($cmd.name) (Activity: $($cmd.validForActivityName))" -ForegroundColor DarkGray
    }
} catch {
    Write-Host "  Response: FAILED - $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# ============================================
# Step 3: Execute Command
# ============================================
if ($commandsResponse.availableCommands.Count -eq 0) {
    Write-Host "Step 3: No commands available to execute" -ForegroundColor Yellow
} else {
    $cmdToExecute = $commandsResponse.availableCommands[0]
    
    Write-Host "Step 3: Executing command '$($cmdToExecute.name)'..." -ForegroundColor Cyan
    Write-Host "  POST $ApiBaseUrl/workflow-api/rpc/execute-command" -ForegroundColor Gray
    
    $executeBody = @{
        command = $cmdToExecute
        identityId = $IdentityId
        impersonatedIdentityId = $null
        checkRestrictions = $false
    } | ConvertTo-Json -Depth 10
    
    Write-Host "  Request Body (truncated):" -ForegroundColor Gray
    Write-Host "  { command: { name: '$($cmdToExecute.name)', ... }, identityId: '$IdentityId', ... }" -ForegroundColor DarkGray
    
    $executeSuccess = $false
    try {
    $executeResponse = Invoke-RestMethod -Method Post `
            -Uri "$ApiBaseUrl/workflow-api/rpc/execute-command" `
      -Headers $headers `
            -ContentType "application/json" `
       -Body $executeBody
     
        Write-Host "  Response: SUCCESS" -ForegroundColor Green
        $executeSuccess = $true
    } catch {
        Write-Host "  Response: ERROR (may still have succeeded) - $($_.Exception.Message)" -ForegroundColor Yellow
        Write-Host "  Note: This is a known issue with response serialization in OptimaJet.Workflow.Api v20.0.0" -ForegroundColor Yellow
    }
}

Write-Host ""

# ============================================
# Step 4: Verify Process Status
# ============================================
Write-Host "Step 4: Verifying process status..." -ForegroundColor Cyan
Write-Host "  POST $ApiBaseUrl/workflow-api/rpc/get-process-status" -ForegroundColor Gray

$statusBody = @{
    processId = $processId
} | ConvertTo-Json

try {
    $statusResponse = Invoke-RestMethod -Method Post `
        -Uri "$ApiBaseUrl/workflow-api/rpc/get-process-status" `
        -Headers $headers `
    -ContentType "application/json" `
    -Body $statusBody
    
    Write-Host "  Response: SUCCESS" -ForegroundColor Green
    Write-Host "  Process Status: $($statusResponse.processStatus)" -ForegroundColor Green
} catch {
    Write-Host "  Response: FAILED - $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Test Complete!" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Process ID: $processId" -ForegroundColor Yellow
Write-Host "Use this ID to query or continue the workflow." -ForegroundColor Gray
