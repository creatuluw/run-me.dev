# Ralph Command Index

Quick reference for all manual commands in the Ralph PRD processing system.

## Command Overview

| Step | Command | Purpose | Checks Previous |
|------|---------|---------|-----------------|
| 1 | `01-interview.md` | Conduct interactive interview | No |
| 2 | `02-recap.md` | Recap interview and request approval | Yes (Step 1) |
| 2.5 | `(in RUN-ME.md)` | PRD planning and chunking for big asks | Yes (Step 2) |
| 3 | `03-save-interview.md` | Generate IDs and save interview | Yes (Step 2 or 2.5) |
| 4 | `04-update-database.md` | Append PRD(s) to database | Yes (Step 3) |
| 5 | `05-generate-scripts.md` | Generate PRD-specific scripts | Yes (Step 4) |
| 6 | `06-create-log.md` | Create initial log file(s) | Yes (Step 5) |
| 7 | `07-final-confirmation.md` | Display final confirmation | Yes (Step 6) |

## Usage Flow

```
01-interview.md (Start here)
    ↓
02-recap.md
    ↓
03-save-interview.md
    ↓
04-update-database.md
    ↓
05-generate-scripts.md
    ↓
06-create-log.md
    ↓
07-final-confirmation.md (PRD ready)
```

## How to Use

1. **Start with command 01-interview.md** - Provide this file to an AI agent to begin the interview process
2. **Follow the flow** - Each command will indicate when to proceed to the next
3. **Check prerequisites** - Commands 2-7 will verify previous steps are complete before running
4. **Execute manually** - Each command handles processing, logging, and output similar to the automated version

## Important Notes

- **Commands are independent** - Each command is self-contained with all necessary instructions
- **Automatic verification** - Commands check prerequisites automatically
- **Complete logging** - All actions are logged with timestamps
- **Error handling** - Clear error messages guide you if steps are missed
- **Context preservation** - Each step saves state for use by subsequent steps

## Quick Start

To create a new PRD manually:

```bash
# 1. Run this command with an AI agent
cat run/commands/01-interview.md

# 2. Follow the prompts and complete the interview

# 3. After interview, run the recap
cat run/commands/02-recap.md

# 4. Continue through remaining commands in order
cat run/commands/03-save-interview.md
cat run/commands/04-update-database.md
cat run/commands/05-generate-scripts.md
cat run/commands/06-create-log.md
cat run/commands/07-final-confirmation.md
```

## File Structure Reference

After completing all commands, you will have:

```
run-me.dev/
├── interviews/
│   └── INT-{timestamp}.md              # Interview transcript
├── prd/
│   ├── prd.json                         # PRD database (updated)
│   ├── logs/
│   │   └── PRD-{timestamp}.md           # PRD log file
│   └── runs/
│       └── PRD-{timestamp}/
│           ├── PRD-{timestamp}.json    # PRD data
│           ├── PRD-{timestamp}-run.ps1 # PowerShell script
│           ├── PRD-{timestamp}-run.sh  # Bash script
│           ├── PRD-{timestamp}-prompt.md # OpenCode prompt
│           ├── PRD-{timestamp}-config.json # Config
│           ├── PRD-{timestamp}-test.ps1  # PowerShell test
│           └── PRD-{timestamp}-test.sh   # Bash test
```

## Support

For detailed instructions on each command, refer to the individual command files in `run/commands/`.
