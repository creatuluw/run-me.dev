# Ralph Operating Manual - Lite

## Quick Guide

**Create PRD**: Feed RUN-ME.md to OpenCode, answer 9 questions (type, title, description, criteria, priority, dependencies, tech, constraints, notes), approve recap.

**Execute**: Navigate to `/prd/runs/<prd-id>/`, run `.\<prd-id>-run.ps1`.

**Monitor**: Watch `/prd/logs/<prd-id>.md` for real-time progress.

**Key Files**:
- `RUN-ME.md` - Start here
- `prd/prd.json` - All PRDs
- `prd/runs/<prd-id>/` - Generated scripts
- `prd/logs/<prd-id>.md` - Execution logs
- `interviews/<interview-id>.md` - Transcripts

All work traceable from interview through execution.