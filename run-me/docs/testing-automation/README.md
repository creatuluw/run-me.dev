# Testing Automation Guide

## Overview

Ralph provides comprehensive automated testing for web applications, eliminating the need for manual `npm test`, `npm typecheck`, or `npm run build` commands. The system automatically detects your project's technology stack and runs all relevant tests, providing unified feedback for the development loop.

## Philosophy

This testing approach is based on best practices from [Anthropic's research on effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents).

### Key Principles

1. **Automated Over Manual Testing**
   - All tests run automatically without manual intervention
   - Results are aggregated into unified, actionable reports
   - Development time is focused on implementation, not test execution

2. **Comprehensive Coverage**
   - **Unit Tests**: Verify individual components work correctly
   - **Type Checking**: Catch type errors before runtime
   - **Build Verification**: Ensure project compiles for production
   - **E2E Tests**: Validate complete user workflows

3. **Incremental Progress**
   - Each development iteration runs the full test suite
   - Features are marked complete only after all tests pass
   - Test failures provide specific, actionable feedback

4. **Self-Verification Before New Work**
   - Each iteration starts by verifying existing functionality works
   - Prevents introducing regressions while implementing new features
   - Ensures clean state before proceeding

5. **Structured Feature Tracking**
   - Acceptance criteria are converted to testable features
   - Each feature has explicit test steps
   - Progress is tracked across iterations

### The Testing Loop

```
Iteration Start
    ↓
Run Comprehensive Tests (unit, typecheck, build, E2E)
    ↓
All Tests Pass?
    ├─ Yes → Mark Features Complete → Next Iteration
    └─ No  → Analyze Failures → Generate Feedback → Fix → Retry
```

## Architecture

### Components

1. **Playwright-Tests.psm1 Module** (`run/modules/Playwright-Tests.psm1`)
   - Core testing module with all functionality
   - Automated tech stack detection
   - Comprehensive test execution
   - Result aggregation and reporting
   - Feature list generation

2. **Tech Stack Detection**
   - Automatically identifies framework (SvelteKit, React, Next.js, etc.)
   - Detects TypeScript and configuration
   - Finds test frameworks (Jest, Vitest, Playwright)
   - Discovers available npm scripts

3. **Test Execution Engine**
   - Runs tests in sequence: unit → typecheck → build → E2E
   - Parses results from multiple test frameworks
   - Aggregates errors and warnings
   - Generates unified reports

4. **Development Loop Integration**
   - Runs tests in each iteration
   - Provides feedback to AI agent
   - Makes continuation decisions
   - Tracks progress over time

## How It Works

### Step 1: Automatic Tech Stack Detection

The system analyzes your project to understand what's available:

```powershell
$techStack = Get-ProjectTechStack -ProjectPath "E:\my-web-app"
```

**Detects:**
- Framework: SvelteKit, React, Next.js, Vue, Express, etc.
- TypeScript: Presence of tsconfig.json
- Test Framework: Jest, Vitest, Playwright
- Available Commands: test, typecheck, build, dev

**Output Example:**
```powershell
@{
    hasTypeScript = $true
    framework = "SvelteKit"
    hasTests = $true
    hasTypecheck = $true
    hasBuild = $true
    testCommand = "npm test"
    typecheckCommand = "npm run check"
    buildCommand = "npm run build"
    devCommand = "npm run dev"
    hasPlaywright = $true
    hasVitest = $false
    hasJest = $false
}
```

### Step 2: Comprehensive Test Execution

Run all tests with a single command:

```powershell
$allResults = Invoke-ComprehensiveTests `
    -ProjectPath "E:\my-web-app" `
    -PRDId "PRD-001" `
    -AcceptanceCriteria @("User can login", "Search works") `
    -BaseUrl "http://localhost:3000"
```

**Test Phases:**

#### Phase 1: Unit Tests
- Automatically runs `npm test`
- Parses results for pass/fail counts
- Captures error messages and stack traces
- Works with Jest, Vitest, Playwright, and other frameworks

#### Phase 2: Type Checking
- Automatically runs `npm run typecheck` or `npx tsc --noEmit`
- Reports all type errors with line numbers
- Counts warnings separately
- Supports TypeScript projects

#### Phase 3: Build Verification
- Automatically runs `npm run build`
- Verifies project compiles successfully
- Checks for build output directory
- Captures build errors and warnings

#### Phase 4: E2E Tests
- Runs Playwright end-to-end tests
- Tests all acceptance criteria
- Captures screenshots and videos on failures
- Provides detailed failure feedback

**Sample Output:**

```
════════════════════════════════════════════════════════════════════════════════
  COMPREHENSIVE TEST SUITE
════════════════════════════════════════════════════════════════════════════════

Step 1: Detecting Technology Stack...
─────────────────────────────────────────────────────────────────────
  Framework: SvelteKit
  TypeScript: True
  Unit Tests: True
  Typecheck: True
  Build: True

Step 2: Running Unit Tests (npm test)...
─────────────────────────────────────────────────────────────────────
  Result: 15/15 passed, 0 failed

Step 3: Running Typecheck...
─────────────────────────────────────────────────────────────────────
  Result: PASSED (0 errors)

Step 4: Running Build (npm run build)...
─────────────────────────────────────────────────────────────────────
  Result: PASSED (0 errors)

Step 5: Running Playwright E2E Tests...
─────────────────────────────────────────────────────────────────────
  Result: 3/3 passed, 0 failed

════════════════════════════════════════════════════════════════════════════════
  TEST SUMMARY
════════════════════════════════════════════════════════════════════════════════

  Overall: ✓ PASSED

  Phase Results:
    Unit Tests:   15/15
    Typecheck:   ✓ Passed
    Build:       ✓ Passed
    E2E Tests:   3/3

  Total: 18 passed, 0 failed
```

### Step 3: Feature List Tracking

Following Anthropic's pattern, the system creates a structured feature list:

```powershell
$featureListPath = New-FeatureList `
    -AcceptanceCriteria $criteria `
    -PRDId "AUTH-001"
```

**Output (feature-list.json):**
```json
{
  "prdId": "AUTH-001",
  "generatedAt": "2025-01-08T10:30:00.000Z",
  "totalFeatures": 3,
  "passedFeatures": 0,
  "failedFeatures": 3,
  "features": [
    {
      "id": "F-1",
      "category": "functional",
      "description": "User can login with valid credentials",
      "steps": [
        "Navigate to login page",
        "Enter valid credentials",
        "Click login/submit button",
        "Verify successful authentication",
        "Check for expected post-login state"
      ],
      "passes": false,
      "lastTested": null,
      "notes": ""
    },
    {
      "id": "F-2",
      "category": "functional",
      "description": "User can reset password via email",
      "steps": [
        "Navigate to reset password page",
        "Enter email address",
        "Submit reset request",
        "Verify email is sent",
        "Follow reset link and set new password"
      ],
      "passes": false,
      "lastTested": null,
      "notes": ""
    },
    {
      "id": "F-3",
      "category": "functional",
      "description": "User can update profile information",
      "steps": [
        "Navigate to profile page",
        "Edit profile information",
        "Save changes",
        "Verify profile is updated",
        "Check data persistence"
      ],
      "passes": false,
      "lastTested": null,
      "notes": ""
    }
  ]
}
```

### Step 4: Integration with Development Loop

The comprehensive testing integrates seamlessly:

```powershell
# In base-run-script.ps1 or development loop
$criteria = $feature.acceptanceCriteria
$projectPath = Join-Path $BaseDir "my-web-app"

# Run comprehensive tests in each iteration
$testResults = Invoke-ComprehensiveTests `
    -ProjectPath $projectPath `
    -PRDId $PRD_ID `
    -AcceptanceCriteria $criteria `
    -BaseUrl "http://localhost:3000"

# Check if all tests passed
if ($testResults.OverallSuccess) {
    # Mark PRD as complete
    Write-Host "✓ All acceptance criteria verified!"
    Update-Log -EventType "Achievement" -Event "All Tests Passed" -Details $testResults.Summary
    exit 0
} else {
    # Continue loop with feedback
    $feedback = $testResults.Summary
    
    # Save detailed feedback for AI
    $feedbackFile = Join-Path $PSScriptRoot "$PRD_ID-feedback.md"
    $feedback | Out-File -FilePath $feedbackFile -Encoding utf8 -Force
    
    # Feed feedback to AI for fixes
    Update-Log -EventType "Issue" -Event "Tests Failed" -Details "Need to fix: $($testResults.TotalFailed) failures"
    
    # Continue loop
    # ...
}
```

## API Reference

### Invoke-ComprehensiveTests

Runs all tests (unit, typecheck, build, E2E) and aggregates results.

**Parameters:**
- `ProjectPath` (string): Path to project root
- `PRDId` (string): PRD identifier
- `AcceptanceCriteria` (string[]): Array of acceptance criteria
- `BaseUrl` (string): Base URL for E2E testing (default: "http://localhost:3000")
- `Timeout` (int): Timeout for each test phase (default: 300 seconds)

**Returns:** Hashtable with:
- `NpmTest`: Unit test results
- `NpmTypecheck`: Typecheck results
- `NpmBuild`: Build results
- `PlaywrightE2E`: E2E test results
- `TotalPassed`: Total passed tests across all phases
- `TotalFailed`: Total failed tests across all phases
- `TotalTests`: Total tests across all phases
- `OverallSuccess`: Boolean indicating if all tests passed
- `Errors`: Array of error messages
- `Summary`: Formatted summary string

**Example:**
```powershell
$results = Invoke-ComprehensiveTests `
    -ProjectPath "E:\my-app" `
    -PRDId "PRD-001" `
    -AcceptanceCriteria @("User can login") `
    -BaseUrl "http://localhost:3000"

if ($results.OverallSuccess) {
    Write-Host "Success! $($results.TotalPassed) tests passed"
}
```

### Get-ProjectTechStack

Detects project technology stack and available commands.

**Parameters:**
- `ProjectPath` (string): Path to project root

**Returns:** Hashtable with:
- `hasTypeScript`: Boolean
- `framework`: String (framework name)
- `hasTests`: Boolean
- `hasTypecheck`: Boolean
- `hasBuild`: Boolean
- `testCommand`: String or null
- `typecheckCommand`: String or null
- `buildCommand`: String or null
- `devCommand`: String or null
- `hasPlaywright`: Boolean
- `hasVitest`: Boolean
- `hasJest`: Boolean

**Example:**
```powershell
$stack = Get-ProjectTechStack -ProjectPath "E:\my-app"
Write-Host "Framework: $($stack.framework)"
Write-Host "TypeScript: $($stack.hasTypeScript)"
Write-Host "Test Command: $($stack.testCommand)"
```

### Invoke-NpmTest

Runs unit tests and parses results.

**Parameters:**
- `ProjectPath` (string): Path to project root
- `TimeoutSeconds` (int): Maximum time to wait (default: 300)

**Returns:** Hashtable with:
- `Available`: Boolean
- `Command`: String (command run)
- `Passed`: Number of passed tests
- `Failed`: Number of failed tests
- `Total`: Total number of tests
- `Skipped`: Number of skipped tests
- `Duration`: Duration in milliseconds
- `Errors`: Array of error messages
- `Output`: Full test output
- `Success`: Boolean

**Example:**
```powershell
$testResults = Invoke-NpmTest -ProjectPath "E:\my-app"
Write-Host "Tests: $($testResults.Passed)/$($testResults.Total) passed"
if ($testResults.Errors) {
    $testResults.Errors | ForEach-Object { Write-Host $_ -ForegroundColor Red }
}
```

### Invoke-NpmTypecheck

Runs TypeScript type checking.

**Parameters:**
- `ProjectPath` (string): Path to project root

**Returns:** Hashtable with:
- `Available`: Boolean
- `Command`: String (command run)
- `Success`: Boolean
- `Errors`: Array of type errors
- `Warnings`: Array of warnings
- `Output`: Full typecheck output
- `ErrorCount`: Number of errors

**Example:**
```powershell
$typecheckResults = Invoke-NpmTypecheck -ProjectPath "E:\my-app"
if ($typecheckResults.Success) {
    Write-Host "No type errors!"
} else {
    Write-Host "$($typecheckResults.ErrorCount) type errors found"
    $typecheckResults.Errors | ForEach-Object { Write-Host $_ }
}
```

### Invoke-NpmBuild

Runs build verification.

**Parameters:**
- `ProjectPath` (string): Path to project root
- `TimeoutSeconds` (int): Maximum time to wait (default: 300)

**Returns:** Hashtable with:
- `Available`: Boolean
- `Command`: String (command run)
- `Success`: Boolean
- `Errors`: Array of build errors
- `Warnings`: Array of build warnings
- `Output`: Full build output
- `ErrorCount`: Number of errors
- `BuildPath`: Path to build output directory (if successful)

**Example:**
```powershell
$buildResults = Invoke-NpmBuild -ProjectPath "E:\my-app"
if ($buildResults.Success) {
    Write-Host "Build succeeded! Output: $($buildResults.BuildPath)"
}
```

### New-FeatureList

Creates structured feature list for progress tracking.

**Parameters:**
- `AcceptanceCriteria` (string[]): Array of acceptance criteria
- `PRDId` (string): PRD identifier
- `OutputPath` (string): Path to save JSON file (optional)

**Returns:** String (path to generated file)

**Example:**
```powershell
$criteria = @("User can login", "User can logout")
$featureList = New-FeatureList -AcceptanceCriteria $criteria -PRDId "AUTH-001"
```

### Get-TestSteps

Generates test steps for an acceptance criterion.

**Parameters:**
- `Criterion` (string): Acceptance criterion string

**Returns:** Array of test step strings

**Example:**
```powershell
$steps = Get-TestSteps -Criterion "User can login with valid credentials"
# Returns: @("Navigate to login page", "Enter valid credentials", 
#            "Click login/submit button", "Verify successful authentication",
#            "Check for expected post-login state")
```

## Best Practices

### 1. Always Use Comprehensive Tests

Use `Invoke-ComprehensiveTests` for complete validation in every iteration:

```powershell
# ✓ Good - runs all tests
$allResults = Invoke-ComprehensiveTests -ProjectPath $projectPath -PRDId $PRD_ID -AcceptanceCriteria $criteria

# ✗ Bad - only runs E2E tests
$e2eResults = Invoke-PlaywrightTests
```

### 2. Let It Detect Commands

Don't specify test commands manually - let the module detect them:

```powershell
# ✓ Good - auto-detects
$stack = Get-ProjectTechStack -ProjectPath $projectPath

# ✗ Bad - hard-coded
$testCommand = "npm test"  # Don't do this
```

### 3. Review Feature Lists

Generate and review feature lists to understand test scope:

```powershell
$featureList = New-FeatureList -AcceptanceCriteria $criteria -PRDId $PRD_ID
$features = Get-Content $featureList | ConvertFrom-Json
Write-Host "Testing $($features.totalFeatures) features"
```

### 4. Check Error Details

When tests fail, review detailed error messages:

```powershell
if (-not $allResults.OverallSuccess) {
    Write-Host "Errors:"
    $allResults.Errors | ForEach-Object {
        Write-Host "  - $_" -ForegroundColor Red
    }
}
```

### 5. Iterate Quickly

The automated testing enables fast iteration loops:

```powershell
for ($i = 1; $i -le $MAX_RETRIES; $i++) {
    $results = Invoke-ComprehensiveTests -ProjectPath $projectPath -PRDId $PRD_ID -AcceptanceCriteria $criteria
    
    if ($results.OverallSuccess) {
        Write-Host "✓ All tests passed on iteration $i"
        break
    }
    
    # Fix issues and retry
    Invoke-AIFixes -Feedback $results.Summary
}
```

### 6. Track Progress

Use feature list files to track which criteria are complete:

```powershell
# Load feature list
$features = Get-Content "feature-list.json" | ConvertFrom-Json

# Update status after testing
$features.features[0].passes = $true
$features.features[0].lastTested = (Get-Date).ToString("o")
$features.passedFeatures++

# Save updated list
$features | ConvertTo-Json -Depth 10 | Out-File "feature-list.json"
```

## Troubleshooting

### Module Can't Find package.json

**Problem:** `Get-ProjectTechStack` returns empty results

**Solution:** Ensure you're passing the correct project root path that contains `package.json`:

```powershell
# Check what's in the directory
Get-ChildItem "E:\my-app"

# Use the correct path
$stack = Get-ProjectTechStack -ProjectPath "E:\my-app"  # Not "E:\my-app\src"
```

### Tests Fail with "command not found"

**Problem:** `npm test` or similar commands fail

**Solution:** Ensure Node.js and npm are installed and accessible in PATH:

```powershell
# Check Node.js installation
node --version
npm --version

# If not installed, download from https://nodejs.org/
```

### Typecheck Fails with TS Errors

**Problem:** `Invoke-NpmTypecheck` reports type errors

**Solution:** Review error details and fix type issues in code:

```powershell
$typecheck = Invoke-NpmTypecheck -ProjectPath $projectPath
$typecheck.Errors | ForEach-Object {
    Write-Host $_ -ForegroundColor Yellow
}

# Common fixes:
# - Add proper type annotations
# - Use any type sparingly
# - Update type definitions: npm install -D @types/node
```

### Build Fails but Tests Pass

**Problem:** Unit tests pass but build fails

**Solution:** Build errors may indicate production-only issues:

```powershell
$buildResults = Invoke-NpmBuild -ProjectPath $projectPath
$buildResults.Errors | ForEach-Object {
    Write-Host $_ -ForegroundColor Red
}

# Common causes:
# - Missing dependencies
# - Environment variables not set
# - Production-specific configuration issues
```

### E2E Tests Timeout

**Problem:** Playwright E2E tests timeout

**Solution:** Ensure dev server is running on expected port:

```powershell
# Start dev server
cd E:\my-app
npm run dev

# In another terminal, run tests with correct base URL
$allResults = Invoke-ComprehensiveTests `
    -ProjectPath "E:\my-app" `
    -PRDId "PRD-001" `
    -AcceptanceCriteria $criteria `
    -BaseUrl "http://localhost:5173"  # Use correct port
```

### Tests Pass but Feature Not Working

**Problem:** All tests pass but feature doesn't work when tested manually

**Solution:** This indicates a gap in test coverage:

```powershell
# Review which criteria were actually tested
$features = Get-Content "feature-list.json" | ConvertFrom-Json
$features.features | Where-Object { $_.passes -eq $true } | ForEach-Object {
    Write-Host "Tested: $($_.description)"
    $_.steps | ForEach-Object { Write-Host "  - $_" }
}

# Add missing test steps or create manual tests
```

## Comparison: Manual vs Automated

| Aspect | Manual Testing | Automated Testing |
|--------|---------------|-------------------|
| **Execution** | Manual npm commands in multiple terminals | Single command runs all tests |
| **Tech Stack Detection** | Manual review of package.json | Automatic detection |
| **Coverage** | Inconsistent, often incomplete | Comprehensive (unit, typecheck, build, E2E) |
| **Results** | Scattered across terminals | Unified, aggregated report |
| **Feedback Time** | Minutes to hours | Seconds |
| **Error Detection** | Manual review of logs | Automatic parsing and highlighting |
| **Regression Testing** | Manual re-run, often skipped | Automatic on each iteration |
| **CI/CD Ready** | Requires setup and configuration | Built-in support |
| **Feature Tracking** | Manual spreadsheet or notes | Automated JSON feature list |
| **Development Speed** | Slow, interrupted by testing | Fast, continuous feedback |
| **Code Quality** | Variable, depends on diligence | Consistent, enforced by tests |

## Integration Examples

### Example 1: Simple PRD Execution

```powershell
# Load PRD
$prd = Get-Content "prd.json" | ConvertFrom-Json
$feature = $prd | Where-Object { $_.id -eq "PRD-001" }

# Run comprehensive tests
$results = Invoke-ComprehensiveTests `
    -ProjectPath "E:\my-web-app" `
    -PRDId $feature.id `
    -AcceptanceCriteria $feature.acceptanceCriteria `
    -BaseUrl "http://localhost:3000"

# Check result
if ($results.OverallSuccess) {
    Write-Host "✓ PRD $PRD_ID complete!"
    Update-PRDStatus -Id $PRD_ID -Status "DONE"
} else {
    Write-Host "✗ PRD $PRD_ID needs fixes"
}
```

### Example 2: Development Loop with Retries

```powershell
$MAX_RETRIES = 5
$RETRY_DELAY = 30  # seconds

for ($i = 1; $i -le $MAX_RETRIES; $i++) {
    Write-Host "Iteration $i of $MAX_RETRIES"
    
    # Run comprehensive tests
    $results = Invoke-ComprehensiveTests `
        -ProjectPath $projectPath `
        -PRDId $PRD_ID `
        -AcceptanceCriteria $criteria `
        -BaseUrl "http://localhost:3000"
    
    # Check if all tests passed
    if ($results.OverallSuccess) {
        Write-Host "✓ All tests passed!"
        Update-Log -EventType "Achievement" -Event "All Tests Passed" -Details "Iteration $i"
        break
    }
    
    # Generate feedback for AI
    $feedback = @"
# Test Results - Iteration $i

## Summary
- Total Tests: $($results.TotalTests)
- Passed: $($results.TotalPassed)
- Failed: $($results.TotalFailed)

## Errors
$($results.Errors | ForEach-Object { "- $_`n" })

## Action Required
Please fix the above issues and ensure all tests pass.
"@
    
    Save-Feedback -Content $feedback -Path "$PRD_ID-feedback-$i.md"
    Update-Log -EventType "Issue" -Event "Tests Failed" -Details "Iteration $i: $($results.TotalFailed) failures"
    
    # Wait before retry
    if ($i -lt $MAX_RETRIES) {
        Write-Host "Waiting $RETRY_DELAY seconds before retry..."
        Start-Sleep -Seconds $RETRY_DELAY
    }
}

