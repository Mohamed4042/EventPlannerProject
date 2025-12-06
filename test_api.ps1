# FastAPI EventPlanner API Test Script (PowerShell)
$BaseUrl = "http://localhost:8000"

Write-Host "=== Testing FastAPI EventPlanner API ===" -ForegroundColor Cyan
Write-Host ""

# 1. Test root endpoint
Write-Host "1. Testing root endpoint..." -ForegroundColor Yellow
Invoke-RestMethod -Uri "$BaseUrl/" -Method Get
Write-Host ""

# 2. Sign up a new user
Write-Host "2. Signing up a new user..." -ForegroundColor Yellow
try {
    $signupBody = @{
        email = "test@example.com"
        password = "testpassword123"
    } | ConvertTo-Json
    
    Invoke-RestMethod -Uri "$BaseUrl/auth/signup" -Method Post -Body $signupBody -ContentType "application/json"
    Write-Host "User signed up successfully!" -ForegroundColor Green
} catch {
    Write-Host "Error: $_" -ForegroundColor Red
}
Write-Host ""

# 3. Login to get token
Write-Host "3. Logging in to get access token..." -ForegroundColor Yellow
try {
    $loginBody = @{
        email = "test@example.com"
        password = "testpassword123"
    } | ConvertTo-Json
    
    $loginResponse = Invoke-RestMethod -Uri "$BaseUrl/auth/login" -Method Post -Body $loginBody -ContentType "application/json"
    $token = $loginResponse.access_token
    Write-Host "Token received: $($token.Substring(0, 20))..." -ForegroundColor Green
} catch {
    Write-Host "Error: $_" -ForegroundColor Red
    $token = $null
}
Write-Host ""

# 4. Create an event (requires authentication)
if ($token) {
    Write-Host "4. Creating an event..." -ForegroundColor Yellow
    try {
        $eventBody = @{
            title = "Team Meeting"
            date = "2025-12-15"
            time = "14:00:00"
            location = "Conference Room A"
            description = "Monthly team sync meeting"
        } | ConvertTo-Json
        
        $headers = @{
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        }
        
        $event = Invoke-RestMethod -Uri "$BaseUrl/events/create" -Method Post -Body $eventBody -Headers $headers
        Write-Host "Event created with ID: $($event.id)" -ForegroundColor Green
        $eventId = $event.id
    } catch {
        Write-Host "Error: $_" -ForegroundColor Red
    }
    Write-Host ""
    
    # 5. Get organized events
    Write-Host "5. Getting organized events..." -ForegroundColor Yellow
    try {
        $events = Invoke-RestMethod -Uri "$BaseUrl/events/organized" -Method Get -Headers @{"Authorization" = "Bearer $token"}
        Write-Host "Found $($events.Count) organized events" -ForegroundColor Green
    } catch {
        Write-Host "Error: $_" -ForegroundColor Red
    }
    Write-Host ""
    
    # 6. Search events
    Write-Host "6. Searching events..." -ForegroundColor Yellow
    try {
        $searchResults = Invoke-RestMethod -Uri "$BaseUrl/events/search?keyword=meeting" -Method Get -Headers @{"Authorization" = "Bearer $token"}
        Write-Host "Found $($searchResults.Count) events matching 'meeting'" -ForegroundColor Green
    } catch {
        Write-Host "Error: $_" -ForegroundColor Red
    }
    Write-Host ""
}

Write-Host "=== Testing Complete ===" -ForegroundColor Cyan


