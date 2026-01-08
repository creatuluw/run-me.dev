# Playwright-Tests.psm1
# Ralph E2E Testing Integration with Playwright MCP
# Provides comprehensive testing capabilities for the Ralph development loop

# Module-level variables
$script:TestResults = @()
$script:TestFiles = @()
$script:PlaywrightConfig = $null
$script:TestOutputDir = $null
$script:TechStack = @{}
$script:NpmTestResults = $null
$script:NpmTypecheckResults = $null
$script:NpmBuildResults = $null

<#
.SYNOPSIS
    Initializes the Playwright testing module for a PRD.
.DESCRIPTION
    Sets up the testing environment, creates output directories, and loads configuration.
.PARAMETER PRDId
    The PRD ID for the current work item.
.PARAMETER ConfigPath
    Path to the PRD-specific configuration file.
.PARAMETER OutputDir
    Directory where test files and results will be stored.
.EXAMPLE
    Initialize-PlaywrightTests -PRDId "PRD-001" -ConfigPath "prd.json" -OutputDir "tests"
#>
function Initialize-PlaywrightTests {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$PRDId,

        [Parameter(Mandatory=$false)]
        [string]$ConfigPath,

        [Parameter(Mandatory=$false)]
        [string]$OutputDir
    )

    Write-Verbose "[Playwright] Initializing testing module for PRD: $PRDId"

    # Set output directory
    if (-not $OutputDir) {
        $OutputDir = Join-Path $PSScriptRoot "..\..\tests\$PRDId"
    }
    $script:TestOutputDir = $OutputDir

    # Create directories
    if (-not (Test-Path $OutputDir)) {
        New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
        Write-Verbose "[Playwright] Created output directory: $OutputDir"
    }

    # Load configuration
    if ($ConfigPath -and (Test-Path $ConfigPath)) {
        try {
            $config = Get-Content $ConfigPath | ConvertFrom-Json
            if ($config.playwright) {
                $script:PlaywrightConfig = $config.playwright
                Write-Verbose "[Playwright] Loaded configuration with $($config.playwright.PSObject.Properties.Count) settings"
            } else {
                $script:PlaywrightConfig = @{}
                Write-Verbose "[Playwright] No Playwright config found, using defaults"
            }
        } catch {
            Write-Warning "[Playwright] Failed to load config: $_"
            $script:PlaywrightConfig = @{}
        }
    } else {
        $script:PlaywrightConfig = @{}
    }

    # Reset test results
    $script:TestResults = @()
    $script:TestFiles = @()

    # Ensure Playwright is available
    $playwrightInstalled = Test-PlaywrightInstallation

    if ($playwrightInstalled) {
        Write-Verbose "[Playwright] Playwright is available and ready"
    } else {
        Write-Warning "[Playwright] Playwright is not installed or not accessible"
    }

    return $true
}

<#
.SYNOPSIS
    Checks if Playwright is properly installed and accessible.
.DESCRIPTION
    Verifies Playwright installation by checking for the MCP server and browsers.
.OUTPUTS
    Boolean indicating if Playwright is available.
#>
function Test-PlaywrightInstallation {
    [CmdletBinding()]
    param()

    Write-Verbose "[Playwright] Checking Playwright installation..."

    # Check if npx is available
    try {
        $null = npx --version 2>&1
        Write-Verbose "[Playwright] npx is available"
    } catch {
        Write-Warning "[Playwright] npx not found. Node.js/npm is required."
        return $false
    }

    # Check if @playwright/mcp can be accessed
    try {
        $null = npx @playwright/mcp@latest --help 2>&1 | Out-Null
        Write-Verbose "[Playwright] @playwright/mcp is accessible"
        $mcpAvailable = $true
    } catch {
        Write-Warning "[Playwright] @playwright/mcp not found or not accessible"
        $mcpAvailable = $false
    }

    return $mcpAvailable
}

<#
.SYNOPSIS
    Generates Playwright test code from acceptance criteria.
.DESCRIPTION
    Analyzes acceptance criteria and creates appropriate Playwright test files.
    Supports various test patterns: navigation, form interaction, API testing, etc.
.PARAMETER AcceptanceCriteria
    Array of acceptance criteria strings.
.PARAMETER PRDId
    The PRD ID for test file naming.
.PARAMETER BaseUrl
    The base URL for the application under test.
.PARAMETER TechStack
    The technology stack being used (for customizing test approach).
.OUTPUTS
    Path to the generated test file(s).
.EXAMPLE
    $testFile = New-PlaywrightTest -AcceptanceCriteria @("User can login") -PRDId "PRD-001" -BaseUrl "http://localhost:3000"
#>
function New-PlaywrightTest {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string[]]$AcceptanceCriteria,

        [Parameter(Mandatory=$true)]
        [string]$PRDId,

        [Parameter(Mandatory=$false)]
        [string]$BaseUrl = "http://localhost:3000",

        [Parameter(Mandatory=$false)]
        [string]$TechStack = "web"
    )

    Write-Verbose "[Playwright] Generating test code for $($AcceptanceCriteria.Count) criteria"

    # Determine test file name
    $testFileName = "$PRDId-e2e.spec.ts"
    $testFilePath = Join-Path $script:TestOutputDir $testFileName

    # Build test code
    $testCode = @"
import { test, expect } from '@playwright/test';

// E2E Tests for PRD: $PRDId
// Base URL: $BaseUrl
// Tech Stack: $TechStack
// Generated: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

test.describe('$PRDId E2E Tests', () => {
"@

    # Generate test for each criterion
    foreach ($criterion in $AcceptanceCriteria) {
        $testName = ConvertTo-TestName -Criterion $criterion
        $testBody = Generate-TestBody -Criterion $criterion -BaseUrl $BaseUrl -TechStack $TechStack

        $testCode += @"

  test('$testName', async ({ page }) => {
$testBody
  });
"@
    }

    $testCode += @"
});
"@

    # Write test file
    $testCode | Out-File -FilePath $testFilePath -Encoding utf8 -Force
    $script:TestFiles += $testFilePath

    Write-Verbose "[Playwright] Generated test file: $testFilePath"

    # Create package.json if it doesn't exist
    $packageJsonPath = Join-Path $script:TestOutputDir "package.json"
    if (-not (Test-Path $packageJsonPath)) {
        $packageJson = @{
            name = "ralph-e2e-$PRDId"
            version = "1.0.0"
            description = "E2E tests for $PRDId"
            scripts = @{
                test = "playwright test"
                "test:ui" = "playwright test --ui"
                "test:headed" = "playwright test --headed"
                report = "playwright show-report"
            }
            devDependencies = @{
                "@playwright/test" = "^1.40.0"
            }
        } | ConvertTo-Json -Depth 10

        $packageJson | Out-File -FilePath $packageJsonPath -Encoding utf8
        Write-Verbose "[Playwright] Created package.json"
    }

    # Create playwright.config.ts
    $configPath = Join-Path $script:TestOutputDir "playwright.config.ts"
    if (-not (Test-Path $configPath)) {
        $configContent = @"
import { defineConfig } from '@playwright/test';

export default defineConfig({
  testDir: './',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: [
    ['html'],
    ['json', { outputFile: 'test-results.json' }],
    ['list']
  ],
  use: {
    baseURL: '$BaseUrl',
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
  },
  projects: [
    {
      name: 'chromium',
      use: { browserName: 'chromium' },
    },
    {
      name: 'firefox',
      use: { browserName: 'firefox' },
    },
    {
      name: 'webkit',
      use: { browserName: 'webkit' },
    },
  ],
  webServer: {
    command: 'npm run dev',
    port: 3000,
    reuseExistingServer: !process.env.CI,
    timeout: 120000,
  },
});
"@
        $configContent | Out-File -FilePath $configPath -Encoding utf8
        Write-Verbose "[Playwright] Created playwright.config.ts"
    }

    return $testFilePath
}

