# Ralph Modules

This directory contains reusable PowerShell modules that extend Ralph's functionality.

## Available Modules

### Playwright-Tests.psm1

**Purpose:** Comprehensive end-to-end testing integration with Playwright MCP for the Ralph development loop.

**Features:**
- Automated test generation from acceptance criteria
- Playwright test execution and result parsing
- Intelligent development loop with automatic retries
- Detailed feedback generation for AI-driven fixes
- Comprehensive test reporting (HTML, JSON, Markdown)
- Screenshot and video capture on failures

**Key Functions:**

| Function | Description |
|----------|-------------|
| `Initialize-PlaywrightTests` | Sets up testing environment for a PRD |
| `New-PlaywrightTest` | Generates Playwright test code from acceptance criteria |
| `Invoke-PlaywrightTests` | Executes tests and captures results |
| `Test-AndDecide` | Runs tests and determines loop continuation |
| `Get-TestFeedback` | Generates detailed failure feedback for AI |
| `New-TestReport` | Creates comprehensive test reports |
| `New-TestPlan` | Generates test plan from acceptance criteria |
| `Reset-RetryCounter` | Resets retry counter for new PRD |
| `Get-RetryCount` | Gets current retry count |
| `Get-ProjectTechStack` | Detects project technology stack and test commands |
| `Invoke-NpmTest` | Runs unit tests (npm test) and parses results |
| `Invoke-NpmTypecheck` | Runs TypeScript type checking and reports errors |
| `Invoke-NpmBuild` | Runs build verification (npm run build) |
| `Invoke-ComprehensiveTests` | Runs all tests (unit, typecheck, build, E2E) together |
| `New-FeatureList` | Creates structured feature list for tracking progress |
| `Get-TestSteps` | Generates test steps for acceptance criteria |

**Usage Example:**

```powershell
# Import module
Import-Module .\Playwright-Tests.psm1

# Initialize for a PRD
Initialize-PlaywrightTests -PRDId "PRD-001" -ConfigPath "config.json"

# Generate tests from acceptance criteria
$criteria = @("User can login", "Dashboard is visible")
New-PlaywrightTest -AcceptanceCriteria $criteria -PRDId "PRD-001"

# Run tests
$results = Invoke-PlaywrightTests -Timeout 300

# Make decision
$decision = Test-AndDecide -MaxRetries 5
if ($decision.Action -eq "Exit") {
    Write-Host "All tests passed!"
}
```

## Web App Testing Automation

The module now includes comprehensive automated testing for web applications, following best practices from Anthropic's research on long-running agents. This enables Ralph to automatically detect the project's tech stack and run all relevant tests without manual intervention.

### Automated Test Detection

The module automatically detects:
- **Framework**: SvelteKit, React, Next.js, Vue, Express, etc.
- **TypeScript**: Presence of TypeScript and tsconfig.json
- **Test Framework**: Jest, Vitest, Playwright
- **Available Commands**: npm test, npm run typecheck, npm run build, npm run dev

### Comprehensive Test Execution

**Function**: `Invoke-ComprehensiveTests`

Runs a complete test suite including:
1. **Unit Tests**: Executes `npm test` and parses results
2. **Type Checking**: Runs TypeScript type checking
3. **Build Verification**: Validates that the project builds successfully
4. **E2E Tests**: Runs Playwright end-to-end tests

**Usage**:
```powershell
# Run all tests automatically
$allResults = Invoke-ComprehensiveTests `
    -ProjectPath "E:\my-web-app" `
    -PRDId "PRD-001" `
    -AcceptanceCriteria @("User can login", "Search works") `
    -BaseUrl "http://localhost:3000"

# Check overall result
if ($allResults.OverallSuccess) {
    Write-Host "All tests passed!"
} else {
    Write-Host "Some tests failed:"
    $allResults.Errors | ForEach-Object { Write-Host "  - $_" }
}
```

**Output Example**:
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

### Individual Test Functions

Each test phase can also be run independently:

```powershell
# Detect tech stack
$techStack = Get-ProjectTechStack -ProjectPath "E:\my-app"
Write-Host "Framework: $($techStack.framework)"

# Run unit tests only
$testResults = Invoke-NpmTest -ProjectPath "E:\my-app"
Write-Host "Tests: $($testResults.Passed)/$($testResults.Total) passed"

# Run typecheck only
$typecheckResults = Invoke-NpmTypecheck -ProjectPath "E:\my-app"
if ($typecheckResults.Success) {
    Write-Host "No type errors!"
} else {
    $typecheckResults.Errors | ForEach-Object { Write-Host $_ }
}

# Run build only
$buildResults = Invoke-NpmBuild -ProjectPath "E:\my-app"
if ($buildResults.Success) {
    Write-Host "Build succeeded!"
}
```

