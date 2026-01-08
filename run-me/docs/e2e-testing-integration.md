# E2E Testing Integration Guide

## Overview

The Ralph system now includes comprehensive end-to-end (E2E) testing integration with Playwright MCP. This provides automated testing capabilities that drive the development loop, ensuring that all acceptance criteria are met before a PRD can be marked as complete.

## Architecture

### Components

1. **Playwright-Tests.psm1 Module** (`run/modules/Playwright-Tests.psm1`)
   - Core testing module with all Playwright functionality
   - Test generation from acceptance criteria
   - Test execution and result parsing
   - Feedback generation for AI loop
   - Retry logic and decision making

2. **Enhanced Run Script** (`run/templates/base-run-script.ps1`)
   - Integrated with Playwright module
   - Development loop with automatic retries
   - Test-driven workflow
   - Comprehensive logging

3. **Configuration** (`run/templates/base-config.json`)
   - Playwright-specific settings
   - Retry and timeout configuration
   - Browser selection
   - Reporting options

### Data Flow

```
Acceptance Criteria → Playwright Test Generation → Test Execution → Results Analysis → Decision
                                                                                    ↓
                                                                       Tests Pass → Exit (DONE)
                                                                       Tests Fail → Continue → Fix → Retry
```

## Testing Philosophy

Following best practices from Anthropic's research on [effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents), Ralph's testing approach emphasizes:

### Key Principles

1. **Automated Over Manual Testing**
   - All tests (unit, typecheck, build, E2E) run automatically
   - No manual `npm test`, `npm typecheck`, or `npm run build` commands needed
   - Results are aggregated into unified reports

2. **Comprehensive Coverage**
   - **Unit Tests**: Verify individual components work correctly
   - **Type Checking**: Catch type errors before runtime
   - **Build Verification**: Ensure project compiles for production
   - **E2E Tests**: Validate complete user workflows

3. **Incremental Progress**
   - Each development iteration runs the full test suite
   - Features are marked as complete only after all tests pass
   - Test failures provide specific feedback for fixes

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

### Why This Approach Works

**Problem Solved**: Without automated testing, AI agents tend to:
- Mark features as complete without proper verification
- Leave code in broken states
- Introduce regressions when implementing new features
- Waste time debugging preventable issues

**Solution Provided**: Automated comprehensive testing ensures:
- Every feature is thoroughly tested before being marked complete
- Code always remains in a working state
- Regressions are caught immediately
- Development time is focused on implementation, not debugging
- Progress is clearly measurable through test pass rates

### Implementation Pattern

Ralph follows this pattern for each PRD:

1. **Feature List Generation**: Convert acceptance criteria to structured features
2. **Test Generation**: Create E2E tests for each criterion
3. **Development Loop**: Implement + test + fix until all tests pass
4. **Verification**: Comprehensive test suite validates the complete solution

This pattern, inspired by human engineering practices, ensures consistent, measurable progress toward project completion.

## Comprehensive Web App Testing Automation

The Ralph system now includes fully automated testing for web applications, following best practices from Anthropic's research on long-running agents. This eliminates the need for manual `npm test`, `npm typecheck`, or `npm run build` commands.

### Automated Test Detection

The system automatically detects your project's technology stack and available test commands:

- **Framework Detection**: Automatically identifies SvelteKit, React, Next.js, Vue, Express, etc.
- **TypeScript Detection**: Checks for TypeScript and tsconfig.json
- **Test Framework Detection**: Identifies Jest, Vitest, Playwright
- **Command Discovery**: Finds available npm scripts (test, typecheck, build, dev)

### Comprehensive Test Suite

The `Invoke-ComprehensiveTests` function runs a complete test suite automatically:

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

### Usage Example

```powershell
# Run all tests automatically - no manual npm commands needed!
$allResults = Invoke-ComprehensiveTests `
    -ProjectPath "E:\my-web-app" `
    -PRDId "PRD-001" `
    -AcceptanceCriteria @("User can login", "Search works") `
    -BaseUrl "http://localhost:3000"

# Check overall result
if ($allResults.OverallSuccess) {
    Write-Host "✓ All tests passed!"
} else {
    Write-Host "✗ Some tests failed:"
    $allResults.Errors | ForEach-Object { Write-Host "  - $_" }
}
```

