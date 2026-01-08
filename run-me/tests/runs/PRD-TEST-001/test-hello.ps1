# Test script for hello.js
Write-Host "Running test for hello.js..."
$output = node hello.js 2>&1
if ("$output" -match "Hello, World!") {
    Write-Host "Test PASSED: Script outputs expected message" -ForegroundColor Green
    exit 0
} else {
    Write-Host "Test FAILED: Unexpected output: $output" -ForegroundColor Red
    exit 1
}