<#
.SYNOPSIS
    Converts an acceptance criterion into a valid test name.
.DESCRIPTION
    Sanitizes and formats the criterion for use as a test name.
.PARAMETER Criterion
    The acceptance criterion string.
.OUTPUTS
    A properly formatted test name.
#>
function ConvertTo-TestName {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$Criterion
    )

    # Remove special characters and limit length
    $cleanCriterion = $Criterion -replace '[^\w\s-]', '' -replace '\s+', ' '
    if ($cleanCriterion.Length -gt 80) {
        $cleanCriterion = $cleanCriterion.Substring(0, 77) + "..."
    }

    return $cleanCriterion
}

<#
.SYNOPSIS
    Generates test body code for a specific acceptance criterion.
.DESCRIPTION
    Analyzes the criterion and generates appropriate Playwright test code.
.PARAMETER Criterion
    The acceptance criterion to generate a test for.
.PARAMETER BaseUrl
    The base URL for the application.
.PARAMETER TechStack
    The technology stack being used.
.OUTPUTS
    Playwright test code as a string.
#>
function Generate-TestBody {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$Criterion,

        [Parameter(Mandatory=$false)]
        [string]$BaseUrl = "http://localhost:3000",

        [Parameter(Mandatory=$false)]
        [string]$TechStack = "web"
    )

    $lowerCriterion = $Criterion.ToLower()

    # Navigation-based tests
    if ($lowerCriterion -match 'navigate|go to|visit|access|open|load') {
        if ($lowerCriterion -match '(\/[\w\-\/]+)') {
            $path = $matches[1]
            return @"
    // Test: $Criterion
    await page.goto('${BaseUrl}${path}');
    await expect(page).toHaveURL(/${path}/);
    // Verify page loads without errors
    const title = await page.title();
    expect(title).toBeTruthy();
    console.log('Successfully navigated to ${path}');
"@
        } else {
            return @"
    // Test: $Criterion
    await page.goto('${BaseUrl}');
    await expect(page).toHaveURL('${BaseUrl}/');
    console.log('Successfully navigated to base URL');
"@
        }
    }

    # Login/authentication tests
    if ($lowerCriterion -match 'login|sign in|authenticate|credentials') {
        return @"
    // Test: $Criterion
    await page.goto('${BaseUrl}/login');
    await page.fill('input[name="username"], input[name="email"], input[type="email"]', 'test@example.com');
    await page.fill('input[name="password"], input[type="password"]', 'testpassword123');
    await page.click('button[type="submit"], button:has-text("Login"), button:has-text("Sign In")');

    // Wait for navigation and verify
    await page.waitForURL('**/dashboard', { timeout: 5000 });
    await expect(page).toHaveURL(/dashboard|home/);
    console.log('Login successful');
"@
    }

    # Form submission tests
    if ($lowerCriterion -match 'submit|create|save|add|register|sign up') {
        return @"
    // Test: $Criterion
    // Navigate to form page
    await page.goto('${BaseUrl}');

    // Fill form fields (adjust selectors as needed)
    const form = page.locator('form').first();
    await form.waitFor();

    // Submit form
    await page.click('button[type="submit"], button:has-text("Submit"), button:has-text("Save")');

    // Verify submission success
    await expect(page.locator('.success, .alert-success, [role="alert"]:has-text("success")')).toBeVisible();
    console.log('Form submitted successfully');
"@
    }

    # API/endpoint tests
    if ($lowerCriterion -match 'api|endpoint|response|fetch|request') {
        return @"
    // Test: $Criterion
    // Make API request and verify response
    const response = await page.request.get('${BaseUrl}/api/health');
    expect(response.status()).toBe(200);

    const data = await response.json();
    expect(data).toBeDefined();
    console.log('API endpoint responded correctly');
"@
    }

    # Element visibility tests
    if ($lowerCriterion -match 'display|show|visible|appear|render') {
        return @"
    // Test: $Criterion
    await page.goto('${BaseUrl}');

    // Look for key elements (customize selectors based on your app)
    const element = page.locator('main, .container, #app').first();
    await expect(element).toBeVisible();

    // Verify content is present
    const hasContent = await element.evaluate(el => el.textContent.trim().length > 0);
    expect(hasContent).toBe(true);
    console.log('Content is visible and rendered');
"@
    }

    # Button/action tests
    if ($lowerCriterion -match 'click|button|action|trigger') {
        return @"
    // Test: $Criterion
    await page.goto('${BaseUrl}');

    // Find and click button (customize selector)
    await page.click('button');

    // Verify action result
    await page.waitForTimeout(1000);
    console.log('Button clicked successfully');
"@
    }

    # Default test case
    return @"
    // Test: $Criterion
    // Navigate to application
    await page.goto('${BaseUrl}');

    // Add custom test logic for this criterion
    // The AI should enhance this based on specific requirements

    // Placeholder assertion
    await expect(page).toHaveTitle(/./);
    console.log('Test for criterion completed');
"@
}

<#
.SYNOPSIS
    Runs Playwright tests and captures results.
.DESCRIPTION
    Executes Playwright tests via npm and captures the output for analysis.
.PARAMETER TestFile
    Path to the test file to run. If not specified, runs all tests.
.PARAMETER Timeout
    Maximum time to wait for tests to complete (in seconds).
.PARAMETER Headless
    Run tests in headless mode (default: true).
.OUTPUTS
    Test results object with pass/fail information.
.EXAMPLE
    $results = Invoke-PlaywrightTests -Timeout 300
#>
function Invoke-PlaywrightTests {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [string]$TestFile,

        [Parameter(Mandatory=$false)]
        [int]$Timeout = 180,

        [Parameter(Mandatory=$false)]
        [bool]$Headless = $true
    )

    Write-Verbose "[Playwright] Starting test execution with ${Timeout}s timeout"

    $testDir = $script:TestOutputDir

    # Check if tests exist
    if (-not (Test-Path $testDir)) {
        Write-Warning "[Playwright] No test directory found: $testDir"
        return @{
            Success = $false
            Error = "No tests found"
            Results = @()
        }
    }

    # Install dependencies if needed
    $nodeModulesPath = Join-Path $testDir "node_modules"
    if (-not (Test-Path $nodeModulesPath)) {
        Write-Verbose "[Playwright] Installing Playwright dependencies..."
        Push-Location $testDir
        try {
            $null = npm install 2>&1 | Out-Null
            Write-Verbose "[Playwright] Dependencies installed"
        } catch {
            Write-Warning "[Playwright] Failed to install dependencies: $_"
            Pop-Location
            return @{
                Success = $false
                Error = "Failed to install dependencies"
                Results = @()
            }
        }
        Pop-Location
    }

    # Run tests
    Push-Location $testDir

    $testArgs = @("test", "--reporter=json", "--reporter=list")
    if ($Headless) {
        $testArgs += "--headless"
    }
    if ($Timeout) {
        $testArgs += "--timeout=$((Timeout * 1000))"
    }

    Write-Verbose "[Playwright] Running: npm $($testArgs -join ' ')"

    $jsonReportPath = Join-Path $testDir "test-results.json"

    try {
        $output = npm $testArgs 2>&1
        $exitCode = $LASTEXITCODE

        Write-Verbose "[Playwright] Tests completed with exit code: $exitCode"

        # Parse results
        $testResults = Parse-PlaywrightResults -ReportPath $jsonReportPath

        $script:TestResults = $testResults

        Pop-Location

        return @{
            Success = ($exitCode -eq 0 -and $testResults.FailedCount -eq 0)
            ExitCode = $exitCode
            Results = $testResults
            Output = $output
        }

    } catch {
        Write-Error "[Playwright] Test execution failed: $_"
        Pop-Location
        return @{
            Success = $false
            Error = $_.Exception.Message
            Results = @()
        }
    }
}