### Sample Output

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

### Feature List Tracking

Following Anthropic's pattern for long-running agents, the system creates a structured feature list:

```powershell
# Create feature list from acceptance criteria
$featureListPath = New-FeatureList `
    -AcceptanceCriteria $criteria `
    -PRDId "AUTH-001"
```

This generates a JSON file with testable steps for each criterion, enabling progress tracking across development iterations.

### Integration with Development Loop

The comprehensive testing integrates seamlessly with Ralph's development loop:

1. **Each iteration** runs `Invoke-ComprehensiveTests`
2. **Aggregates results** from all test phases
3. **Provides unified feedback** to the AI
4. **Continues loop** until all tests pass
5. **Exits with success** when acceptance criteria are verified

### Benefits

| Aspect | Manual Testing | Automated Testing |
|--------|---------------|-------------------|
| **Execution** | Manual npm commands | Automatic detection and execution |
| **Coverage** | Inconsistent | Comprehensive (unit, typecheck, build, E2E) |
| **Results** | Scattered across terminals | Unified, aggregated report |
| **Feedback Time** | Minutes to hours | Seconds |
| **Error Detection** | Manual review | Automatic parsing and highlighting |
| **Regression Testing** | Manual re-run | Automatic on each iteration |

## How It Works

### 1. Test Generation

When a PRD is executed, the system automatically generates Playwright tests from acceptance criteria:

```powershell
New-PlaywrightTest -AcceptanceCriteria $criteria -PRDId "PRD-001" -BaseUrl "http://localhost:3000"
```

The system analyzes each criterion and generates appropriate test code:

- **Navigation tests**: `navigate to /login`
- **Authentication tests**: `user can login with valid credentials`
- **Form tests**: `create a new user account`
- **API tests**: `API endpoint returns 200`
- **UI tests**: `dashboard is visible`

### 2. Test Execution

Tests are executed via Playwright in headless mode:

```powershell
Invoke-PlaywrightTests -Timeout 300 -Headless $true
```

This generates:
- JSON results file (`test-results.json`)
- HTML report (`playwright-report/index.html`)
- Screenshots of failures
- Video recordings of failed tests

### 3. Results Analysis

Test results are parsed and analyzed:

```powershell
$results = @{
    TotalCount = 10
    PassedCount = 7
    FailedCount = 3
    SkippedCount = 0
    Failures = @(
        @{ Test = "Login test"; Error = "Element not found"; Stack = "..." }
        # ... more failures
    )
}
```

### 4. Decision Making

The system decides whether to continue or exit:

```powershell
$decision = Test-AndDecide -MaxRetries 5 -RetryDelay 30
```

**If tests pass:**
- Action: "Exit"
- Reason: "All tests passed successfully"
- PRD status: "DONE"

**If tests fail:**
- Action: "Continue"
- Generate detailed feedback
- Feed back to OpenCode
- Retry with fixes

### 5. The Development Loop

```
Iteration 1:
  → OpenCode implements feature
  → Tests run
  → 3 tests fail
  → Generate feedback
  → Wait 30 seconds

Iteration 2:
  → OpenCode fixes failures (with feedback)
  → Tests run
  → 1 test still fails
  → Generate new feedback
  → Wait 30 seconds

Iteration 3:
  → OpenCode fixes remaining issue
  → Tests run
  → All tests pass ✓
  → Exit loop
  → PRD marked DONE
```

## Configuration

### Playwright Settings

In your PRD config file (`<prd-id>-config.json`):

