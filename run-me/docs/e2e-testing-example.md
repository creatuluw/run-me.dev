# E2E Testing Integration - Complete Example

## Overview

This document provides a complete, step-by-step example of how the Ralph E2E testing integration works with a real-world scenario.

## Scenario: Building a User Authentication System

We'll implement a simple user authentication system with the following features:
- User registration
- User login
- Password reset
- User profile

## Step 1: Create PRD

### PRD Details

```json
{
  "id": "AUTH-20250108-001",
  "type": "feature",
  "title": "User Authentication System",
  "priority": "high",
  "description": "Implement complete user authentication with registration, login, password reset, and profile management",
  "acceptanceCriteria": [
    "User can navigate to /register page",
    "User can register with valid email and password",
    "Registration form validates email format",
    "Registration form validates password strength (min 8 chars)",
    "User can navigate to /login page",
    "User can login with valid credentials",
    "Login form shows error for invalid credentials",
    "Logged in user can access /profile page",
    "User can request password reset from /forgot-password",
    "Password reset form requires valid email address"
  ],
  "technologies": ["React", "Node.js", "Express", "MongoDB"],
  "dependencies": [],
  "constraints": ["Must use JWT for authentication", "Passwords must be hashed with bcrypt"],
  "status": "PENDING",
  "passes": false,
  "interviewId": "INT-20250108-001",
  "createdAt": "2025-01-08T10:00:00Z"
}
```

### Generated Configuration (AUTH-20250108-001-config.json)

```json
{
  "prdId": "AUTH-20250108-001",
  "title": "User Authentication System",
  "type": "feature",
  "createdAt": "2025-01-08T10:00:00Z",

  "execution": {
    "timeout": 300,
    "retries": 5,
    "verbose": true,
    "dryRun": false
  },

  "playwright": {
    "enabled": true,
    "baseUrl": "http://localhost:3000",
    "headless": true,
    "timeout": 30000,
    "retries": 2,
    "browsers": ["chromium"],
    "maxRetries": 5,
    "retryDelay": 30,
    "generateTests": true,
    "testOutputDir": "tests/AUTH-20250108-001",
    "reportFormat": ["html", "json", "list"],
    "screenshots": "only-on-failure",
    "video": "retain-on-failure",
    "trace": "on-first-retry"
  },

  "openCode": {
    "model": "anthropic/claude-sonnet-4-5",
    "temperature": 0.7,
    "maxTokens": 4000,
    "timeout": 180
  }
}
```

## Step 2: Generated Playwright Tests

### Test File: tests/AUTH-20250108-001/AUTH-20250108-001-e2e.spec.ts

