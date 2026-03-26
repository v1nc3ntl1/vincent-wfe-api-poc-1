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
    [string]$DefaultSchemeCode = "basicscheme1",

    [Parameter(Mandatory = $false)]
    [string]$DefaultIdentityId = "admin"
)

$ErrorActionPreference = "Stop"

$script:BearerToken = $BearerToken
$script:LastTenantId = "Tenant2"
$script:LastProcessId = $null
$script:LastAvailableCommands = @()
$script:LastAvailableCommandsTenantId = $null
$script:LastAvailableCommandsProcessId = $null

$script:TenantDefinitions = @{
    "Tenant1" = @{
        tenantIds = @("Tenant1")
        persistenceProviderId = "Mssql"
        connectionString = "Server=localhost,14330;Database=tenant2a;User Id=SA;Password=P@ssw0rd;Encrypt=False;TrustServerCertificate=True;"
        databaseSchema = "dbo"
    }
    "Tenant2" = @{
        tenantIds = @("Tenant2")
        persistenceProviderId = "Mssql"
        connectionString = "Server=localhost,14330;Database=tenant3a;User Id=SA;Password=P@ssw0rd;Encrypt=False;TrustServerCertificate=True;"
        databaseSchema = "dbo"
    }
}

function Write-Section {
    param([string]$Text)

    Write-Host ""
    Write-Host $Text -ForegroundColor Yellow
}

function Write-Info {
    param([string]$Text)

    Write-Host $Text -ForegroundColor Green
}

function Write-WarningText {
    param([string]$Text)

    Write-Host $Text -ForegroundColor DarkYellow
}

function Write-ErrorText {
    param([string]$Text)

    Write-Host $Text -ForegroundColor Red
}

function Write-Json {
    param($Value)

    if ($null -ne $Value) {
        Write-Host ($Value | ConvertTo-Json -Depth 10)
    }
}

function New-Headers {
    param(
        [Parameter(Mandatory = $false)]
        [string]$TenantId
    )

    $headers = @{
        "Content-Type" = "application/json"
    }

    if (-not [string]::IsNullOrWhiteSpace($script:BearerToken)) {
        $headers["Authorization"] = "Bearer $script:BearerToken"
    }

    if (-not [string]::IsNullOrWhiteSpace($TenantId)) {
        $headers["Workflow-Api-Tenant-ID"] = $TenantId
    }

    return $headers
}

function Get-BearerToken {
    $authUri = "{0}/auth?name={1}&password={2}" -f $BaseUrl.TrimEnd('/'), [uri]::EscapeDataString($AuthName), [uri]::EscapeDataString($AuthPassword)

    Write-Host ""
    Write-Host "> GET $authUri" -ForegroundColor Cyan

    $token = Invoke-RestMethod -Method GET -Uri $authUri

    if ([string]::IsNullOrWhiteSpace($token)) {
        throw "Authentication endpoint did not return a bearer token."
    }

    Write-Info "Bearer token acquired successfully."
    return [string]$token
}

function Ensure-BearerToken {
    if ([string]::IsNullOrWhiteSpace($script:BearerToken)) {
        $script:BearerToken = Get-BearerToken
    }
}

function Write-RestError {
    param($ErrorRecord)

    Write-ErrorText $ErrorRecord.Exception.Message

    if ($ErrorRecord.ErrorDetails -and -not [string]::IsNullOrWhiteSpace($ErrorRecord.ErrorDetails.Message)) {
        Write-ErrorText $ErrorRecord.ErrorDetails.Message
    }
}

function Invoke-WfeRequest {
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

    Ensure-BearerToken

    $uri = "{0}{1}" -f $BaseUrl.TrimEnd('/'), $Path
    $headers = New-Headers -TenantId $TenantId

    Write-Host ""
    Write-Host "> $Method $uri" -ForegroundColor Cyan

    try {
        if ($null -ne $Body) {
            $jsonBody = $Body | ConvertTo-Json -Depth 10
            Write-Host $jsonBody -ForegroundColor DarkGray
            $response = Invoke-RestMethod -Method $Method -Uri $uri -Headers $headers -Body $jsonBody
        }
        else {
            $response = Invoke-RestMethod -Method $Method -Uri $uri -Headers $headers
        }

        if ($null -ne $response) {
            Write-Json $response
            return $response
        }

        Write-WarningText "<no content>"
        return $null
    }
    catch {
        Write-RestError $_
        return $null
    }
}