```json
{
  "playwright": {
    "enabled": true,
    "baseUrl": "http://localhost:3000",
    "headless": true,
    "timeout": 30000,
    "retries": 2,
    "browsers": ["chromium", "firefox", "webkit"],
    "maxRetries": 5,
    "retryDelay": 30,
    "generateTests": true,
    "testOutputDir": "tests",
    "reportFormat": ["html", "json", "list"],
    "screenshots": "only-on-failure",
    "video": "retain-on-failure",
    "trace": "on-first-retry"
  }
}
```

### Key Configuration Options

| Setting | Description | Default |
|---------|-------------|---------|
| `enabled` | Enable/disable Playwright testing | `true` |
| `baseUrl` | Base URL for application testing | `http://localhost:3000` |
| `headless` | Run tests in headless mode | `true` |
| `maxRetries` | Maximum loop retry attempts | `5` |
| `retryDelay` | Delay between retries (seconds) | `30` |
| `browsers` | Browsers to test against | `["chromium", "firefox", "webkit"]` |

## Usage

### Running Tests Standalone

You can run tests independently of the main loop:

```powershell
# Import the module
Import-Module run\modules\Playwright-Tests.psm1

# Initialize
Initialize-PlaywrightTests -PRDId "PRD-001" -ConfigPath "prd\runs\PRD-001\PRD-001-config.json"

# Generate tests
$criteria = @("User can login", "Dashboard is visible")
New-PlaywrightTest -AcceptanceCriteria $criteria -PRDId "PRD-001"

# Run tests
$results = Invoke-PlaywrightTests -Timeout 300

# Check results
if ($results.Success) {
    Write-Host "All tests passed!"
} else {
    $feedback = Get-TestFeedback -TestResults $results
    Write-Host $feedback
}
```

### Viewing Test Reports

After test execution, detailed reports are available:

1. **HTML Report** (best for visual review):
   ```bash
   cd tests\<prd-id>
   npx playwright show-report
   ```

2. **Markdown Report**:
   ```powershell
   Get-Content tests\<prd-id>\TEST-REPORT.md
   ```

3. **JSON Results** (for programmatic access):
   ```powershell
   $results = Get-Content tests\<prd-id>\test-results.json | ConvertFrom-Json
   ```

### Custom Test Generation

You can customize how tests are generated by modifying the `Generate-TestBody` function in the module. The function analyzes acceptance criteria and generates appropriate test code.

Example pattern matching:

```powershell
# Login tests
if ($lowerCriterion -match 'login|sign in|authenticate') {
    # Generate login test code
}

# Navigation tests
if ($lowerCriterion -match 'navigate|go to|visit') {
    # Generate navigation test code
}

# Form tests
if ($lowerCriterion -match 'submit|create|save') {
    # Generate form test code
}
```

## Development Loop Details

### Loop States

1. **INIT**: Initialize testing environment
   - Load Playwright module
   - Create test directories
   - Generate test files from acceptance criteria
   - Create test plan

2. **ITERATION (1..N)**: Execute and test
   - Run OpenCode with prompt (and feedback if available)
   - Execute Playwright tests
   - Analyze results
   - Make decision (continue or exit)

3. **FINAL**: Wrap up
   - Generate final test report
   - Update PRD status
   - Commit changes

### Feedback Generation

When tests fail, the system generates detailed feedback:

```markdown
## 🔍 Test Results Analysis

**Execution Time:** 2025-01-08 10:30:45

### Summary

- **Total Tests:** 10
- **Passed:** 7 ✓
- **Failed:** 3 ✗
- **Skipped:** 0
- **Duration:** 45.23s

### ❌ Failed Tests Details

**1. Test: User can login with valid credentials**

**Error:**
```
Error: locator.click: Target closed
=========================== logs ===========================
navigating to "http://localhost:3000/login", waiting until "load"
```

---

### 🎯 Action Required

The tests above have failed. Please:

1. **Review the Error Messages** - Understand what went wrong
2. **Check the Implementation** - Verify the code matches the acceptance criteria
3. **Fix the Issues** - Update code to resolve test failures
4. **Test Thoroughly** - Run tests again to verify fixes
5. **Ensure No Regressions** - Don't break existing functionality
```

