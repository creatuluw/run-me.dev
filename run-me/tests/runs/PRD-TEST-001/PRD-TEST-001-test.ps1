# PRD-TEST-001 - Test Script
# Generated for PRD: Test PRD Verification

param(
    [Parameter(Mandatory=$false)]
    [string]$PRDPath
)

# Determine project root
$BaseDir = Split-Path (Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent) -Parent

# Set default PRD path
if (-not $PRDPath) {
    $PRDPath = Join-Path $BaseDir "run-me.dev\prd\prd.json"
}

# ============================================
# Configuration
# ============================================

$ErrorActionPreference = "Stop"
$PRD_ID = "PRD-TEST-001"

# Special characters
$checkmark = [char]0x2713
$crossmark = [char]0x2717

# Test results
$TestsPassed = @()
$TestsFailed = @()

# Colors
$colorHeader = "Cyan"
$colorSuccess = "Green"
$colorWarning = "Yellow"
$colorError = "Red"
$colorInfo = "Blue"

# ============================================
# Utility Functions
# ============================================

function Write-Header {
    param([string]$Title)
    $line = "=" * 70
    Write-Host ""
    Write-Host $line -ForegroundColor $colorHeader
    Write-Host "  $Title" -ForegroundColor $colorHeader
    Write-Host $line -ForegroundColor $colorHeader
    Write-Host ""
}

function Write-TestResult {
    param(
        [string]$TestName,
        [bool]$Passed,
        [string]$Details = ""
    )

    if ($Passed) {
        Write-Host "  $checkmark PASS: $TestName" -ForegroundColor $colorSuccess
        $TestsPassed += $TestName
        if ($Details) {
            Write-Host "         → $Details" -ForegroundColor $colorInfo
        }
    } else {
        Write-Host "  $crossmark FAIL: $TestName" -ForegroundColor $colorError
        $TestsFailed += $TestName
        if ($Details) {
            Write-Host "         → $Details" -ForegroundColor $colorInfo
        }
    }
}

# ============================================
# Main Execution
# ============================================

Write-Header "ACCEPTANCE CRITERIA TESTS - $PRD_ID"

# Load PRD
Write-Host "Loading PRD from database..." -ForegroundColor $colorInfo

if (-not (Test-Path $PRDPath)) {
    Write-Host "  $crossmark PRD file not found: $PRDPath" -ForegroundColor $colorError
    exit 1
}

try {
    $prd = Get-Content $PRDPath | ConvertFrom-Json
    $feature = $prd | Where-Object { $_.id -eq $PRD_ID }

    if (-not $feature) {
        Write-Host "  $crossmark PRD $PRD_ID not found in database" -ForegroundColor $colorError
        exit 1
    }

    Write-Host "  $checkmark PRD loaded" -ForegroundColor $colorSuccess
} catch {
    Write-Host "  $crossmark Failed to load PRD: $_" -ForegroundColor $colorError
    exit 1
}

Write-Host ""

# Display Acceptance Criteria
Write-Host "Acceptance Criteria to Test:" -ForegroundColor $colorInfo
Write-Host ""

for ($i = 0; $i -lt $feature.acceptanceCriteria.Count; $i++) {
    Write-Host "  $($i + 1). $($feature.acceptanceCriteria[$i])" -ForegroundColor Gray
}

Write-Host ""

# Run Tests
Write-Host "Running acceptance criteria tests..." -ForegroundColor $colorInfo
Write-Host ""

# Test 1: Create a simple hello.js script that logs 'Hello, World!'
Write-Host "Testing Criterion 1: Create a simple hello.js script that logs 'Hello, World!'" -ForegroundColor $colorInfo
$helloScriptPath = Join-Path $PSScriptRoot "hello.js"
$scriptExists = Test-Path $helloScriptPath
Write-TestResult -TestName "hello.js file exists" -Passed $scriptExists -Details $helloScriptPath

if ($scriptExists) {
    Write-Host "  Script content:" -ForegroundColor Gray
    Get-Content $helloScriptPath | ForEach-Object { Write-Host "    $_" -ForegroundColor DarkGray }
}
Write-Host ""