```typescript
import { test, expect } from '@playwright/test';

// E2E Tests for PRD: AUTH-20250108-001
// Base URL: http://localhost:3000
// Tech Stack: web
// Generated: 2025-01-08 10:00:00

test.describe('AUTH-20250108-001 E2E Tests', () => {

  test('User can navigate to /register page', async ({ page }) => {
    // Test: User can navigate to /register page
    await page.goto('http://localhost:3000/register');
    await expect(page).toHaveURL(/register/);
    // Verify page loads without errors
    const title = await page.title();
    expect(title).toBeTruthy();
    console.log('Successfully navigated to /register');
  });

  test('User can register with valid email and password', async ({ page }) => {
    // Test: User can register with valid email and password
    await page.goto('http://localhost:3000/register');
    await page.fill('input[name="username"], input[name="email"], input[type="email"]', 'test@example.com');
    await page.fill('input[name="password"], input[type="password"]', 'TestPassword123!');
    await page.click('button[type="submit"], button:has-text("Register"), button:has-text("Sign Up")');

    // Wait for navigation and verify
    await page.waitForURL('**/profile', { timeout: 5000 });
    await expect(page).toHaveURL(/profile|dashboard/);
    console.log('Registration successful');
  });

  test('Registration form validates email format', async ({ page }) => {
    // Test: Registration form validates email format
    await page.goto('http://localhost:3000/register');
    
    // Try with invalid email
    await page.fill('input[name="email"], input[type="email"]', 'invalid-email');
    await page.fill('input[name="password"], input[type="password"]', 'TestPassword123!');
    await page.click('button[type="submit"], button:has-text("Register")');
    
    // Verify error message appears
    await expect(page.locator('.error, .alert-error, [role="alert"]')).toBeVisible();
    console.log('Email validation working');
  });

  test('Registration form validates password strength (min 8 chars)', async ({ page }) => {
    // Test: Registration form validates password strength (min 8 chars)
    await page.goto('http://localhost:3000/register');
    
    // Try with short password
    await page.fill('input[name="email"], input[type="email"]', 'test@example.com');
    await page.fill('input[name="password"], input[type="password"]', 'short');
    await page.click('button[type="submit"], button:has-text("Register")');
    
    // Verify error message appears
    await expect(page.locator('.error, .alert-error, [role="alert"]')).toBeVisible();
    console.log('Password validation working');
  });

  test('User can navigate to /login page', async ({ page }) => {
    // Test: User can navigate to /login page
    await page.goto('http://localhost:3000/login');
    await expect(page).toHaveURL(/login/);
    // Verify page loads without errors
    const title = await page.title();
    expect(title).toBeTruthy();
    console.log('Successfully navigated to /login');
  });

  test('User can login with valid credentials', async ({ page }) => {
    // Test: User can login with valid credentials
    await page.goto('http://localhost:3000/login');
    await page.fill('input[name="username"], input[name="email"], input[type="email"]', 'test@example.com');
    await page.fill('input[name="password"], input[type="password"]', 'TestPassword123!');
    await page.click('button[type="submit"], button:has-text("Login"), button:has-text("Sign In")');

    // Wait for navigation and verify
    await page.waitForURL('**/profile', { timeout: 5000 });
    await expect(page).toHaveURL(/profile|dashboard/);
    console.log('Login successful');
  });

  test('Login form shows error for invalid credentials', async ({ page }) => {
    // Test: Login form shows error for invalid credentials
    await page.goto('http://localhost:3000/login');
    await page.fill('input[name="username"], input[name="email"], input[type="email"]', 'wrong@example.com');
    await page.fill('input[name="password"], input[type="password"]', 'WrongPassword123!');
    await page.click('button[type="submit"], button:has-text("Login")');

    // Verify error message appears
    await expect(page.locator('.error, .alert-error, [role="alert"]')).toBeVisible();
    console.log('Invalid credentials error displayed');
  });

  test('Logged in user can access /profile page', async ({ page }) => {
    // Test: Logged in user can access /profile page
    // First login
    await page.goto('http://localhost:3000/login');
    await page.fill('input[name="username"], input[name="email"], input[type="email"]', 'test@example.com');
    await page.fill('input[name="password"], input[type="password"]', 'TestPassword123!');
    await page.click('button[type="submit"], button:has-text("Login")');

    // Wait for login
    await page.waitForURL('**/profile', { timeout: 5000 });

    // Now access profile
    await page.goto('http://localhost:3000/profile');
    await expect(page).toHaveURL(/profile/);
    
    // Verify profile content is visible
    await expect(page.locator('.profile, [data-testid="profile"], .user-info')).toBeVisible();
    console.log('Profile page accessible');
  });

  test('User can request password reset from /forgot-password', async ({ page }) => {
    // Test: User can request password reset from /forgot-password
    await page.goto('http://localhost:3000/forgot-password');
    await page.fill('input[name="email"], input[type="email"]', 'test@example.com');
    await page.click('button[type="submit"], button:has-text("Reset Password"), button:has-text("Send Link")');

    // Verify success message
    await expect(page.locator('.success, .alert-success, [role="alert"]:has-text("sent")')).toBeVisible();
    console.log('Password reset request submitted');
  });

  test('Password reset form requires valid email address', async ({ page }) => {
    // Test: Password reset form requires valid email address
    await page.goto('http://localhost:3000/forgot-password');
    await page.fill('input[name="email"], input[type="email"]', 'invalid-email');
    await page.click('button[type="submit"], button:has-text("Reset Password")');

    // Verify error message
    await expect(page.locator('.error, .alert-error, [role="alert"]')).toBeVisible();
    console.log('Email validation on reset form working');
  });
});
```

### Playwright Configuration: tests/AUTH-20250108-001/playwright.config.ts

```typescript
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
    baseURL: 'http://localhost:3000',
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
  },
  projects: [
    {
      name: 'chromium',
      use: { browserName: 'chromium' },
    },
  ],
  webServer: {
    command: 'npm run dev',
    port: 3000,
    reuseExistingServer: !process.env.CI,
    timeout: 120000,
  },
});
```

### Package.json for Tests: tests/AUTH-20250108-001/package.json

```json
{
  "name": "ralph-e2e-AUTH-20250108-001",
  "version": "1.0.0",
  "description": "E2E tests for AUTH-20250108-001",
  "scripts": {
    "test": "playwright test",
    "test:ui": "playwright test --ui",
    "test:headed": "playwright test --headed",
    "report": "playwright show-report"
  },
  "devDependencies": {
    "@playwright/test": "^1.40.0"
  }
}
```