This feedback is automatically appended to the OpenCode prompt for the next iteration.

## Acceptance Criteria Mapping

The system automatically maps acceptance criteria to test cases:

| Acceptance Criterion | Generated Test Type | Test Coverage |
|---------------------|-------------------|---------------|
| "Navigate to /login" | Navigation | URL verification, page load |
| "User can login with valid credentials" | Authentication | Form fill, submit, session |
| "Create new user account" | Form Submission | Form validation, success message |
| "API returns 200 for /health" | API Integration | Response status, data |
| "Dashboard displays user data" | UI Rendering | Element visibility, content |

### Customizing Test Generation

To add custom test patterns, extend the `Determine-TestType` and `Get-TestApproach` functions in `Playwright-Tests.psm1`:

```powershell
function Determine-TestType {
    param([string]$Criterion)
    
    if ($Criterion -match 'my custom pattern') {
        return "MyCustomType"
    }
    # ... existing patterns
}

function Get-TestApproach {
    param([string]$Criterion, [string]$Type)
    
    if ($Type -eq "MyCustomType") {
        return @"
- Custom test step 1
- Custom test step 2
- Verify custom outcome
"@
    }
    # ... existing types
}
```

## Troubleshooting

### Common Issues

#### 1. Playwright Not Found

**Problem:**
```
WARNING: Playwright is not installed or not accessible
```

**Solution:**
```bash
# Install Playwright globally
npm install -g @playwright/test
npx playwright install
```

#### 2. Tests Time Out

**Problem:**
```
Timeout reached after 30000ms
```

**Solution:**
Increase timeout in config:
```json
{
  "playwright": {
    "timeout": 60000  // Increase to 60 seconds
  }
}
```

#### 3. Browser Not Available

**Problem:**
```
Browser chromium launch failed
```

**Solution:**
```bash
npx playwright install chromium
```

#### 4. Application Not Running

**Problem:**
```
Error: connect ECONNREFUSED localhost:3000
```

**Solution:**
Ensure your application is running on the configured baseUrl before starting the loop:
```bash
npm run dev
# In another terminal
.\prd\runs\<prd-id>\<prd-id>-run.ps1
```

#### 5. Module Not Loading

**Problem:**
```
WARNING: Playwright module not found at: run/modules/Playwright-Tests.psm1
```

**Solution:**
Verify the module path is correct:
```powershell
Test-Path "run\modules\Playwright-Tests.psm1"
# Should return True
```

### Debug Mode

Enable verbose logging for troubleshooting:

```powershell
# Enable verbose mode
$VerbosePreference = "Continue"

# Run with verbose output
.\prd\runs\PRD-001\PRD-001-run.ps1 -Verbose
```

### Test Files Location

Test files are organized as follows:

```
tests/
└── <prd-id>/
    ├── <prd-id>-e2e.spec.ts      # Generated Playwright tests
    ├── playwright.config.ts        # Playwright configuration
    ├── package.json                # Test dependencies
    ├── TEST-PLAN.md               # Test plan document
    ├── TEST-REPORT.md             # Test results summary
    ├── test-results.json          # Machine-readable results
    ├── playwright-report/         # HTML report
    │   └── index.html
    └── test-results/              # Artifacts (screenshots, videos)
```

## Best Practices

### 1. Writing Effective Acceptance Criteria

For better test generation, write acceptance criteria that are:

- **Specific**: "Navigate to /login" instead of "Go to login page"
- **Testable**: Include observable outcomes
- **Action-oriented**: Use verbs like "navigate", "submit", "display"

Examples:
✓ Good: "User can navigate to /login and enter credentials"
✗ Bad: "Login should work"

✓ Good: "Form validates email format on submission"
✗ Bad: "Form validation"

### 2. Test Configuration

Configure tests appropriately for your environment:

```json
{
  "playwright": {
    "baseUrl": "http://localhost:3000",        // Dev environment
    "headless": true,                           // CI/CD
    "browsers": ["chromium"],                   // Faster testing
    "maxRetries": 3,                            // Reasonable retries
    "retryDelay": 15                            // Quick feedback
  }
}
```

