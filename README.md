# Ralph - Automated PRD Processing System

Ralph is an AI-powered development assistant that transforms requirements into working code through structured interviews and automated execution.

## How It Works

1. **Start**: Feed `RUN-ME.md` to OpenCode to begin an interactive interview
2. **Define**: Answer questions about work (New Project, feature, refactor, or bugfix)
3. **Approve**: Review recap and confirm
4. **Plan (for big asks)**: If the ask is large, Ralph intelligently breaks it down into multiple well-sized PRDs with proper dependencies
5. **Generate**: Ralph creates PRD entry(s), interview transcript, and execution scripts
6. **Execute**: Run generated scripts to implement work (follow dependency order for multi-PRD plans)
7. **Track**: Monitor progress in `/prd/logs/<prd-id>.md`

## Work Types

- **New Project**: Creating an entirely new application or system from scratch. Requirements are gathered and broken down into multiple PRDs automatically.
- **New Feature**: Adding new functionality to existing system
- **Refactor**: Improving existing code structure or performance
- **Bugfix**: Fixing identified issues or defects
- **Other**: Infrastructure, documentation, research, or other work

## PRD Chunking

For large asks, Ralph automatically breaks work into multiple PRDs:

**Triggers for multi-PRD planning:**
- Type is "New Project"
- 10+ acceptance criteria
- Description is >500 words
- Multiple independent features mentioned
- High complexity noted

**Benefits of chunking:**
- Each PRD has 3-7 criteria (well-sized)
- Logical grouping by theme/functionality
- Proper dependencies established
- Independent testability
- Clear execution order

## Key Folders

- `/prd/` - PRD database, generated scripts, and execution logs
- `/interviews/` - Interview transcripts (includes PRD plans for multi-PRD)
- `/docs/` - Comprehensive documentation (full + lite versions)
- `/run/` - Template logic for generating PRD-specific code

## Quick Start

1. Feed `RUN-ME.md` to OpenCode
2. Complete interview
3. Run: `.\prd\runs\<prd-id>\<prd-id>-run.ps1`
4. Monitor: `Get-Content .\prd\logs\<prd-id>.md`

All PRDs are tracked in `/prd/prd.json` with complete history and status.