if ($i -gt $MAX_RETRIES) {
    Write-Host "✗ Max retries reached. PRD failed."
    Update-PRDStatus -Id $PRD_ID -Status "FAILED"
}
```

### Example 3: Multi-Project Testing

```powershell
# Test multiple projects
$projects = @(
    @{ Path = "E:\frontend-app"; Name = "Frontend" },
    @{ Path = "E:\backend-api"; Name = "Backend" },
    @{ Path = "E:\admin-portal"; Name = "Admin Portal" }
)

$allResults = @()

foreach ($project in $projects) {
    Write-Host "Testing $($project.Name)..."
    
    $results = Invoke-ComprehensiveTests `
        -ProjectPath $project.Path `
        -PRDId "DEPLOY-001" `
        -AcceptanceCriteria @("Application runs without errors") `
        -BaseUrl "http://localhost:$($project.Port)"
    
    $projectResults = @{
        Name = $project.Name
        OverallSuccess = $results.OverallSuccess
        TotalPassed = $results.TotalPassed
        TotalFailed = $results.TotalFailed
    }
    
    $allResults += $projectResults
}

# Generate combined report
Write-Host ""
Write-Host "Combined Test Report:"
Write-Host "===================="

foreach ($result in $allResults) {
    $status = if ($result.OverallSuccess) { "✓ PASSED" } else { "✗ FAILED" }
    Write-Host "$($result.Name): $status ($($result.TotalPassed)/$($result.TotalPassed + $result.TotalFailed))"
}