### Feature List Tracking

**Function**: `New-FeatureList`

Creates a structured JSON feature list following Anthropic's pattern for long-running agents. This helps track progress on each acceptance criterion.

```powershell
# Create feature list from acceptance criteria
$criteria = @(
    "User can login with valid credentials",
    "User can reset password via email",
    "User can update profile information"
)

$featureListPath = New-FeatureList `
    -AcceptanceCriteria $criteria `
    -PRDId "AUTH-001" `
    -OutputPath "features.json"

# Output: features.json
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
    ...
  ]
}
```

### Test Steps Generation

**Function**: `Get-TestSteps`

Automatically generates test steps for any acceptance criterion:

```powershell
$steps = Get-TestSteps -Criterion "User can search for products"
# Returns: @("Navigate to search interface", "Enter search query", "Submit search", "Verify results are displayed", "Check result relevance")

$steps = Get-TestSteps -Criterion "User can login"
# Returns: @("Navigate to login page", "Enter valid credentials", "Click login/submit button", "Verify successful authentication", "Check for expected post-login state")
```

### Integration with Development Loop

The comprehensive testing is designed to work seamlessly with Ralph's development loop:

```powershell
# In base-run-script.ps1 or similar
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
    exit 0
} else {
    # Continue loop with feedback
    $feedback = $testResults.Summary
    # Feed feedback to AI for fixes
    # ...
}
```

### Benefits Over Manual Testing

| Aspect | Manual Testing | Automated Testing |
|--------|---------------|-------------------|
| **Test Execution** | Manual npm commands | Automatic detection and execution |
| **Coverage** | Inconsistent | Comprehensive (unit, typecheck, build, E2E) |
| **Results** | Scattered across terminals | Unified, aggregated report |
| **Feedback Time** | Minutes to hours | Seconds |
| **Error Detection** | Manual review | Automatic parsing and highlighting |
| **Regression Testing** | Manual re-run | Automatic on each iteration |
| **Tech Stack Detection** | Manual | Automatic |
| **CI/CD Ready** | Requires setup | Built-in |

### Best Practices

1. **Always Use Comprehensive Tests**: Use `Invoke-ComprehensiveTests` for complete validation
2. **Let It Detect**: Don't specify test commands - let the module detect them
3. **Review Feature Lists**: Generate and review feature lists to understand test scope
4. **Check Error Details**: When tests fail, review the detailed error messages
5. **Iterate Quickly**: The automated testing enables fast iteration loops
6. **Track Progress**: Use feature list files to track which criteria are complete

### Troubleshooting

**Issue**: Module can't find package.json
```
Solution: Ensure you're passing the correct project root path to Invoke-ComprehensiveTests
```

**Issue**: Tests fail with "command not found"
```
Solution: Ensure Node.js and npm are installed and accessible in PATH
```

**Issue**: Typecheck fails with TS errors
```
Solution: Review the error details in $typecheckResults.Errors, fix type issues in code
```

**Issue**: Build fails but tests pass
```
Solution: Build errors may indicate production-only issues. Check $buildResults.Errors for details
```

**Issue**: E2E tests timeout
```
Solution: Ensure dev server is running on the expected port. Use -BaseUrl parameter to specify correct URL
```

## Adding New Modules

To add a new module:

1. Create a new `.psm1` file in this directory
2. Follow PowerShell module best practices
3. Use `Export-ModuleMember` to expose public functions
4. Add documentation for the module below
5. Update the base-run-script.ps1 template to import it

## Module Structure

```
modules/
├── Playwright-Tests.psm1    # E2E testing integration
├── README.md                # This file
└── [future modules]         # Additional functionality
```

## Dependencies

### Playwright-Tests.psm1

- Node.js and npm
- `@playwright/test` package
- Playwright MCP server (configured in opencode.json)

Install dependencies:

```bash
npm install -g @playwright/test
npx playwright install
```

## Documentation

- [E2E Testing Integration Guide](../../docs/e2e-testing-integration.md)
- [E2E Testing Example](../../docs/e2e-testing-example.md)

## Version History

### 1.0.0 (2025-01-08)
- Initial release of Playwright-Tests.psm1
- Automated test generation from acceptance criteria
- Development loop with intelligent retry logic
- Comprehensive test reporting

## Support

For issues or questions:
- Check the inline help: `Get-Help <FunctionName>`
- Review the documentation in `/docs/`
- Enable verbose mode: `$VerbosePreference = "Continue"`