function Select-TenantId {
    param(
        [Parameter(Mandatory = $false)]
        [string]$Prompt = "Select tenant"
    )

    Write-Host "1. Tenant1"
    Write-Host "2. Tenant2"
    if (-not [string]::IsNullOrWhiteSpace($script:LastTenantId)) {
        Write-Host "Press Enter to use [$script:LastTenantId]"
    }

    $choice = Read-Host $Prompt
    if ([string]::IsNullOrWhiteSpace($choice)) {
        return $script:LastTenantId
    }

    switch ($choice.Trim()) {
        "1" { return "Tenant1" }
        "2" { return "Tenant2" }
        "Tenant1" { return "Tenant1" }
        "Tenant2" { return "Tenant2" }
        default {
            Write-WarningText "Invalid tenant selection."
            return $null
        }
    }
}

function Read-ValueOrDefault {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Prompt,

        [Parameter(Mandatory = $false)]
        [string]$DefaultValue
    )

    if ([string]::IsNullOrWhiteSpace($DefaultValue)) {
        return (Read-Host $Prompt)
    }

    $value = Read-Host "$Prompt [$DefaultValue]"
    if ([string]::IsNullOrWhiteSpace($value)) {
        return $DefaultValue
    }

    return $value
}

function Read-ProcessId {
    $defaultValue = if ($null -ne $script:LastProcessId) { [string]$script:LastProcessId } else { "" }
    $value = Read-ValueOrDefault -Prompt "Process Id" -DefaultValue $defaultValue

    if ([string]::IsNullOrWhiteSpace($value)) {
        Write-WarningText "Process Id is required."
        return $null
    }

    $guid = [Guid]::Empty
    if (-not [Guid]::TryParse($value, [ref]$guid)) {
        Write-WarningText "Invalid process id."
        return $null
    }

    return $guid
}

function Show-AllTenants {
    Invoke-WfeRequest -Method GET -Path "/tenants" | Out-Null
}

function Load-OrReloadTenant {
    $tenantId = Select-TenantId -Prompt "Load or reload which tenant"
    if ([string]::IsNullOrWhiteSpace($tenantId)) {
        return
    }

    $tenantDefinition = $script:TenantDefinitions[$tenantId]
    if ($null -eq $tenantDefinition) {
        Write-WarningText "Tenant definition not found."
        return
    }

    $response = Invoke-WfeRequest -Method POST -Path "/tenants" -Body $tenantDefinition
    if ($null -ne $response) {
        $script:LastTenantId = $tenantId
    }
}

function Start-WorkflowProcess {
    $tenantId = Select-TenantId -Prompt "Start process for which tenant"
    if ([string]::IsNullOrWhiteSpace($tenantId)) {
        return
    }

    $schemeCode = Read-ValueOrDefault -Prompt "Scheme code" -DefaultValue $DefaultSchemeCode
    if ([string]::IsNullOrWhiteSpace($schemeCode)) {
        Write-WarningText "Scheme code is required."
        return
    }

    $identityId = Read-ValueOrDefault -Prompt "Identity id" -DefaultValue $DefaultIdentityId
    $request = @{
        identityId = $identityId
    }

    $response = Invoke-WfeRequest -Method POST -Path "/custom/command/startprocess/$schemeCode" -Body $request -TenantId $tenantId
    if ($null -ne $response -and $null -ne $response.processId) {
        $script:LastTenantId = $tenantId
        $script:LastProcessId = [Guid]$response.processId
        Write-Info "Started process $($response.processId)."
    }
}

function Get-AvailableCommandsInternal {
    param(
        [Parameter(Mandatory = $true)]
        [Guid]$ProcessId,

        [Parameter(Mandatory = $true)]
        [string]$IdentityId,

        [Parameter(Mandatory = $true)]
        [string]$TenantId,

        [Parameter(Mandatory = $false)]
        [string]$CommandNameFilter
    )

    $request = @{
        processId = $ProcessId
        identityIds = @($IdentityId)
        commandNameFilter = $CommandNameFilter
        conditionCheck = $false
    }

    $response = Invoke-WfeRequest -Method POST -Path "/custom/command/getavailablecommand" -Body $request -TenantId $TenantId
    if ($null -ne $response -and $null -ne $response.availableCommands) {
        $script:LastTenantId = $TenantId
        $script:LastProcessId = $ProcessId
        $script:LastAvailableCommands = @($response.availableCommands)
        $script:LastAvailableCommandsTenantId = $TenantId
        $script:LastAvailableCommandsProcessId = $ProcessId

        for ($i = 0; $i -lt $script:LastAvailableCommands.Count; $i++) {
            $command = $script:LastAvailableCommands[$i]
            Write-Host ("[{0}] {1} | activity={2} | state={3}" -f $i, $command.name, $command.validForActivityName, $command.validForStateName) -ForegroundColor Green
        }
    }
    else {
        $script:LastAvailableCommands = @()
        $script:LastAvailableCommandsTenantId = $null
        $script:LastAvailableCommandsProcessId = $null
    }

    return $response
}