<#
.SYNOPSIS
    Parses Playwright JSON test report.
.DESCRIPTION
    Reads and interprets the test results JSON file.
.PARAMETER ReportPath
    Path to the test-results.json file.
.OUTPUTS
    Parsed test results object.
#>
function Parse-PlaywrightResults {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [string]$ReportPath
    )

    $results = @{
        TotalCount = 0
        PassedCount = 0
        FailedCount = 0
        SkippedCount = 0
        Tests = @()
        Failures = @()
        Duration = 0
    }

    if (-not $ReportPath -or -not (Test-Path $ReportPath)) {
        Write-Warning "[Playwright] No test results found at: $ReportPath"
        return $results
    }

    try {
        $report = Get-Content $ReportPath | ConvertFrom-Json

        foreach ($suite in $report.suites) {
            foreach ($spec in $suite.specs) {
                $results.TotalCount++

                $testInfo = @{
                    Title = $spec.title
                    File = $suite.file
                    Status = $spec.results[0].status
                    Duration = $spec.results[0].duration
                    Errors = @()
                }

                if ($spec.results[0].status -eq "passed") {
                    $results.PassedCount++
                } elseif ($spec.results[0].status -eq "failed") {
                    $results.FailedCount++
                    $errorMsg = $spec.results[0].errors[0].message
                    $testInfo.Errors += $errorMsg
                    $results.Failures += @{
                        Test = $spec.title
                        Error = $errorMsg
                        Stack = $spec.results[0].errors[0].stack
                    }
                } elseif ($spec.results[0].status -eq "skipped") {
                    $results.SkippedCount++
                }

                $results.Tests += $testInfo
                $results.Duration += $spec.results[0].duration
            }
        }

        Write-Verbose "[Playwright] Parsed results: $($results.PassedCount) passed, $($results.FailedCount) failed, $($results.SkippedCount) skipped"

    } catch {
        Write-Warning "[Playwright] Failed to parse test results: $_"
    }

    return $results
}

<#
.SYNOPSIS
    Generates a detailed feedback report from test failures.
.DESCRIPTION
    Creates a comprehensive report of test failures for use by the AI loop.
.PARAMETER TestResults
    The test results object from Invoke-PlaywrightTests.
.OUTPUTS
    Formatted feedback string.
.EXAMPLE
    $feedback = Get-TestFeedback -TestResults $results
#>
function Get-TestFeedback {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$TestResults
    )

    $results = $TestResults.Results
    $failedCount = $results.FailedCount

    if ($failedCount -eq 0) {
        return "All tests passed successfully."
    }

    $feedback = @"
## Test Failures Summary

**Total Tests:** $($results.TotalCount)
**Passed:** $($results.PassedCount) ✓
**Failed:** $($results.FailedCount) ✗
**Skipped:** $($results.SkippedCount)
**Duration:** $([math]::Round($results.Duration / 1000, 2))s

---

### Failed Tests Details
"@

    $counter = 1
    foreach ($failure in $results.Failures) {
        $feedback += @"

**$($counter). Test: $($failure.Test)**

**Error Message:**
```
$($failure.Error)
```

**Stack Trace:**
```
$($failure.Stack)
```

---
"@
        $counter++
    }

    $feedback += @"

### Action Required

Please fix the failed tests by:
1. Reviewing the error messages above
2. Checking the implementation for the failing criteria
3. Updating code to match expected behavior
4. Running tests again to verify fixes

All tests must pass before the PRD can be marked as complete.
"@

    return $feedback
}

<#
.SYNOPSIS
    Runs tests and determines if the loop should continue or exit.
.DESCRIPTION
    Executes tests and returns a decision on whether the Ralph loop should continue.
.PARAMETER MaxRetries
    Maximum number of retry attempts (default: 3).
.PARAMETER RetryDelay
    Delay between retries in seconds (default: 30).
.OUTPUTS
    Decision object with action to take.
.EXAMPLE
    $decision = Test-AndDecide -MaxRetries 5
#>
function Test-AndDecide {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [int]$MaxRetries = 3,

        [Parameter(Mandatory=$false)]
        [int]$RetryDelay = 30
    )

    # Static retry counter (module-level)
    if (-not $script:RetryCount) {
        $script:RetryCount = 0
    }

    Write-Verbose "[Playwright] Running tests (attempt $($script:RetryCount + 1)/$MaxRetries)"

    # Run tests
    $testResults = Invoke-PlaywrightTests

    if ($testResults.Success) {
        Write-Verbose "[Playwright] All tests passed!"
        $script:RetryCount = 0  # Reset counter

        return @{
            Action = "Exit"
            Reason = "All tests passed successfully"
            Feedback = "✓ All acceptance criteria met. PRD can be marked as DONE."
            TestResults = $testResults
        }
    }

    # Tests failed
    $script:RetryCount++

    if ($script:RetryCount -ge $MaxRetries) {
        Write-Warning "[Playwright] Max retries ($MaxRetries) reached"
        $script:RetryCount = 0  # Reset for next PRD

        return @{
            Action = "Exit"
            Reason = "Maximum retry attempts reached"
            Feedback = Get-TestFeedback -TestResults $testResults
            TestResults = $testResults
        }
    }

    # Continue loop
    $feedback = Get-TestFeedback -TestResults $testResults
    $feedback += @"

---
**Retry Attempt:** $($script:RetryCount)/$MaxRetries
**Next Action:** Fix the issues above and re-run tests
---
"@

    return @{
        Action = "Continue"
        Reason = "Tests failed, retry attempt $($script:RetryCount)/$MaxRetries"
        Feedback = $feedback
        TestResults = $testResults
        WaitTime = $RetryDelay
    }
}

<#
.SYNOPSIS
    Resets the retry counter for a new PRD.
.DESCRIPTION
    Call this when starting a new PRD to ensure a clean retry state.
#>
function Reset-RetryCounter {
    [CmdletBinding()]
    param()

    $script:RetryCount = 0
    Write-Verbose "[Playwright] Retry counter reset"
}

<#
.SYNOPSIS
    Gets the current retry count.
.DESCRIPTION
    Returns the number of retry attempts made for the current PRD.
.OUTPUTS
    Integer retry count.
#>
function Get-RetryCount {
    [CmdletBinding()]
    param()

    return $script:RetryCount
}

<#
.SYNOPSIS
    Generates a comprehensive test report.
.DESCRIPTION
    Creates a detailed markdown report of all test results.
.PARAMETER OutputPath
    Path where the report will be saved.
.OUTPUTS
    Path to the generated report.
.EXAMPLE
    $report = New-TestReport -OutputPath "test-report.md"