### 3. Monitoring Loop Progress

Watch the logs to track progress:

```powershell
# Tail the log file
Get-Content prd\logs\<prd-id>.md -Wait
```

Look for:
- ✓ Achievements: Successful implementations
- ✗ Issues: Test failures and errors
- Status changes: Loop progression

### 4. Manual Testing Integration

For criteria that require manual verification:

```powershell
# Run tests without Playwright
.\prd\runs\<prd-id>\<prd-id>-test.ps1 -NoPlaywright

# This will mark criteria for manual verification
# You can then manually verify and mark as complete
```

### 5. Handling Flaky Tests

If tests are flaky (intermittently fail):

1. Increase retries:
```json
{
  "playwright": {
    "retries": 3
  }
}
```

2. Add explicit waits in custom tests:
```typescript
await page.waitForLoadState('networkidle');
```

3. Use stable selectors:
```typescript
// Bad: Based on index
await page.click('button');

// Good: Based on text or role
await page.getByRole('button', { name: 'Submit' }).click();
```

## Advanced Features

### Automated Web App Testing

The system now includes fully automated comprehensive testing that eliminates the need for manual `npm test`, `npm typecheck`, or `npm run build` commands.

#### Key Functions

**Invoke-ComprehensiveTests** - Runs all tests in sequence:
- Unit Tests (npm test)
- Type Checking (npm run typecheck or tsc)
- Build Verification (npm run build)
- E2E Tests (Playwright)

```powershell
$allResults = Invoke-ComprehensiveTests `
    -ProjectPath "E:\my-web-app" `
    -PRDId "PRD-001" `
    -AcceptanceCriteria @("User can login", "Search works") `
    -BaseUrl "http://localhost:3000"
```

**Get-ProjectTechStack** - Auto-detects project setup:
```powershell
$techStack = Get-ProjectTechStack -ProjectPath "E:\my-app"
# Returns: @{ framework="SvelteKit"; hasTypeScript=$true; hasTests=$true; ... }
```

**New-FeatureList** - Creates structured feature list for progress tracking (Anthropic pattern):
```powershell
$featureListPath = New-FeatureList `
    -AcceptanceCriteria $criteria `
    -PRDId "AUTH-001"
```

This generates a JSON file with testable steps for each acceptance criterion, enabling automated progress tracking across development iterations.

**Get-TestSteps** - Generates test steps for any criterion:
```powershell
$steps = Get-TestSteps -Criterion "User can search for products"
# Returns: @("Navigate to search interface", "Enter search query", "Submit search", ...)
```

#### Individual Test Functions

Each phase can be run independently:

```powershell
# Run unit tests only
$testResults = Invoke-NpmTest -ProjectPath "E:\my-app"

# Run typecheck only
$typecheckResults = Invoke-NpmTypecheck -ProjectPath "E:\my-app"

# Run build only
$buildResults = Invoke-NpmBuild -ProjectPath "E:\my-app"
```

All results include parsed pass/fail counts, error messages, and success status.

#### Integration Example

```powershell
# In development loop iteration
$criteria = $feature.acceptanceCriteria
$projectPath = Join-Path $BaseDir "my-web-app"

# Run comprehensive tests
$testResults = Invoke-ComprehensiveTests `
    -ProjectPath $projectPath `
    -PRDId $PRD_ID `
    -AcceptanceCriteria $criteria `
    -BaseUrl "http://localhost:3000"

# Check if all tests passed
if ($testResults.OverallSuccess) {
    Write-Host "✓ All acceptance criteria verified!"
} else {
    # Generate feedback for AI
    $feedback = $testResults.Summary
    # Continue loop with fixes
}
```

### Custom Test Execution

You can also run specific tests manually if needed:

```powershell
# Run only failed tests
npm test -- --grep "@failed"

# Run specific test suite
npm test -- tests/login.spec.ts

# Run with UI (non-headless)
npm run test:ui
```

### Parallel Testing