## Step 3: Development Loop Execution

### Iteration 1 - Initial Implementation

**Console Output:**
```
════════════════════════════════════════════════════════════════════════════════
║                        RALPH DEVELOPMENT LOOP                               ║
════════════════════════════════════════════════════════════════════════════════

Configuration:
  Max Retries: 5
  Retry Delay: 30s
  Testing Mode: Playwright E2E

STEP INIT: Initializing Playwright testing
  → Generating Playwright tests from acceptance criteria...
  ✓ Test plan created: tests/AUTH-20250108-001/TEST-PLAN.md

════════════════════════════════════════════════════════════════════════════════
║                           LOOP ITERATION 1 / 5                               ║
════════════════════════════════════════════════════════════════════════════════

STEP A.1: Executing OpenCode to implement fixes
  Providing feedback from previous test results...
[OpenCode executes and generates authentication system]
  ✓ OpenCode completed

STEP B.1: Running E2E tests with Playwright

Test Results:
  Total: 10 | Passed: 4 | Failed: 6

  Tests failed. Will retry in 30 seconds...
```

**Test Feedback Generated:**
```markdown
## 🔍 Test Results Analysis

**Execution Time:** 2025-01-08 10:15:23

### Summary

- **Total Tests:** 10
- **Passed:** 4 ✓
- **Failed:** 6 ✗
- **Skipped:** 0
- **Duration:** 42.15s

### Acceptance Criteria Status

1. ✓ User can navigate to /register page
2. ✗ User can register with valid email and password
3. ✗ Registration form validates email format
4. ✗ Registration form validates password strength (min 8 chars)
5. ✓ User can navigate to /login page
6. ✗ User can login with valid credentials
7. ✗ Login form shows error for invalid credentials
8. ✓ Logged in user can access /profile page
9. ✗ User can request password reset from /forgot-password
10. ✗ Password reset form requires valid email address

### ❌ Failed Tests Details

**1. Test: User can register with valid email and password**

**Error:**
```
Error: locator.click: Target closed
=========================== logs ===========================
navigating to "http://localhost:3000/register", waiting until "load"
============================================================
    at /tests/AUTH-20250108-001/e2e.spec.ts:18:25
```

**2. Test: Registration form validates email format**

**Error:**
```
Error: Timed out 5000ms waiting for expect(locator).toBeVisible()
Expected: found
Received: null
    at /tests/AUTH-20250108-001/e2e.spec.ts:29:42
```

**3. Test: Registration form validates password strength**

**Error:**
```
Error: Timed out 5000ms waiting for expect(locator).toBeVisible()
Expected: found
Received: null
    at /tests/AUTH-20250108-001/e2e.spec.ts:40:42
```

[... more failures ...]

### 🎯 Action Required

The tests above have failed. Please:

1. **Review the Error Messages** - Understand what went wrong
2. **Check the Implementation** - Verify the code matches the acceptance criteria
3. **Fix the Issues** - Update code to resolve test failures
4. **Test Thoroughly** - Run tests again to verify fixes
5. **Ensure No Regressions** - Don't break existing functionality

### 📋 Next Steps

The development loop will continue. After you fix the issues:
1. Save your changes
2. Wait for the next test execution
3. Verify all tests pass
4. The loop will complete when all acceptance criteria are met
```

### Iteration 2 - Fixing Issues

**Console Output:**
```
════════════════════════════════════════════════════════════════════════════════
║                           LOOP ITERATION 2 / 5                               ║
════════════════════════════════════════════════════════════════════════════════

STEP A.2: Executing OpenCode to implement fixes
  Providing feedback from previous test results...
  
[OpenCode analyzes failures and fixes issues:
- Added proper error message display components
- Fixed form validation logic
- Added required form fields
- Fixed selector issues]

  ✓ OpenCode completed

STEP B.2: Running E2E tests with Playwright

Test Results:
  Total: 10 | Passed: 8 | Failed: 2

  Tests failed. Will retry in 30 seconds...
```

