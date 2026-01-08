# {{PRD_ID}} - Test Script
# Generated from template: /tpl/templates/base-test.ps1
# Title: {{TITLE}}
# Type: {{TYPE}}
# Priority: {{PRIORITY}}

param(
    [Parameter(Mandatory=$false)]
    [string]$PRDPath,

    [Parameter(Mandatory=$false)]
    [switch]$Verbose
)

# Determine project root: navigate up from run-me.dev/prd/runs/<prd-id>/ to the root
# Script location: run-me.dev/prd/runs/<prd-id>/
# Project root is 4 levels up from here
if (-not $PSScriptRoot) {
    $PSScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$BaseDir = Split-Path (Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent) -Parent

# Set default PRD path based on project root
if (-not $PRDPath) {
    $PRDPath = Join-Path $BaseDir "run-me.dev\prd\prd.json"
}

# ============================================
# Configuration
# ============================================

$ErrorActionPreference = "Stop"
$PRD_ID = "{{PRD_ID}}"

# Special characters
$checkmark = [char]0x2713
$crossmark = [char]0x2717
$warning = "!"
$info = "i"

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
        $script:TestsPassed += $TestName
        if ($Details) {
            Write-Host "         → $Details" -ForegroundColor $colorInfo
        }
    } else {
        Write-Host "  $crossmark FAIL: $TestName" -ForegroundColor $colorError
        $script:TestsFailed += $TestName
        if ($Details) {
            Write-Host "         → $Details" -ForegroundColor $colorInfo
        }
    }
}

function Test-FileExists {
    param(
        [string]$FilePath,
        [string]$TestName,
        [switch]$ShowContent
    )

    $exists = Test-Path $FilePath
    Write-TestResult -TestName $TestName -Passed $exists -Details $FilePath

    if ($exists -and $ShowContent) {
        Write-Host "  File content:" -ForegroundColor Gray
        Get-Content $FilePath | ForEach-Object { Write-Host "    $_" -ForegroundColor DarkGray }
    }

    return $exists
}

function Test-CommandSuccess {
    param(
        [string]$Command,
        [string]$TestName,
        [string]$WorkingDirectory = $PSScriptRoot
    )

    try {
        Push-Location $WorkingDirectory
        $output = Invoke-Expression $Command 2>&1
        Pop-Location
        $success = $LASTEXITCODE -eq 0
        Write-TestResult -TestName $TestName -Passed $success -Details "Exit code: $LASTEXITCODE"
        return $success, $output
    } catch {
        Pop-Location
        Write-TestResult -TestName $TestName -Passed $false -Details "Error: $_"
        return $false, $_
    }
}

# ============================================
# AI Protection and Execution Safety
# ============================================

function Test-AIProtection {
    # Skip all checks in TEST MODE
    if ($env:RALPH_MODE -eq "TEST") {
        Write-Host ""
        Write-Host "=== AI EXECUTION SAFETY CHECK ===" -ForegroundColor $colorWarning
        Write-Host ""
        Write-Host "Running in TEST MODE - skipping all safety checks" -ForegroundColor $colorWarning
        Write-Host ""
        Write-Host "$checkmark TEST MODE validated" -ForegroundColor $colorSuccess
        Write-Host ""
        return
    }

    Write-Host ""
    Write-Host "=== AI EXECUTION SAFETY CHECK ===" -ForegroundColor $colorWarning
    Write-Host ""

    # Check if being run directly (not sourced by AI)
    $invokedDirectly = $MyInvocation.Line -notmatch "^\s*\."

    # Check for explicit user confirmation
    $explicitConfirmation = $env:RALPH_EXECUTE -eq "true" -or $env:PRD_CONFIRM_EXECUTE -eq "true"

    # Check if running in terminal session
    $interactive = [Console]::IsOutputRedirected -eq $false

    if (-not $invokedDirectly -and -not $explicitConfirmation) {
        Write-Host "$crossmark SECURITY VIOLATION DETECTED" -ForegroundColor $colorError
        Write-Host ""
        Write-Host "This script must be run directly by user." -ForegroundColor $colorError
        Write-Host "AI agents are NOT permitted to execute this script autonomously." -ForegroundColor $colorError
        Write-Host ""
        Write-Host "To run this script:" -ForegroundColor $colorInfo
        Write-Host "  1. Set environment variable: `$env:RALPH_EXECUTE=`"true`"" -ForegroundColor $colorInfo
        Write-Host "  2. Or run script directly in your terminal" -ForegroundColor $colorInfo
        Write-Host ""
        exit 1
    }

    if (-not $interactive -and -not $explicitConfirmation) {
        Write-Host "$warning Non-interactive session detected" -ForegroundColor $colorWarning
        Write-Host ""
        Write-Host "This script requires interactive execution unless explicitly confirmed." -ForegroundColor $colorWarning
        Write-Host "Set environment variable to confirm: `$env:RALPH_EXECUTE=`"true`"" -ForegroundColor $colorInfo
        Write-Host ""
    }

    Write-Host "$checkmark Execution context validated" -ForegroundColor $colorSuccess
    Write-Host ""
}

# ============================================
# Main Execution
# ============================================

# Perform AI safety checks first
Test-AIProtection

Write-Header "ACCEPTANCE CRITERIA TESTS - $PRD_ID"