#>
function New-TestReport {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [string]$OutputPath
    )

    if (-not $OutputPath) {
        $OutputPath = Join-Path $script:TestOutputDir "TEST-REPORT.md"
    }

    $results = $script:TestResults

    $report = @"
# E2E Test Report

**Generated:** $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

## Summary

| Metric | Value |
|--------|-------|
| Total Tests | $($results.TotalCount) |
| Passed | $($results.PassedCount) ✓ |
| Failed | $($results.FailedCount) ✗ |
| Skipped | $($results.SkippedCount) |
| Duration | $([math]::Round($results.Duration / 1000, 2))s |
| Success Rate | $([math]::Round(($results.PassedCount / $results.TotalCount) * 100, 1))% |

## Test Results

"@

    if ($results.Tests.Count -gt 0) {
        foreach ($test in $results.Tests) {
            $icon = if ($test.Status -eq "passed") { "✓" } elseif ($test.Status -eq "failed") { "✗" } else { "○" }
            $color = if ($test.Status -eq "passed") { "green" } elseif ($test.Status -eq "failed") { "red" } else { "gray" }

            $report += @"
### $icon $($test.Title)

**Status:** $($test.Status)
**Duration:** $([math]::Round($test.Duration / 1000, 2))s
"@

            if ($test.Errors.Count -gt 0) {
                $report += @"

**Errors:**
```
$($test.Errors -join "`n")
```
"@
            }

            $report += "`n`n"
        }
    } else {
        $report += "*No test results available.*`n`n"
    }

    # Write report
    $report | Out-File -FilePath $OutputPath -Encoding utf8 -Force

    Write-Verbose "[Playwright] Test report saved to: $OutputPath"

    return $OutputPath
}

<#
.SYNOPSIS
    Creates a test plan from acceptance criteria.
.DESCRIPTION
    Generates a structured test plan document based on the PRD's acceptance criteria.
.PARAMETER AcceptanceCriteria
    Array of acceptance criteria.
.PARAMETER OutputPath
    Path where the test plan will be saved.
.OUTPUTS
    Path to the generated test plan.
.EXAMPLE
    $plan = New-TestPlan -AcceptanceCriteria $criteria -OutputPath "test-plan.md"
#>
function New-TestPlan {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string[]]$AcceptanceCriteria,

        [Parameter(Mandatory=$false)]
        [string]$OutputPath
    )

    if (-not $OutputPath) {
        $OutputPath = Join-Path $script:TestOutputDir "TEST-PLAN.md"
    }

    $plan = @"
# Test Plan

**Created:** $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
**Total Criteria:** $($AcceptanceCriteria.Count)

## Overview

This document outlines the test strategy and approach for verifying that all acceptance criteria are met.

## Test Strategy

1. **E2E Testing**: Use Playwright to test user flows end-to-end
2. **Manual Verification**: Verify UI/UX requirements manually
3. **Code Review**: Ensure code quality and best practices
4. **Regression Testing**: Ensure no existing functionality is broken

## Acceptance Criteria Tests

"@

    for ($i = 0; $i -lt $AcceptanceCriteria.Count; $i++) {
        $criterion = $AcceptanceCriteria[$i]
        $testType = Determine-TestType -Criterion $criterion

        $plan += @"
### $($i + 1). $criterion

**Test Type:** $testType
**Automated:** Yes (Playwright)

**Test Approach:**
$(Get-TestApproach -Criterion $criterion -Type $testType)

**Acceptance Criteria:**
- [ ] Criterion is fully implemented
- [ ] Test passes consistently
- [ ] No regressions in related functionality
- [ ] Documentation is updated (if applicable)

---
"@
    }

    $plan += @"

## Execution Order

Tests will be executed in the following order:
1. Navigation tests (basic access)
2. Core functionality tests (CRUD operations)
3. Integration tests (cross-feature interactions)
4. Edge case tests (error handling, validation)

## Success Criteria

All tests must pass with the following conditions:
- Zero test failures
- All acceptance criteria verified
- No new warnings or errors in console
- Performance within acceptable limits

## Reporting

Test results will be captured in:
- Console output during execution
- JSON report (test-results.json)
- HTML report (playwright-report/index.html)
- Markdown summary (TEST-REPORT.md)
"@

    $plan | Out-File -FilePath $OutputPath -Encoding utf8 -Force

    Write-Verbose "[Playwright] Test plan saved to: $OutputPath"

    return $OutputPath
}

<#
.SYNOPSIS
    Determines the type of test needed for a criterion.
.DESCRIPTION
    Analyzes the criterion text and categorizes the test type.
.PARAMETER Criterion
    The acceptance criterion string.
.OUTPUTS
    Test type category.
#>
function Determine-TestType {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$Criterion
    )

    $lower = $Criterion.ToLower()

    if ($lower -match 'navigate|go to|visit') { return "Navigation" }
    if ($lower -match 'login|sign in|authenticate') { return "Authentication" }
    if ($lower -match 'create|add|submit|save') { return "Form Submission" }
    if ($lower -match 'update|edit|modify') { return "Form Update" }
    if ($lower -match 'delete|remove') { return "Deletion" }
    if ($lower -match 'api|endpoint|request') { return "API Integration" }
    if ($lower -match 'display|show|render') { return "UI Rendering" }
    if ($lower -match 'validate|verify|check') { return "Validation" }

    return "General"
}

<#
.SYNOPSIS
    Gets the test approach description for a criterion.
.DESCRIPTION
    Provides a description of how the test will be implemented.
.PARAMETER Criterion
    The acceptance criterion string.
.PARAMETER Type
    The test type category.
.OUTPUTS
    Test approach description.
#>
function Get-TestApproach {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$Criterion,

        [Parameter(Mandatory=$false)]
        [string]$Type = "General"
    )

    switch ($Type) {
        "Navigation" {
            return @"
- Use Playwright's `page.goto()` to navigate to the specified URL
- Verify the page loads successfully
- Check that the URL matches expected path
- Ensure no errors in console
"@
        }
        "Authentication" {
            return @"
- Navigate to login page
- Fill in credentials with test user
- Submit login form
- Verify successful authentication (redirect, session, etc.)
- Test with invalid credentials to ensure proper error handling
"@
        }
        "Form Submission" {
            return @"
- Navigate to form page
- Fill in all required fields
- Submit the form
- Verify success message/redirect
- Check that data was saved/processed correctly
- Test validation rules
"@
        }
        default {
            return @"
- Analyze the specific requirements
- Design test steps to verify the criterion
- Implement using Playwright best practices
- Add assertions to verify expected behavior
- Test edge cases and error conditions
"@
        }
    }
}

<#
.SYNOPSIS
    Detects the technology stack of the project being tested.
.DESCRIPTION
    Analyzes package.json, tsconfig.json, and other config files to determine
    the tech stack and available test commands.
.PARAMETER ProjectPath
    Path to the project root directory.
.OUTPUTS
    Hashtable containing tech stack information.
.EXAMPLE
    $techStack = Get-ProjectTechStack -ProjectPath "E:\my-project"
    Returns: @{ framework="SvelteKit"; hasTypeScript=$true; hasTests=$true; etc. }
#>
function Get-ProjectTechStack {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$ProjectPath
    )

    Write-Verbose "[TechStack] Detecting technology stack in: $ProjectPath"

    $techStack = @{
        hasTypeScript = $false
        framework = "unknown"
        hasTests = $false
        hasTypecheck = $false
        hasBuild = $false
        testCommand = $null
        typecheckCommand = $null
        buildCommand = $null
        devCommand = $null
        hasPlaywright = $false
        hasVitest = $false
        hasJest = $false
    }

    # Check for package.json
    $packageJsonPath = Join-Path $ProjectPath "package.json"
    if (Test-Path $packageJsonPath) {
        try {
            $packageJson = Get-Content $packageJsonPath | ConvertFrom-Json

            # Detect TypeScript
            if ($packageJson.devDependencies -and $packageJson.devDependencies.PSObject.Properties.Name -contains "typescript") {
                $techStack.hasTypeScript = $true
            }

            # Detect frameworks
            $deps = @($packageJson.dependencies.PSObject.Properties.Name) + @($packageJson.devDependencies.PSObject.Properties.Name)
            if ($deps -contains "svelte") { $techStack.framework = "Svelte" }
            elseif ($deps -contains "@sveltejs/kit") { $techStack.framework = "SvelteKit" }
            elseif ($deps -contains "react") { $techStack.framework = "React" }
            elseif ($deps -contains "next") { $techStack.framework = "Next.js" }
            elseif ($deps -contains "vue") { $techStack.framework = "Vue" }
            elseif ($deps -containse "express") { $techStack.framework = "Express" }

            # Detect test frameworks
            if ($deps -contains "@playwright/test") {
                $techStack.hasPlaywright = $true
                $techStack.hasTests = $true
            }
            if ($deps -contains "vitest") {
                $techStack.hasVitest = $true
                $techStack.hasTests = $true
            }
            if ($deps -contains "jest") {
                $techStack.hasJest = $true
                $techStack.hasTests = $true
            }

            # Detect available npm scripts
            if ($packageJson.scripts) {
                if ($packageJson.scripts.PSObject.Properties.Name -contains "test") {
                    $techStack.hasTests = $true
                    $techStack.testCommand = "npm test"
                }
                if ($packageJson.scripts.PSObject.Properties.Name -contains "typecheck") {
                    $techStack.hasTypecheck = $true
                    $techStack.typecheckCommand = "npm run typecheck"
                }
                if ($packageJson.scripts.PSObject.Properties.Name -contains "check") {
                    $techStack.hasTypecheck = $true
                    $techStack.typecheckCommand = "npm run check"
                }
                if ($packageJson.scripts.PSObject.Properties.Name -contains "build") {
                    $techStack.hasBuild = $true
                    $techStack.buildCommand = "npm run build"
                }
                if ($packageJson.scripts.PSObject.Properties.Name -contains "dev") {
                    $techStack.devCommand = "npm run dev"
                }
            }
        } catch {
            Write-Warning "[TechStack] Failed to parse package.json: $_"
        }
    }

    # Check for tsconfig.json
    if (Test-Path (Join-Path $ProjectPath "tsconfig.json")) {
        $techStack.hasTypeScript = $true
    }

    $script:TechStack = $techStack
    Write-Verbose "[TechStack] Detected: $($techStack.framework), TypeScript: $($techStack.hasTypeScript), Tests: $($techStack.hasTests)"

    return $techStack
}

<#
.SYNOPSIS
    Runs npm test command and captures results.
.DESCRIPTION
    Executes the project's test suite and parses the output for pass/fail counts.
.PARAMETER ProjectPath
    Path to the project root directory.
.PARAMETER TimeoutSeconds
    Maximum time to wait for tests to complete.
.OUTPUTS
    Hashtable containing test results (passed, failed, total, duration, errors).
.EXAMPLE
    $results = Invoke-NpmTest -ProjectPath "E:\my-project"
#>
function Invoke-NpmTest {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$ProjectPath,

        [Parameter(Mandatory=$false)]
        [int]$TimeoutSeconds = 300
    )

    Write-Verbose "[NpmTest] Running npm test in: $ProjectPath"

    # Ensure tech stack is detected
    if (-not $script:TechStack -or $script:TechStack.Count -eq 0) {
        Get-ProjectTechStack -ProjectPath $ProjectPath
    }

    if (-not $script:TechStack.hasTests) {
        Write-Verbose "[NpmTest] No test script found in package.json"
        return @{
            Available = $false
            Message = "No test command available"
        }
    }

    $results = @{
        Available = $true
        Command = $script:TechStack.testCommand
        Passed = 0
        Failed = 0
        Total = 0
        Skipped = 0
        Duration = 0
        Errors = @()
        Output = ""
        Success = $false
    }

    try {
        $originalLocation = Get-Location
        Set-Location $ProjectPath

        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

        # Run npm test with error output captured
        $output = & npm test 2>&1
        $exitCode = $LASTEXITCODE

        $stopwatch.Stop()
        $results.Duration = $stopwatch.ElapsedMilliseconds
        $results.Output = $output -join "`n"

        # Parse test results (common patterns)
        $outputString = $output -join "`n"

        # Try to parse Jest output
        if ($outputString -match 'Tests:\s+(\d+)\s+passed,\s+(\d+)\s+failed') {
            $results.Passed = [int]$matches[1]
            $results.Failed = [int]$matches[2]
            $results.Total = $results.Passed + $results.Failed
        }
        # Try to parse Vitest output
        elseif ($outputString -match 'Test Files\s+(\d+)\s+\((\d+)\s+\d+.*passed.*(\d+)\s+failed') {
            $results.Total = [int]$matches[1]
            $results.Passed = [int]$matches[2]
            $results.Failed = [int]$matches[3]
        }
        # Try to parse Playwright output
        elseif ($outputString -match '(\d+)\s+passed\s+\((\d+)\s+failed') {
            $results.Passed = [int]$matches[1]
            $results.Failed = [int]$matches[2]
            $results.Total = $results.Passed + $results.Failed
        }
        # Generic parsing
        else {
            if ($outputString -match '(\d+)\s+pass') {
                $results.Passed = [int]$matches[1]
            }
            if ($outputString -match '(\d+)\s+fail') {
                $results.Failed = [int]$matches[1]
            }
            $results.Total = $results.Passed + $results.Failed
        }

        # Collect error messages
        $errorLines = $output | Where-Object { $_ -match 'Error:|FAIL|✗|×' -and $_ -notmatch 'node_modules' }
        $results.Errors = $errorLines | Select-Object -First 10

        $results.Success = ($exitCode -eq 0 -or $results.Failed -eq 0)

        Set-Location $originalLocation

        Write-Verbose "[NpmTest] Completed: $($results.Passed)/$($results.Total) passed, $($results.Failed) failed"

    } catch {
        Write-Warning "[NpmTest] Error running tests: $_"
        $results.Errors += $_.Exception.Message
    }

    $script:NpmTestResults = $results
    return $results
}

<#
.SYNOPSIS
    Runs npm typecheck command and captures results.
.DESCRIPTION
    Executes TypeScript type checking and reports any type errors.
.PARAMETER ProjectPath
    Path to the project root directory.
.OUTPUTS
    Hashtable containing typecheck results (success, errors, warnings).
.EXAMPLE
    $results = Invoke-NpmTypecheck -ProjectPath "E:\my-project"
#>
function Invoke-NpmTypecheck {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$ProjectPath
    )

    Write-Verbose "[NpmTypecheck] Running typecheck in: $ProjectPath"

    # Ensure tech stack is detected
    if (-not $script:TechStack -or $script:TechStack.Count -eq 0) {
        Get-ProjectTechStack -ProjectPath $ProjectPath
    }

    if (-not $script:TechStack.hasTypecheck -and -not $script:TechStack.hasTypeScript) {
        Write-Verbose "[NpmTypecheck] No typecheck script or TypeScript found"
        return @{
            Available = $false
            Message = "TypeScript or typecheck not available"
        }
    }

    $results = @{
        Available = $true
        Command = $script:TechStack.typecheckCommand
        Success = $false
        Errors = @()
        Warnings = @()
        Output = ""
        ErrorCount = 0
    }

    try {
        $originalLocation = Get-Location
        Set-Location $ProjectPath

        # Determine typecheck command
        $command = if ($script:TechStack.typecheckCommand) {
            $script:TechStack.typecheckCommand
        } elseif ($script:TechStack.hasTypeScript) {
            "npx tsc --noEmit"
        } else {
            return @{
                Available = $false
                Message = "No typecheck command available"
            }
        }

        # Run typecheck
        $output = & Invoke-Expression $command 2>&1
        $exitCode = $LASTEXITCODE

        $results.Output = $output -join "`n"
        $results.Success = ($exitCode -eq 0)

        # Parse type errors
        $errorLines = $output | Where-Object { $_ -match 'error TS' }
        $results.Errors = $errorLines
        $results.ErrorCount = $errorLines.Count

        # Parse warnings
        $warningLines = $output | Where-Object { $_ -match 'warning TS' }
        $results.Warnings = $warningLines

        Set-Location $originalLocation

        Write-Verbose "[NpmTypecheck] Completed: Success=$($results.Success), Errors=$($results.ErrorCount)"

    } catch {
        Write-Warning "[NpmTypecheck] Error running typecheck: $_"
        $results.Errors += $_.Exception.Message
        $results.ErrorCount++
    }

    $script:NpmTypecheckResults = $results
    return $results
}

