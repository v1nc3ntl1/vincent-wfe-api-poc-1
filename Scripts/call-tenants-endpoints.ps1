param(
    [Parameter(Mandatory = $false)]
    [string]$BaseUrl = "https://localhost:7169/",

    [Parameter(Mandatory = $false)]
    [string]$BearerToken,

    [Parameter(Mandatory = $false)]
    [string]$AuthName = "admin",

    [Parameter(Mandatory = $false)]
    [string]$AuthPassword = "admin",

    [Parameter(Mandatory = $false)]
    [string]$SchemeCode = "basicscheme1",

    [Parameter(Mandatory = $false)]
    [string]$IdentityId = "admin",

    [Parameter(Mandatory = $false)]
    [switch]$KeepTenants
)

$ErrorActionPreference = "Stop"

function New-Headers {
    $headers = @{
        "Content-Type" = "application/json"
    }

    if (-not [string]::IsNullOrWhiteSpace($script:BearerToken)) {
        $headers["Authorization"] = "Bearer $script:BearerToken"
    }
    
    return $headers
}

function Get-BearerToken {
    $authUri = "{0}/auth?name={1}&password={2}" -f $BaseUrl.TrimEnd('/'), [uri]::EscapeDataString($AuthName), [uri]::EscapeDataString($AuthPassword)

    Write-Host "" 
    Write-Host "> GET $authUri" -ForegroundColor Cyan

    $token = Invoke-RestMethod -Method GET -Uri $authUri

    if ([string]::IsNullOrWhiteSpace($token)) {
        throw "Authentication endpoint did not return a Bearer token."
    }

    Write-Host "Got token: '$token'"
    return [string]$token
}

function Invoke-TenantRequest {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet("GET", "POST", "DELETE")]
        [string]$Method,

        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter(Mandatory = $false)]
        $Body,

        [Parameter(Mandatory = $false)]
        [string]$TenantId
    )

    $uri = "{0}{1}" -f $BaseUrl.TrimEnd('/'), $Path
    $headers = New-Headers

    if (-not [string]::IsNullOrWhiteSpace($TenantId)) {
        $headers["Workflow-Api-Tenant-ID"] = $TenantId
    }

    Write-Host "" 
    Write-Host "> $Method $uri" -ForegroundColor Cyan

    if ($null -ne $Body) {
        $jsonBody = $Body | ConvertTo-Json -Depth 10
        Write-Host $jsonBody -ForegroundColor DarkGray
        $response = Invoke-RestMethod -Method $Method -Uri $uri -Headers $headers -Body $jsonBody
    }
    else {
        $response = Invoke-RestMethod -Method $Method -Uri $uri -Headers $headers
    }

    if ($null -ne $response) {
        Write-Host ($response | ConvertTo-Json -Depth 10)
        return $response
    }
    else {
        Write-Host "<no content>" -ForegroundColor DarkYellow
        return $null
    }
}

$tenant1 = @{
    tenantIds = @("Tenant1")
    persistenceProviderId = "Mssql"
    connectionString = "Server=localhost,14330;Database=tenant2a;User Id=SA;Password=P@ssw0rd;Encrypt=False;TrustServerCertificate=True;"
    dataProviderCreationOptions = @{
        databaseSchema = "dbo"
    }
}

$tenant2 = @{
    tenantIds = @("Tenant2")
    persistenceProviderId = "Mssql"
    connectionString = "Server=localhost,14330;Database=tenant3a;User Id=SA;Password=P@ssw0rd;Encrypt=False;TrustServerCertificate=True;"
    dataProviderCreationOptions = @{
        databaseSchema = "dbo"
    }
}

Write-Host "Calling tenant endpoints at $BaseUrl" -ForegroundColor Yellow

if ([string]::IsNullOrWhiteSpace($BearerToken)) {
    $script:BearerToken = Get-BearerToken
    Write-Host "Bearer token acquired successfully." -ForegroundColor Green
}

Write-Host "Calling /tenants"

# load/reload wfe runtime with Tenant 1
Invoke-TenantRequest -Method POST -Path "/tenants" -Body $tenant1
# load/reload wfe runtime with Tenant 2
Invoke-TenantRequest -Method POST -Path "/tenants" -Body $tenant2

# get the runtime tenant list
Invoke-TenantRequest -Method GET -Path "/tenants"

$startProcessRequest = @{
    identityId = $IdentityId
}

# start a workflow process
$startProcessResponse = Invoke-TenantRequest -Method POST -Path "/custom/command/startprocess/$SchemeCode" -Body $startProcessRequest -TenantId "Tenant2"

if ($null -ne $startProcessResponse -and $null -ne $startProcessResponse.processId) {
    $getAvailableCommandsRequest = @{
        processId = $startProcessResponse.processId
        identityIds = @($IdentityId)
        commandNameFilter = "submit"
        conditionCheck = $false
    }

    # Get available Commands
    $getAvailableCommandsResponse = Invoke-TenantRequest -Method POST -Path "/custom/command/getavailablecommand" -Body $getAvailableCommandsRequest -TenantId "Tenant2"

    if ($null -ne $getAvailableCommandsResponse -and $null -ne $getAvailableCommandsResponse.availableCommands -and $getAvailableCommandsResponse.availableCommands.Count -gt 0) {
        $executeCommandRequest = @{
            processId = $startProcessResponse.processId
            identityIds = @($IdentityId)
            workflowCommand = $getAvailableCommandsResponse.availableCommands[0]
        }

        # Execute a Command
        Invoke-TenantRequest -Method POST -Path "/custom/command/executecommand" -Body $executeCommandRequest -TenantId "Tenant2"

        $getAvailableCommandsRequest.commandNameFilter = ""
        $getAvailableCommandsResponse = Invoke-TenantRequest -Method POST -Path "/custom/command/getavailablecommand" -Body $getAvailableCommandsRequest -TenantId "Tenant2"

        $executeCommandRequest.workflowCommand = $getAvailableCommandsResponse.availableCommands[1]
        Invoke-TenantRequest -Method POST -Path "/custom/command/executecommand" -Body $executeCommandRequest -TenantId "Tenant2"

        $getAvailableCommandsRequest.commandNameFilter = ""
        $getAvailableCommandsResponse = Invoke-TenantRequest -Method POST -Path "/custom/command/getavailablecommand" -Body $getAvailableCommandsRequest -TenantId "Tenant2"

    }
    else {
        Write-Host "Skipping ExecuteCommand because no available command was returned." -ForegroundColor DarkYellow
    }
}
else {
    Write-Host "Skipping GetAvailableCommands because StartProcessInstance did not return a processId." -ForegroundColor DarkYellow
}

if (-not $KeepTenants) {
    Invoke-TenantRequest -Method DELETE -Path "/tenants/Tenant1"
    Invoke-TenantRequest -Method DELETE -Path "/tenants/Tenant2"
    Invoke-TenantRequest -Method GET -Path "/tenants"
}
else {
    Write-Host "Skipping tenant deletion because -KeepTenants was specified." -ForegroundColor Yellow
}