function Check-AvailableCommands {
    $tenantId = Select-TenantId -Prompt "Check commands for which tenant"
    if ([string]::IsNullOrWhiteSpace($tenantId)) {
        return
    }

    $processId = Read-ProcessId
    if ($null -eq $processId) {
        return
    }

    $identityId = Read-ValueOrDefault -Prompt "Identity id" -DefaultValue $DefaultIdentityId
    $commandNameFilter = Read-ValueOrDefault -Prompt "Command filter (blank for all)" -DefaultValue ""

    Get-AvailableCommandsInternal -ProcessId $processId -IdentityId $identityId -TenantId $tenantId -CommandNameFilter $commandNameFilter | Out-Null
}

function Execute-WorkflowCommand {
    $tenantId = Select-TenantId -Prompt "Execute command for which tenant"
    if ([string]::IsNullOrWhiteSpace($tenantId)) {
        return
    }

    $processId = Read-ProcessId
    if ($null -eq $processId) {
        return
    }

    $identityId = Read-ValueOrDefault -Prompt "Identity id" -DefaultValue $DefaultIdentityId

    $commands = @()
    if ($script:LastAvailableCommandsTenantId -eq $tenantId -and $script:LastAvailableCommandsProcessId -eq $processId -and $script:LastAvailableCommands.Count -gt 0) {
        $commands = @($script:LastAvailableCommands)
    }
    else {
        $response = Get-AvailableCommandsInternal -ProcessId $processId -IdentityId $identityId -TenantId $tenantId -CommandNameFilter ""
        if ($null -ne $response -and $null -ne $response.availableCommands) {
            $commands = @($response.availableCommands)
        }
    }

    if ($commands.Count -eq 0) {
        Write-WarningText "No available commands found for this process."
        return
    }

    $indexInput = Read-Host "Select command index"
    $selectedIndex = -1
    if (-not [int]::TryParse($indexInput, [ref]$selectedIndex) -or $selectedIndex -lt 0 -or $selectedIndex -ge $commands.Count) {
        Write-WarningText "Invalid command index."
        return
    }

    $request = @{
        processId = $processId
        identityIds = @($identityId)
        workflowCommand = $commands[$selectedIndex]
    }

    $response = Invoke-WfeRequest -Method POST -Path "/custom/command/executecommand" -Body $request -TenantId $tenantId
    if ($null -ne $response) {
        $script:LastTenantId = $tenantId
        $script:LastProcessId = $processId
    }
}

function Show-ProcessState {
    $tenantId = Select-TenantId -Prompt "Show process state for which tenant"
    if ([string]::IsNullOrWhiteSpace($tenantId)) {
        return
    }

    $processId = Read-ProcessId
    if ($null -eq $processId) {
        return
    }

    $response = Invoke-WfeRequest -Method GET -Path "/workflow-api/data/processes/$processId" -TenantId $tenantId
    if ($null -ne $response) {
        Write-Info ("Current activity: {0}" -f $response.activityName)
        Write-Info ("Current state: {0}" -f $response.stateName)
        $script:LastTenantId = $tenantId
        $script:LastProcessId = $processId
    }
}

function Show-Menu {
    Write-Section "Workflow Engine interactive CLI"
    Write-Host ("BaseUrl: {0}" -f $BaseUrl)
    Write-Host ("Last tenant: {0}" -f $(if ($script:LastTenantId) { $script:LastTenantId } else { "<none>" }))
    Write-Host ("Last process: {0}" -f $(if ($script:LastProcessId) { $script:LastProcessId } else { "<none>" }))
    Write-Host ""
    Write-Host "1. Show all WFE runtime tenants"
    Write-Host "2. Load / Reload WFE with tenant 1 or 2"
    Write-Host "3. Start a workflow process"
    Write-Host "4. Check available command of a process"
    Write-Host "5. Execute a command"
    Write-Host "6. See current activity or state of a process"
    Write-Host "0. Exit"
}

$exitRequested = $false
while (-not $exitRequested) {
    Show-Menu
    $choice = Read-Host "Choose an option"

    switch ($choice) {
        "1" { Show-AllTenants }
        "2" { Load-OrReloadTenant }
        "3" { Start-WorkflowProcess }
        "4" { Check-AvailableCommands }
        "5" { Execute-WorkflowCommand }
        "6" { Show-ProcessState }
        "0" { $exitRequested = $true }
        default { Write-WarningText "Unknown option." }
    }
}