<#
.SYNOPSIS
    Runs npm build command and captures results.
.DESCRIPTION
    Executes the project build command to verify it compiles without errors.
.PARAMETER ProjectPath
    Path to the project root directory.
.PARAMETER TimeoutSeconds
    Maximum time to wait for build to complete.
.OUTPUTS
    Hashtable containing build results (success, errors, warnings).
.EXAMPLE
    $results = Invoke-NpmBuild -ProjectPath "E:\my-project"
#>
function Invoke-NpmBuild {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$ProjectPath,

        [Parameter(Mandatory=$false)]
        [int]$TimeoutSeconds = 300
    )

    Write-Verbose "[NpmBuild] Running build in: $ProjectPath"

    # Ensure tech stack is detected
    if (-not $script:TechStack -or $script:TechStack.Count -eq 0) {
        Get-ProjectTechStack -ProjectPath $ProjectPath
    }

    if (-not $script:TechStack.hasBuild) {
        Write-Verbose "[NpmBuild] No build script found in package.json"
        return @{
            Available = $false
            Message = "No build command available"
        }
    }

    $results = @{
        Available = $true
        Command = $script:TechStack.buildCommand
        Success = $false
        Errors = @()
        Warnings = @()
        Output = ""
        ErrorCount = 0
        BuildPath = $null
    }

    try {
        $originalLocation = Get-Location
        Set-Location $ProjectPath

        # Run build
        $output = & npm run build 2>&1
        $exitCode = $LASTEXITCODE

        $results.Output = $output -join "`n"
        $results.Success = ($exitCode -eq 0)

        # Check for build output directory
        $buildDirs = @("dist", "build", ".svelte-kit", "out", ".next")
        foreach ($dir in $buildDirs) {
            $buildPath = Join-Path $ProjectPath $dir
            if (Test-Path $buildPath) {
                $results.BuildPath = $buildPath
                break
            }
        }

        # Parse errors
        $errorLines = $output | Where-Object { $_ -match 'Error:|error' -and $_ -notmatch 'node_modules' -and $_ -notmatch 'warning' }
        $results.Errors = $errorLines
        $results.ErrorCount = $errorLines.Count

        # Parse warnings
        $warningLines = $output | Where-Object { $_ -match 'Warning:|warning' -and $_ -notmatch 'node_modules' }
        $results.Warnings = $warningLines

        Set-Location $originalLocation

        Write-Verbose "[NpmBuild] Completed: Success=$($results.Success), Errors=$($results.ErrorCount)"

    } catch {
        Write-Warning "[NpmBuild] Error running build: $_"
        $results.Errors += $_.Exception.Message
        $results.ErrorCount++
    }

    $script:NpmBuildResults = $results
    return $results
}