**Updated Test Feedback:**
```markdown
## 🔍 Test Results Analysis

**Execution Time:** 2025-01-08 10:17:45

### Summary

- **Total Tests:** 10
- **Passed:** 8 ✓
- **Failed:** 2 ✗
- **Skipped:** 0
- **Duration:** 38.22s

### ❌ Failed Tests Details

**1. Test: User can login with valid credentials**

**Error:**
```
Error: Timed out 5000ms waiting for expect(page).toHaveURL()
Expected string: /profile|dashboard/
Received: "http://localhost:3000/login"
```

**2. Test: Login form shows error for invalid credentials**

**Error:**
```
Error: Timed out 5000ms waiting for expect(locator).toBeVisible()
```

### 🎯 Action Required

Login functionality needs to be completed:
1. Implement actual login authentication logic
2. Add redirect after successful login
3. Display error message for failed login
```

### Iteration 3 - Final Fixes

**Console Output:**
```
════════════════════════════════════════════════════════════════════════════════
║                           LOOP ITERATION 3 / 5                               ║
════════════════════════════════════════════════════════════════════════════════

STEP A.3: Executing OpenCode to implement fixes
  Providing feedback from previous test results...
  
[OpenCode completes login implementation:
- Adds JWT authentication
- Implements login API endpoint
- Adds redirect after login
- Adds error handling]

  ✓ OpenCode completed

STEP B.3: Running E2E tests with Playwright

Test Results:
  Total: 10 | Passed: 10 | Failed: 0

✓ ✓ ALL TESTS PASSED!

STEP FINAL: Generating test report
  ✓ Test report: tests/AUTH-20250108-001/TEST-REPORT.md
```

## Step 4: Final Test Report

### tests/AUTH-20250108-001/TEST-REPORT.md

```markdown
# E2E Test Report

**Generated:** 2025-01-08 10:20:30

## Summary

| Metric | Value |
|--------|-------|
| Total Tests | 10 |
| Passed | 10 ✓ |
| Failed | 0 ✗ |
| Skipped | 0 |
| Duration | 35.18s |
| Success Rate | 100% |

## Test Results

### ✓ User can navigate to /register page

**Status:** passed
**Duration:** 1.23s

### ✓ User can register with valid email and password

**Status:** passed
**Duration:** 2.45s

### ✓ Registration form validates email format

**Status:** passed
**Duration:** 1.89s

### ✓ Registration form validates password strength (min 8 chars)

**Status:** passed
**Duration:** 1.67s

### ✓ User can navigate to /login page

**Status:** passed
**Duration:** 1.12s

### ✓ User can login with valid credentials

**Status:** passed
**Duration:** 3.78s

### ✓ Login form shows error for invalid credentials

**Status:** passed
**Duration:** 2.34s

### ✓ Logged in user can access /profile page

**Status:** passed
**Duration:** 4.56s

### ✓ User can request password reset from /forgot-password

**Status:** passed
**Duration:** 2.91s

### ✓ Password reset form requires valid email address

**Status:** passed
**Duration:** 1.92s

## Execution Log

- Iteration 1: 4/10 passed (40%)
- Iteration 2: 8/10 passed (80%)
- Iteration 3: 10/10 passed (100%) ✓

## Conclusion

All acceptance criteria have been successfully verified through automated E2E testing.

**Status:** PASSED
**Total Iterations:** 3
**Total Time:** 3m 45s
```

## Step 5: PRD Completion

### prd/logs/AUTH-20250108-001.md