# Test 2: Run the script and verify it outputs the expected message
Write-Host "Testing Criterion 2: Run the script and verify it outputs the expected message" -ForegroundColor $colorInfo
try {
    $output = node $helloScriptPath 2>&1
    $outputString = $output -join "`n"
    $containsHello = $outputString -match "Hello, World!"
    Write-TestResult -TestName "Script outputs 'Hello, World!'" -Passed $containsHello -Details "Output: $outputString"
} catch {
    Write-TestResult -TestName "Script outputs 'Hello, World!'" -Passed $false -Details "Error: $_"
}
Write-Host ""

# Test 3: Create a test that validates the script execution
Write-Host "Testing Criterion 3: Create a test that validates the script execution" -ForegroundColor $colorInfo
$testScriptPath = Join-Path $PSScriptRoot "test-hello.ps1"
$testExists = Test-Path $testScriptPath

if (-not $testExists) {
    Write-Host "  Creating test script..." -ForegroundColor $colorWarning
    @"
# Test script for hello.js
Write-Host "Running test for hello.js..."
`$output = node hello.js 2>&1
if ("`$output" -match "Hello, World!") {
    Write-Host "Test PASSED: Script outputs expected message" -ForegroundColor Green
    exit 0
} else {
    Write-Host "Test FAILED: Unexpected output: `$output" -ForegroundColor Red
    exit 1
}
"@ | Out-File -FilePath $testScriptPath -Encoding utf8
    $testExists = Test-Path $testScriptPath
    Write-TestResult -TestName "Test script created" -Passed $testExists
} else {
    Write-TestResult -TestName "Test script exists" -Passed $testExists -Details $testScriptPath
}

# Run the test
if ($testExists) {
    Write-Host "  Running test script..." -ForegroundColor $colorInfo
    try {
        $null = & $testScriptPath
        $testPassed = ($LASTEXITCODE -eq 0)
        Write-TestResult -TestName "Test validation script passes" -Passed $testPassed -Details "Exit code: $LASTEXITCODE"
    } catch {
        Write-TestResult -TestName "Test validation script passes" -Passed $false -Details "Error: $_"
    }
}
Write-Host ""

# Test 4: Document the process in the log file
Write-Host "Testing Criterion 4: Document the process in the log file" -ForegroundColor $colorInfo
$logPath = Join-Path $BaseDir "run-me.dev\prd\logs\PRD-TEST-001.md"
$logExists = Test-Path $logPath

if ($logExists) {
    $content = Get-Content $logPath -Raw
    $hasContent = -not [string]::IsNullOrWhiteSpace($content)
    Write-TestResult -TestName "Log file exists and has content" -Passed $hasContent -Details "Path: $logPath, Size: $($content.Length) chars"
} else {
    Write-TestResult -TestName "Log file exists and has content" -Passed $false -Details "Log file not found"
}
Write-Host ""

# Summary
Write-Header "TEST RESULTS SUMMARY"

Write-Host "Total Tests: $($feature.acceptanceCriteria.Count)" -ForegroundColor $colorInfo
Write-Host "Passed: $($TestsPassed.Count)" -ForegroundColor $colorSuccess
Write-Host "Failed: $($TestsFailed.Count)" -ForegroundColor $colorError
Write-Host ""

if ($TestsFailed.Count -eq 0) {
    Write-Host "$checkmark$checkmark ALL ACCEPTANCE CRITERIA PASSED" -ForegroundColor $colorSuccess
    Write-Host ""
    Write-Host "The PRD has successfully met all acceptance criteria." -ForegroundColor $colorInfo
    exit 0
} else {
    Write-Host "! SOME ACCEPTANCE CRITERIA FAILED" -ForegroundColor $colorWarning
    Write-Host ""
    Write-Host "The following criteria failed:" -ForegroundColor $colorInfo
    foreach ($test in $TestsFailed) {
        Write-Host "  - $test" -ForegroundColor $colorError
    }
    Write-Host ""
    Write-Host "Review the implementation and fix failed criteria." -ForegroundColor $colorInfo
    exit 1
}