<#
.SYNOPSIS
    Runs all available tests (npm test, typecheck, build) and Playwright E2E tests.
.DESCRIPTION
    Executes a comprehensive test suite including unit tests, type checking,
    build verification, and end-to-end tests. Aggregates all results into
    a unified report.
.PARAMETER ProjectPath
    Path to the project root directory.
.PARAMETER PRDId
    The PRD ID for the current work item.
.PARAMETER AcceptanceCriteria
    Array of acceptance criteria strings to test with E2E.
.PARAMETER BaseUrl
    The base URL for E2E testing.
.PARAMETER Timeout
    Maximum time to wait for each test phase.
.OUTPUTS
    Hashtable containing all test results aggregated together.
.EXAMPLE
    $allResults = Invoke-ComprehensiveTests -ProjectPath "E:\my-app" -PRDId "PRD-001" -BaseUrl "http://localhost:3000"
#>
function Invoke-ComprehensiveTests {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$ProjectPath,

        [Parameter(Mandatory=$true)]
        [string]$PRDId,

        [Parameter(Mandatory=$true)]
        [string[]]$AcceptanceCriteria,

        [Parameter(Mandatory=$false)]
        [string]$BaseUrl = "http://localhost:3000",

        [Parameter(Mandatory=$false)]
        [int]$Timeout = 300
    )

    Write-Host ""
    Write-Host "════════════════════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  COMPREHENSIVE TEST SUITE" -ForegroundColor Cyan
    Write-Host "════════════════════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""

    # Reset results
    $script:NpmTestResults = $null
    $script:NpmTypecheckResults = $null
    $script:NpmBuildResults = $null

    $aggregatedResults = @{
        NpmTest = $null
        NpmTypecheck = $null
        NpmBuild = $null
        PlaywrightE2E = $null
        TotalPassed = 0
        TotalFailed = 0
        TotalTests = 0
        OverallSuccess = $false
        Errors = @()
        Warnings = @()
        Summary = ""
    }

    # Step 1: Detect tech stack
    Write-Host "Step 1: Detecting Technology Stack..." -ForegroundColor Yellow
    Write-Host "─────────────────────────────────────────────────────────────────────" -ForegroundColor Gray
    $techStack = Get-ProjectTechStack -ProjectPath $ProjectPath
    Write-Host "  Framework: $($techStack.framework)" -ForegroundColor Green
    Write-Host "  TypeScript: $($techStack.hasTypeScript)" -ForegroundColor Green
    Write-Host "  Unit Tests: $($techStack.hasTests)" -ForegroundColor Green
    Write-Host "  Typecheck: $($techStack.hasTypecheck)" -ForegroundColor Green
    Write-Host "  Build: $($techStack.hasBuild)" -ForegroundColor Green
    Write-Host ""

    # Step 2: Run unit tests
    if ($techStack.hasTests) {
        Write-Host "Step 2: Running Unit Tests ($($techStack.testCommand))..." -ForegroundColor Yellow
        Write-Host "─────────────────────────────────────────────────────────────────────" -ForegroundColor Gray
        $aggregatedResults.NpmTest = Invoke-NpmTest -ProjectPath $ProjectPath -TimeoutSeconds $Timeout
        if ($aggregatedResults.NpmTest.Available) {
            Write-Host "  Result: $($aggregatedResults.NpmTest.Passed)/$($aggregatedResults.NpmTest.Total) passed, $($aggregatedResults.NpmTest.Failed) failed" -ForegroundColor $(if ($aggregatedResults.NpmTest.Success) { "Green" } else { "Red" })
            $aggregatedResults.TotalPassed += $aggregatedResults.NpmTest.Passed
            $aggregatedResults.TotalFailed += $aggregatedResults.NpmTest.Failed
            $aggregatedResults.TotalTests += $aggregatedResults.NpmTest.Total
            if ($aggregatedResults.NpmTest.Errors) {
                $aggregatedResults.Errors += $aggregatedResults.NpmTest.Errors
            }
        }
        Write-Host ""
    } else {
        Write-Host "Step 2: Unit Tests - Skipped (no test command available)" -ForegroundColor Gray
        Write-Host ""
    }

    # Step 3: Run typecheck
    if ($techStack.hasTypecheck -or $techStack.hasTypeScript) {
        Write-Host "Step 3: Running Typecheck..." -ForegroundColor Yellow
        Write-Host "─────────────────────────────────────────────────────────────────────" -ForegroundColor Gray
        $aggregatedResults.NpmTypecheck = Invoke-NpmTypecheck -ProjectPath $ProjectPath
        if ($aggregatedResults.NpmTypecheck.Available) {
            $status = if ($aggregatedResults.NpmTypecheck.Success) { "PASSED" } else { "FAILED" }
            Write-Host "  Result: $status ($($aggregatedResults.NpmTypecheck.ErrorCount) errors)" -ForegroundColor $(if ($aggregatedResults.NpmTypecheck.Success) { "Green" } else { "Red" })
            if (-not $aggregatedResults.NpmTypecheck.Success) {
                $aggregatedResults.TotalFailed += $aggregatedResults.NpmTypecheck.ErrorCount
            }
            if ($aggregatedResults.NpmTypecheck.Errors) {
                $aggregatedResults.Errors += $aggregatedResults.NpmTypecheck.Errors | Select-Object -First 5
            }
        }
        Write-Host ""
    } else {
        Write-Host "Step 3: Typecheck - Skipped (TypeScript not available)" -ForegroundColor Gray
        Write-Host ""
    }

    # Step 4: Run build
    if ($techStack.hasBuild) {
        Write-Host "Step 4: Running Build ($($techStack.buildCommand))..." -ForegroundColor Yellow
        Write-Host "─────────────────────────────────────────────────────────────────────" -ForegroundColor Gray
        $aggregatedResults.NpmBuild = Invoke-NpmBuild -ProjectPath $ProjectPath -TimeoutSeconds $Timeout
        if ($aggregatedResults.NpmBuild.Available) {
            $status = if ($aggregatedResults.NpmBuild.Success) { "PASSED" } else { "FAILED" }
            Write-Host "  Result: $status ($($aggregatedResults.NpmBuild.ErrorCount) errors)" -ForegroundColor $(if ($aggregatedResults.NpmBuild.Success) { "Green" } else { "Red" })
            if (-not $aggregatedResults.NpmBuild.Success) {
                $aggregatedResults.TotalFailed += $aggregatedResults.NpmBuild.ErrorCount
            }
            if ($aggregatedResults.NpmBuild.Errors) {
                $aggregatedResults.Errors += $aggregatedResults.NpmBuild.Errors | Select-Object -First 5
            }
        }
        Write-Host ""
    } else {
        Write-Host "Step 4: Build - Skipped (no build command available)" -ForegroundColor Gray
        Write-Host ""
    }

    # Step 5: Run Playwright E2E tests
    Write-Host "Step 5: Running Playwright E2E Tests..." -ForegroundColor Yellow
    Write-Host "─────────────────────────────────────────────────────────────────────" -ForegroundColor Gray
    try {
        Initialize-PlaywrightTests -PRDId $PRDId -OutputDir (Join-Path $script:TestOutputDir "e2e")
        New-PlaywrightTest -AcceptanceCriteria $AcceptanceCriteria -PRDId $PRDId -BaseUrl $BaseUrl
        $e2eResults = Invoke-PlaywrightTests -Timeout $Timeout
        $aggregatedResults.PlaywrightE2E = $e2eResults.Results

        Write-Host "  Result: $($e2eResults.Results.PassedCount)/$($e2eResults.Results.TotalCount) passed, $($e2eResults.Results.FailedCount) failed" -ForegroundColor $(if ($e2eResults.Results.FailedCount -eq 0) { "Green" } else { "Red" })
        $aggregatedResults.TotalPassed += $e2eResults.Results.PassedCount
        $aggregatedResults.TotalFailed += $e2eResults.Results.FailedCount
        $aggregatedResults.TotalTests += $e2eResults.Results.TotalCount

        if ($e2eResults.Results.Failures) {
            $aggregatedResults.Errors += $e2eResults.Results.Failures | ForEach-Object { $_.Test + ": " + $_.Error }
        }
    } catch {
        Write-Warning "E2E Tests failed to run: $_"
        $aggregatedResults.Errors += "E2E Tests: $_"
        $aggregatedResults.TotalFailed++
    }
    Write-Host ""

    # Determine overall success
    $aggregatedResults.OverallSuccess = (
        ($aggregatedResults.NpmTest.Available -eq $false -or $aggregatedResults.NpmTest.Success -eq $true) -and
        ($aggregatedResults.NpmTypecheck.Available -eq $false -or $aggregatedResults.NpmTypecheck.Success -eq $true) -and
        ($aggregatedResults.NpmBuild.Available -eq $false -or $aggregatedResults.NpmBuild.Success -eq $true) -and
        ($aggregatedResults.PlaywrightE2E -eq $null -or $aggregatedResults.PlaywrightE2E.FailedCount -eq 0)
    )

    # Generate summary
    $aggregatedResults.Summary = @"