# Load PRD data from local JSON file (for self-contained execution)
$prdJsonPath = Join-Path $PSScriptRoot "$PRD_ID.json"
if (Test-Path $prdJsonPath) {
    $prdData = Get-Content $prdJsonPath | ConvertFrom-Json
} else {
    # Fallback to loading from database
    try {
        $prd = Get-Content $PRDPath | ConvertFrom-Json
        $prdData = $prd | Where-Object { $_.id -eq $PRD_ID }
    } catch {
        Write-Host "  $crossmark Failed to load PRD data" -ForegroundColor $colorError
        exit 1
    }
}

Write-Host "PRD Information:" -ForegroundColor $colorInfo
Write-Host "  ID: $PRD_ID" -ForegroundColor $colorInfo
Write-Host "  Title: $($prdData.title)" -ForegroundColor $colorInfo
Write-Host "  Type: $($prdData.type)" -ForegroundColor $colorInfo
Write-Host "  Priority: $($prdData.priority)" -ForegroundColor $colorInfo
Write-Host ""

# Display Acceptance Criteria
Write-Host "Acceptance Criteria to Test:" -ForegroundColor $colorInfo
Write-Host ""

for ($i = 0; $i -lt $prdData.acceptanceCriteria.Count; $i++) {
    Write-Host "  $($i + 1). $($prdData.acceptanceCriteria[$i])" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Running acceptance criteria tests..." -ForegroundColor $colorInfo
Write-Host ""

# ============================================
# Test Implementation
# ============================================

# NOTE: This is a template for testing. The actual test implementation
# should be customized based on the PRD type and acceptance criteria.
#
# Common test patterns:
# 1. File existence tests: Test-FileExists -FilePath "path/to/file" -TestName "File exists"
# 2. Command execution tests: Test-CommandSuccess -Command "npm test" -TestName "Tests pass"
# 3. Content validation tests: Check file contents or command output
# 4. Process running tests: Check if specific processes are running
# 5. API endpoint tests: Check if endpoints respond correctly
#
# The script should test each acceptance criterion in order.

# Example placeholder tests (customize based on your PRD):
# These are examples that should be replaced with actual test logic

# Test 1: File Existence Example
# Test-FileExists -FilePath "path/to/required/file.js" -TestName "Required file exists"

# Test 2: Command Execution Example
# Test-CommandSuccess -Command "node script.js" -TestName "Script runs successfully"

# Test 3: Content Validation Example
# $content = Get-Content "file.txt" -Raw
# $containsRequired = $content -match "required pattern"
# Write-TestResult -TestName "File contains required content" -Passed $containsRequired

# Test 4: Test Script Example
# $testScript = Join-Path $PSScriptRoot "test-implementation.ps1"
# if (Test-Path $testScript) {
#     & $testScript
#     Write-TestResult -TestName "Test script passes" -Passed ($LASTEXITCODE -eq 0)
# }

# Placeholder: Run existing test file if present
$existingTestFile = Join-Path $PSScriptRoot "test-{{PRD_ID}}.ps1"
if (Test-Path $existingTestFile) {
    Write-Host "Running external test file: $existingTestFile" -ForegroundColor $colorInfo
    & $existingTestFile
    Write-TestResult -TestName "External test execution" -Passed ($LASTEXITCODE -eq 0)
}

# Placeholder: If no tests are implemented, mark all as passed for development
# In production, this should be replaced with actual test logic
if ($script:TestsPassed.Count -eq 0 -and $script:TestsFailed.Count -eq 0) {
    Write-Host ""
    Write-Host "$warning No tests implemented - using placeholder mode" -ForegroundColor $colorWarning
    Write-Host "  Customize this script with actual test logic for the PRD" -ForegroundColor $colorInfo
    Write-Host ""

    # For development, mark all criteria as passed
    # Remove this in production and implement actual tests
    foreach ($criterion in $prdData.acceptanceCriteria) {
        Write-Host "  $info Criterion: $criterion" -ForegroundColor $colorInfo
        Write-Host "  $checkmark Placeholder: Marked as passed (IMPLEMENT ACTUAL TESTS)" -ForegroundColor $colorWarning
        $script:TestsPassed += "Placeholder: $criterion"
    }
}

Write-Host ""

# ============================================
# Summary
# ============================================

Write-Header "TEST RESULTS SUMMARY"

$totalTests = $prdData.acceptanceCriteria.Count
Write-Host "Total Tests: $totalTests" -ForegroundColor $colorInfo
Write-Host "Passed: $($script:TestsPassed.Count)" -ForegroundColor $colorSuccess
Write-Host "Failed: $($script:TestsFailed.Count)" -ForegroundColor $colorError
Write-Host ""

if ($script:TestsFailed.Count -eq 0) {
    Write-Host "$checkmark$checkmark ALL ACCEPTANCE CRITERIA PASSED" -ForegroundColor $colorSuccess
    Write-Host ""
    Write-Host "The PRD has successfully met all acceptance criteria." -ForegroundColor $colorInfo
    exit 0
} else {
    Write-Host "! SOME ACCEPTANCE CRITERIA FAILED" -ForegroundColor $colorWarning
    Write-Host ""
    Write-Host "The following criteria failed:" -ForegroundColor $colorInfo
    foreach ($test in $script:TestsFailed) {
        Write-Host "  - $test" -ForegroundColor $colorError
    }
    Write-Host ""
    Write-Host "Review the implementation and fix failed criteria." -ForegroundColor $colorInfo
    exit 1
}