if ($allResults.OverallSuccess -notcontains $false) {
    Write-Host ""
    Write-Host "✓ All projects ready for deployment!"
} else {
    Write-Host ""
    Write-Host "✗ Some projects need fixes before deployment."
}
```

## Future Enhancements

Planned improvements to the testing automation system:

1. **Visual Regression Testing**: Add screenshot comparison tests
2. **Performance Testing**: Integrate Lighthouse or similar tools
3. **Security Scanning**: Add automated security vulnerability scanning
4. **API Contract Testing**: Validate API responses against OpenAPI specs
5. **Accessibility Testing**: Automated WCAG compliance checking
6. **Load Testing**: Integrate tools like k6 or Artillery
7. **Test Parallelization**: Run multiple test phases in parallel
8. **Smart Caching**: Cache test results to speed up iterations
9. **Real-Time Monitoring**: Show test progress in real-time
10. **Historical Trends**: Track test performance over time

## Support

For issues or questions:

- Review this documentation
- Check inline help: `Get-Help <FunctionName>`
- Enable verbose mode: `$VerbosePreference = "Continue"`
- Review logs in `prd/logs/<prd-id>.md`
- Check generated feedback files in `prd/runs/<prd-id>/`

## Summary

Ralph's automated testing system provides comprehensive, reliable testing for web applications without requiring manual intervention. By automatically detecting your tech stack and running all relevant tests (unit, typecheck, build, E2E), the system ensures consistent code quality and enables rapid iteration during development.

The key benefits are:

- **No Manual Commands**: Never type `npm test`, `npm typecheck`, or `npm run build` again
- **Comprehensive Coverage**: All test types run automatically
- **Unified Reports**: All results aggregated into clear, actionable reports
- **Fast Feedback**: Test results in seconds, not minutes or hours
- **Regression Prevention**: Catch issues immediately
- **Measurable Progress**: Clear pass/fail metrics for each iteration

This approach, inspired by human engineering practices and proven in production with AI agents, provides the foundation for reliable, automated software development at scale.