Playwright runs tests in parallel by default. To control concurrency:

```typescript
// playwright.config.ts
export default defineConfig({
  workers: process.env.CI ? 1 : 4,  // 4 workers locally, 1 in CI
  // ...
});
```

### CI/CD Integration

Example GitHub Actions workflow:

```yaml
name: E2E Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: Install dependencies
        run: npm ci
      
      - name: Install Playwright
        run: npx playwright install --with-deps
      
      - name: Run E2E tests
        run: npm test
      
      - name: Upload test results
        uses: actions/upload-artifact@v3
        if: always()
        with:
          name: playwright-report
          path: playwright-report/
```

### Performance Testing

Generate performance metrics:

```typescript
test('Page load performance', async ({ page }) => {
  const startTime = Date.now();
  await page.goto('http://localhost:3000');
  const loadTime = Date.now() - startTime;
  
  expect(loadTime).toBeLessThan(3000);  // Under 3 seconds
});
```

## API Reference

### Module Functions

#### Initialize-PlaywrightTests
```powershell
Initialize-PlaywrightTests [-PRDId] <string> [-ConfigPath] <string> [-OutputDir] <string>
```
Initialize the testing environment for a PRD.

#### New-PlaywrightTest
```powershell
New-PlaywrightTests [-AcceptanceCriteria] <string[]> [-PRDId] <string> [-BaseUrl] <string> [-TechStack] <string>
```
Generate Playwright test code from acceptance criteria.

#### Invoke-PlaywrightTests
```powershell
Invoke-PlaywrightTests [[-TestFile] <string>] [[-Timeout] <int>] [[-Headless] <bool>]
```
Execute Playwright tests and return results.

#### Test-AndDecide
```powershell
Test-AndDecide [[-MaxRetries] <int>] [[-RetryDelay] <int>]
```
Run tests and decide whether to continue or exit the loop.

#### Get-TestFeedback
```powershell
Get-TestFeedback [-TestResults] <hashtable>
```
Generate detailed feedback from test failures.

#### New-TestReport
```powershell
New-TestReport [[-OutputPath] <string>]
```
Generate a comprehensive test report in markdown format.

#### New-TestPlan
```powershell
New-TestPlan [-AcceptanceCriteria] <string[]> [[-OutputPath] <string>]
```
Generate a test plan document from acceptance criteria.

## Integration with OpenCode MCP

The Playwright MCP server in your `opencode.json` is used for:

1. **Test Execution**: Running Playwright tests via MCP tools
2. **Browser Automation**: Interacting with web pages during tests
3. **Screenshot Capture**: Capturing visual evidence of test failures
4. **Video Recording**: Recording test runs for debugging

Configuration in `opencode.json`:

```json
{
  "mcp": {
    "playwright": {
      "type": "local",
      "command": ["npx", "@playwright/mcp@latest"],
      "enabled": true
    }
  }
}
```

## Future Enhancements

Planned improvements to the E2E testing system:

1. **Visual Regression Testing**: Compare screenshots against baseline
2. **API Testing Framework**: Dedicated API testing capabilities
3. **Mobile Testing**: Support for mobile device emulation
4. **Performance Metrics**: Built-in performance tracking
5. **Custom Selectors**: AI-powered selector generation
6. **Test Data Management**: Automated test data generation
7. **Flaky Test Detection**: Automatic identification of unstable tests
8. **Test Coverage Reports**: Integration with code coverage tools

## Support

For issues or questions:

1. Check this documentation first
2. Review test logs in `prd/logs/<prd-id>.md`
3. Check test reports in `tests/<prd-id>/`
4. Enable verbose mode for detailed debugging

## Summary

The E2E testing integration with Playwright provides:

✅ Automated test generation from acceptance criteria
✅ Realistic end-to-end testing
✅ Intelligent development loop with feedback
✅ Comprehensive reporting and debugging
✅ CI/CD ready
✅ Extensible and customizable

This ensures that your software is thoroughly tested before being marked as complete, improving quality and reducing bugs in production.