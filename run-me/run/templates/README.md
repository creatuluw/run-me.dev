# Template Directory

This directory contains base templates for generating PRD execution scripts.

## Templates

- `base-run-script.ps1` - Main execution script template (PowerShell)
- `base-run-script.sh` - Main execution script template (Bash)
- `base-test.ps1` - Test script template (PowerShell)
- `base-test.sh` - Test script template (Bash)
- `base-prompt.md` - OpenCode prompt template
- `base-config.json` - Configuration file template

## Recent Updates (2025-01-15)

### Key Changes to Templates

The templates have been updated with simplified, production-ready logic based on the working PRD-TEST-001 implementation:

#### base-run-script.ps1

**Added TEST MODE support:**
- Scripts can now run in TEST MODE when `$env:RALPH_MODE -eq "TEST"`
- AI protection and user confirmation are skipped in TEST MODE
- OpenCode execution is skipped in TEST MODE

**Simplified testing approach:**
- Removed complex Playwright integration (now optional)
- Focus on simple test file execution
- Tests run from `{{PRD_ID}}-test.ps1` in the PRD directory
- Fallback to placeholder testing if test file not found

**Improved feedback generation:**
- Simplified test feedback format
- Clear pass/fail indicators per criterion
- Actionable recommendations for failed tests

**Local PRD JSON loading:**
- Scripts now load PRD data from local `{{PRD_ID}}.json` file first
- Falls back to database if local file not found
- Enables self-contained PRD execution

**Streamlined execution loop:**
- Clear step-by-step execution flow
- Better error handling and logging
- Automatic retry logic with configurable delays

#### base-test.ps1

**Simplified test framework:**
- Removed complex Playwright dependencies
- Focus on practical test patterns
- Clear test result reporting

**New test helper functions:**
- `Test-FileExists` - Check if files exist and optionally show content
- `Test-CommandSuccess` - Run commands and check exit codes
- Placeholder tests with clear customization instructions

**Self-contained execution:**
- Loads PRD data from local JSON file
- Works independently of Playwright modules
- Easy to customize for different PRD types

**Better documentation:**
- Inline comments explaining test patterns
- Clear examples for common test scenarios
- Guidance on implementing actual tests vs. placeholders

### Migration Notes

When generating new scripts from these updated templates:

1. **Test scripts will be simpler** - Focus on testing actual acceptance criteria
2. **TEST MODE is available** - Use for automated testing without AI interaction
3. **Local PRD JSON** - Each PRD run directory should have its PRD data in `{{PRD_ID}}.json`
4. **Simplified feedback** - Test reports are now more concise and actionable

### Compatibility

The updated templates maintain backward compatibility with existing PRD workflows while providing:
- Better test mode support for automated testing
- Simplified code that's easier to maintain
- Clearer error messages and feedback
- More reliable execution with better error handling

## Documentation

- **[Template Fixes & Patterns](../docs/template-fixes.md)** - Comprehensive guide to patterns, fixes, and best practices
  - Path resolution patterns
  - Unicode character handling
  - String interpolation best practices
  - AI protection implementation
  - Environment variable defaults
  - Error handling and logging
  - Cross-platform considerations

## Usage

Templates are used by the Ralph system to generate PRD-specific scripts with proper paths and configurations.

## Template Variables

All templates use placeholders that are replaced during generation:

- `{{PRD_ID}}` - Unique PRD identifier
- `{{TITLE}}` - PRD title
- `{{TYPE}}` - Type of work
- `{{PRIORITY}}` - Priority level
- `{{DESCRIPTION}}` - Full description (used in prompts)
- `{{ACCEPTANCE_CRITERIA}}` - List of acceptance criteria
- `{{TECHNOLOGIES}}` - Tech stack
- `{{DEPENDENCIES}}` - Dependencies
- `{{CONSTRAINTS}}` - Constraints
- `{{NOTES}}` - Additional notes
- `{{TIMESTAMP}}` - ISO timestamp
- `{{INTERVIEW_ID}}` - Associated interview ID

## Key Features

### AI Protection

All execution scripts include AI protection to prevent autonomous execution:

1. **Safety Checks:** Validates execution context before proceeding
2. **User Confirmation:** Requires explicit approval before AI work
3. **Environment Override:** Allows CI/CD execution with `RALPH_EXECUTE=true`
4. **Interactive Detection:** Warns on non-interactive sessions
5. **TEST MODE:** Bypasses protections when `RALPH_MODE=TEST` (for automated testing)

**New TEST MODE feature:**
- Set `$env:RALPH_MODE="TEST"` to run scripts without AI protection
- Skips user confirmation prompts
- Skips actual OpenCode execution (for testing workflow only)
- Useful for CI/CD pipelines and automated testing

### Unicode Characters

Special characters replaced with variables for cross-platform compatibility:

```powershell
$checkmark = [char]0x2713    # ✓
$crossmark = [char]0x2717   # ✗
$warning = "!"                 # !
$info = "i"                   # i
```

```bash
checkmark=$'\u2713'            # ✓
crossmark=$'\u2717'           # ✗
```

### Path Resolution

Dynamic path calculation based on script location:

```powershell
$BaseDir = Split-Path $PSScriptRoot -Parent
$PRDPath = Join-Path $BaseDir "prd.json"

# New: Local PRD JSON for self-contained execution
$prdJsonPath = Join-Path $PSScriptRoot "$PRD_ID.json"
```

## Best Practices

1. **Use relative paths based on script location**
2. **Include AI protection to prevent autonomous execution**
3. **Use proper error handling with try-catch blocks**
3. **Log all operations for debugging**
4. **Follow PowerShell/Bash coding standards**
5. **Replace Unicode characters with variables**
6. **Calculate complex values separately before string interpolation**
7. **Provide defaults for environment variables**
8. **Use TEST MODE for automated testing without AI interaction**
9. **Load PRD data from local JSON files when available**

## Template Validation

All templates have been validated for:
- ✅ PowerShell syntax (no parsing errors)
- ✅ Bash syntax (valid shell scripts)
- ✅ AI protection functions present and working
- ✅ Unicode characters properly replaced
- ✅ String interpolation fixed
- ✅ Path resolution dynamic and flexible

## Testing

See [Template Fixes & Patterns](../docs/template-fixes.md) for complete testing checklist.

### Quick Test Guide

**Test the templates:**
1. Generate a new PRD run from the updated templates
2. Run in TEST MODE: `$env:RALPH_MODE="TEST"; .\PRD-XXX-run.ps1`
3. Verify the workflow completes without errors
4. Check log files for proper formatting
5. Validate that placeholder tests run correctly

**Test with actual AI execution:**
1. Set up prompt file: `{{PRD_ID}}-prompt.md`
2. Run normally: `.\PRD-XXX-run.ps1`
3. Confirm AI protection prompts appear
4. Approve and verify OpenCode execution
5. Check test results in log file

## Issues or Questions

If you encounter issues with templates:

1. Check [Template Fixes & Patterns](../docs/template-fixes.md)
2. Review the patterns and common mistakes sections
3. Ensure environment variables are set correctly
4. Validate script syntax before execution
5. Check that paths resolve correctly from execution directory
6. Verify local PRD JSON file exists if using self-contained mode
7. For TEST MODE issues, ensure `RALPH_MODE` environment variable is set
8. Check that `{{PRD_ID}}-test.ps1` exists and is executable
