# Troubleshooting Guide - Lite

## Quick Fixes

**Script won't execute**: Set execution policy: `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`

**OpenCode not found**: Install from https://opencode.ai/, add to PATH

**Tests failing**: Review log, check generated code, update PRD

**PRD not updating**: Manually update prd.json status field

**Interview not saved**: Check permissions, recreate from PRD data

## Recovery

- Restore from backup: `Copy-Item prd.json.backup prd.json`
- Validate JSON: `Get-Content prd\prd.json | ConvertFrom-Json`

## Prevention

- Backup prd.json daily
- Validate before running scripts
- Keep templates updated

For detailed help, see full troubleshooting guide.