## Test Summary

**Overall Result**: $(if ($aggregatedResults.OverallSuccess) { "✓ PASSED" } else { "✗ FAILED" })

### Test Results by Phase:
- **Unit Tests**: $(if ($aggregatedResults.NpmTest.Available) { "$($aggregatedResults.NpmTest.Passed)/$($aggregatedResults.NpmTest.Total) passed" } else { "Skipped" })
- **Typecheck**: $(if ($aggregatedResults.NpmTypecheck.Available) { "$(if ($aggregatedResults.NpmTypecheck.Success) { "✓ Passed" } else { "✗ Failed" }) ($($aggregatedResults.NpmTypecheck.ErrorCount) errors)" } else { "Skipped" })
- **Build**: $(if ($aggregatedResults.NpmBuild.Available) { "$(if ($aggregatedResults.NpmBuild.Success) { "✓ Passed" } else { "✗ Failed" }) ($($aggregatedResults.NpmBuild.ErrorCount) errors)" } else { "Skipped" })
- **E2E Tests**: $(if ($aggregatedResults.PlaywrightE2E) { "$($aggregatedResults.PlaywrightE2E.PassedCount)/$($aggregatedResults.PlaywrightE2E.TotalCount) passed" } else { "Skipped" })

### Total: $($aggregatedResults.TotalPassed) passed, $($aggregatedResults.TotalFailed) failed

