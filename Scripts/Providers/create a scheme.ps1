$ApiBaseUrl = "http://localhost:5108"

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

try {
  Invoke-RestMethod -Method Post -Uri "$ApiBaseUrl/workflow-api/data/schemes/SimpleWF" `
    -Headers @{ accept="application/json"; Authorization = "Bearer $token" } `
    -ContentType "application/json" -Body (Get-Content C:\projects\WorkflowEngineApi.NET\SimpleWF.json -Raw)
} catch {
  $_.Exception.Response | Format-List *
}

Write-Host "  Scheme creation successful!" -ForegroundColor Green