```markdown
# PRD Log: AUTH-20250108-001 - User Authentication System

## Metadata

**PRD ID:** AUTH-20250108-001
**Title:** User Authentication System
**Type:** feature
**Priority:** high
**Status:** DONE

## Timeline

### Created
- **Time:** 2025-01-08 10:00:00
- **Event:** PRD created from interview INT-20250108-001

### Execution Started
- **Time:** 2025-01-08 10:15:00
- **Event:** Development loop started

### Code Generation Complete (Iteration 1)
- **Time:** 2025-01-08 10:15:23
- **Event:** OpenCode completed initial implementation
- **Details:** Generated authentication system with forms

### Tests Failed (Iteration 1)
- **Time:** 2025-01-08 10:16:05
- **Event:** E2E tests failed
- **Details:** 6/10 tests failed - validation and form issues

### Code Generation Complete (Iteration 2)
- **Time:** 2025-01-08 10:17:12
- **Event:** OpenCode fixed validation issues
- **Details:** Added error messages and fixed selectors

### Tests Failed (Iteration 2)
- **Time:** 2025-01-08 10:17:50
- **Event:** E2E tests failed
- **Details:** 2/10 tests failed - login authentication incomplete

### Code Generation Complete (Iteration 3)
- **Time:** 2025-01-08 10:19:05
- **Event:** OpenCode completed login implementation
- **Details:** Added JWT authentication and API endpoints

### All Tests Passed (Iteration 3)
- **Time:** 2025-01-08 10:20:30
- **Event:** All E2E tests passed
- **Details:** 10/10 tests passed - all acceptance criteria met

### Execution Completed
- **Time:** 2025-01-08 10:21:00
- **Event:** PRD marked as DONE
- **Details:** Git commit created: a1b2c3d4

## Achievements

- ✓ Successfully implemented user registration with validation
- ✓ Successfully implemented user login with JWT authentication
- ✓ Successfully implemented password reset functionality
- ✓ Successfully implemented user profile page
- ✓ All 10 acceptance criteria verified through E2E tests
- ✓ 100% test success rate achieved

## Issues

- [Iteration 1] Form validation not displaying error messages
  - **Status:** Fixed
  - **Fix:** Added error message components to forms
  
- [Iteration 1] Form selectors incorrect
  - **Status:** Fixed
  - **Fix:** Updated test selectors to match actual DOM

- [Iteration 2] Login authentication not implemented
  - **Status:** Fixed
  - **Fix:** Added JWT authentication middleware and API endpoints

## Status Changes

1. PENDING → IN_PROGRESS (10:15:00)
2. IN_PROGRESS → DONE (10:21:00)

## Execution History

| Iteration | Time | Tests Passed | Tests Failed | Duration |
|-----------|------|---------------|--------------|----------|
| 1 | 10:15:23 | 4 | 6 | 42.15s |
| 2 | 10:17:12 | 8 | 2 | 38.22s |
| 3 | 10:19:05 | 10 | 0 | 35.18s |

## Test Artifacts

- **Test Report:** tests/AUTH-20250108-001/TEST-REPORT.md
- **Test Plan:** tests/AUTH-20250108-001/TEST-PLAN.md
- **HTML Report:** tests/AUTH-20250108-001/playwright-report/index.html
- **Test Results:** tests/AUTH-20250108-001/test-results.json

## Files Generated

- `src/components/RegisterForm.jsx`
- `src/components/LoginForm.jsx`
- `src/components/ForgotPasswordForm.jsx`
- `src/components/ProfilePage.jsx`
- `src/api/auth.js`
- `src/middleware/auth.js`
- `src/pages/Register.jsx`
- `src/pages/Login.jsx`
- `src/pages/Profile.jsx`
- `tests/AUTH-20250108-001/AUTH-20250108-001-e2e.spec.ts`

## Notes

The development loop successfully completed after 3 iterations. The automated E2E testing with Playwright provided valuable feedback that guided the AI in implementing a robust authentication system. All acceptance criteria were met with 100% test pass rate.
```

## Viewing the Results

### HTML Report
```bash
cd tests/AUTH-20250108-001
npx playwright show-report
# Opens browser with interactive test results
```

### Test Screenshots (from failures)
```bash
# Screenshots of test failures are saved in:
tests/AUTH-20250108-001/test-results/
├── AUTH-20250108-001-e2e-spec-ts-register-validation-failed.png
├── AUTH-20250108-001-e2e-spec-ts-login-failed.png
└── ...
```

### Video Recordings (from failures)
```bash
# Video recordings are saved in:
tests/AUTH-20250108-001/test-results/
├── AUTH-20250108-001-e2e-spec-ts-register-validation.webm
├── AUTH-20250108-001-e2e-spec-ts-login.webm
└── ...
```

## Key Takeaways

1. **Automated Test Generation**: Acceptance criteria automatically become Playwright tests
2. **Intelligent Loop**: System identifies failures and provides specific feedback
3. **Progressive Improvement**: Each iteration fixes issues identified by tests
4. **Quality Assurance**: 100% of acceptance criteria must pass before completion
5. **Comprehensive Reporting**: Detailed reports, screenshots, and videos for debugging

## Benefits Over Manual Testing

| Aspect | Manual Testing | With E2E Integration |
|--------|---------------|---------------------|
| Test Coverage | Partial | Complete (all criteria) |
| Consistency | Variable | 100% consistent |
| Feedback Time | Minutes/Hours | Seconds |
| Documentation | Manual | Auto-generated |
| Regression Testing | Time-consuming | Instant |
| Debugging | Difficult | Screenshots + Video + Logs |

## Summary

This example demonstrates how the Ralph E2E testing integration transforms the development process from manual verification to an automated, test-driven workflow. The system:

1. Generates tests automatically from acceptance criteria
2. Executes tests after each code iteration
3. Provides detailed feedback on failures
4. Continues until all tests pass
5. Documents everything comprehensively

The result is higher quality code, faster development cycles, and complete confidence that all requirements are met.