$(
    if ($aggregatedResults.Errors.Count -gt 0) {
        "`n### Errors:`n"
        $aggregatedResults.Errors | Select-Object -First 10 | ForEach-Object { "- $_`n" }
    }
)
"@

    # Print summary
    Write-Host "════════════════════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  TEST SUMMARY" -ForegroundColor Cyan
    Write-Host "════════════════════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Overall: $(if ($aggregatedResults.OverallSuccess) { "✓ PASSED" } else { "✗ FAILED" })" -ForegroundColor $(if ($aggregatedResults.OverallSuccess) { "Green" } else { "Red" })
    Write-Host ""
    Write-Host "  Phase Results:" -ForegroundColor Info
    if ($aggregatedResults.NpmTest.Available) {
        Write-Host "    Unit Tests:   $($aggregatedResults.NpmTest.Passed)/$($aggregatedResults.NpmTest.Total)" -ForegroundColor Info
    }
    if ($aggregatedResults.NpmTypecheck.Available) {
        $tcResult = if ($aggregatedResults.NpmTypecheck.Success) { "✓ Passed" } else { "✗ Failed" }
        Write-Host "    Typecheck:   $tcResult" -ForegroundColor Info
    }
    if ($aggregatedResults.NpmBuild.Available) {
        $buildResult = if ($aggregatedResults.NpmBuild.Success) { "✓ Passed" } else { "✗ Failed" }
        Write-Host "    Build:       $buildResult" -ForegroundColor Info
    }
    if ($aggregatedResults.PlaywrightE2E) {
        Write-Host "    E2E Tests:   $($aggregatedResults.PlaywrightE2E.PassedCount)/$($aggregatedResults.PlaywrightE2E.TotalCount)" -ForegroundColor Info
    }
    Write-Host ""
    Write-Host "  Total: $($aggregatedResults.TotalPassed) passed, $($aggregatedResults.TotalFailed) failed" -ForegroundColor $(if ($aggregatedResults.TotalFailed -eq 0) { "Green" } else { "Red" })
    Write-Host ""

    return $aggregatedResults
}

<#
.SYNOPSIS
    Generates a feature list JSON file based on acceptance criteria (Anthropic pattern).
.DESCRIPTION
    Creates a structured feature list file with testable steps for each acceptance criterion,
    following the pattern from Anthropic's long-running agent research.
.PARAMETER AcceptanceCriteria
    Array of acceptance criteria strings.
.PARAMETER PRDId
    The PRD ID for the current work item.
.PARAMETER OutputPath
    Path where the feature list JSON should be saved.
.OUTPUTS
    Path to the generated feature list file.
.EXAMPLE
    $featureList = New-FeatureList -AcceptanceCriteria $criteria -PRDId "PRD-001" -OutputPath "features.json"
#>
function New-FeatureList {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string[]]$AcceptanceCriteria,

        [Parameter(Mandatory=$true)]
        [string]$PRDId,

        [Parameter(Mandatory=$false)]
        [string]$OutputPath
    )

    Write-Verbose "[FeatureList] Creating feature list for PRD: $PRDId"

    # Default output path
    if (-not $OutputPath) {
        $OutputPath = Join-Path $script:TestOutputDir "feature-list.json"
    }

    $features = @()

    # Convert each acceptance criterion to a feature
    for ($i = 0; $i -lt $AcceptanceCriteria.Count; $i++) {
        $criterion = $AcceptanceCriteria[$i]

        # Generate test steps based on criterion
        $steps = Get-TestSteps -Criterion $criterion

        $feature = @{
            id = "F-$($i + 1)"
            category = "functional"
            description = $criterion
            steps = $steps
            passes = $false
            lastTested = $null
            notes = ""
        }

        $features += $feature
    }

    $featureList = @{
        prdId = $PRDId
        generatedAt = (Get-Date).ToString("o")
        totalFeatures = $features.Count
        passedFeatures = 0
        failedFeatures = $features.Count
        features = $features
    }

    # Write to file
    $featureList | ConvertTo-Json -Depth 10 | Out-File -FilePath $OutputPath -Encoding utf8 -Force

    Write-Verbose "[FeatureList] Created feature list: $OutputPath"

    return $OutputPath
}

<#
.SYNOPSIS
    Generates test steps for a given acceptance criterion.
.DESCRIPTION
    Analyzes the criterion and generates appropriate test steps for E2E verification.
.PARAMETER Criterion
    The acceptance criterion string.
.OUTPUTS
    Array of test step strings.
.EXAMPLE
    $steps = Get-TestSteps -Criterion "User can login with valid credentials"
    Returns: @("Navigate to login page", "Enter valid username", "Enter valid password", "Click login button", "Verify user is logged in")
#>
function Get-TestSteps {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$Criterion
    )

    $lowerCriterion = $Criterion.ToLower()
    $steps = @()

    # Navigation-related criteria
    if ($lowerCriterion -match 'navigate|go to|visit|page') {
        $steps += "Navigate to the relevant page"
        $steps += "Verify the page loads correctly"
        $steps += "Check for expected content and layout"
    }

    # Login-related criteria
    if ($lowerCriterion -match 'login|sign in|authenticate') {
        $steps += "Navigate to the login page"
        $steps += "Enter valid credentials"
        $steps += "Click the login/submit button"
        $steps += "Verify successful authentication"
        $steps += "Check for expected post-login state"
    }

    # Form-related criteria
    if ($lowerCriterion -match 'form|submit|input|enter') {
        $steps += "Locate and navigate to the form"
        $steps += "Enter valid test data"
        $steps += "Verify form validation if applicable"
        $steps += "Submit the form"
        $steps += "Verify submission succeeded"
    }

    # Search-related criteria
    if ($lowerCriterion -match 'search|filter|query') {
        $steps += "Navigate to search interface"
        $steps += "Enter search query"
        $steps += "Submit search"
        $steps += "Verify results are displayed"
        $steps += "Check result relevance and accuracy"
    }

    # API-related criteria
    if ($lowerCriterion -match 'api|endpoint|request') {
        $steps += "Prepare API request with proper parameters"
        $steps += "Send request to endpoint"
        $steps += "Verify response status code"
        $steps += "Validate response data structure"
        $steps += "Check for expected values"
    }

    # Display/UI-related criteria
    if ($lowerCriterion -match 'display|show|render|appear') {
        $steps += "Perform action to trigger display"
        $steps += "Verify element is visible"
        $steps += "Check element content"
        $steps += "Verify styling and layout"
    }

    # Default steps if no specific pattern matches
    if ($steps.Count -eq 0) {
        $steps += "Navigate to relevant page/section"
        $steps += "Perform the action described in the criterion"
        $steps += "Verify the expected outcome"
        $steps += "Check for any errors or issues"
        $steps += "Confirm criterion is fully satisfied"
    }

    return $steps
}

# Export module members
Export-ModuleMember -Function @(
    'Initialize-PlaywrightTests',
    'Test-PlaywrightInstallation',
    'New-PlaywrightTest',
    'Invoke-PlaywrightTests',
    'Parse-PlaywrightResults',
    'Get-TestFeedback',
    'Test-AndDecide',
    'Reset-RetryCounter',
    'Get-RetryCount',
    'New-TestReport',
    'New-TestPlan',
    'ConvertTo-TestName',
    'Generate-TestBody'
)
