# Commands

Manual commands for the Ralph PRD processing system.

Each command corresponds to a step in the automated process (RUN-ME.md) and can be run independently. Commands (except step 1) will check if previous steps have been completed before proceeding.

## Usage

Run commands from the repository root. Each command is an AI prompt that you can provide to an AI agent.

## Available Commands

1. `01-interview.md` - Conduct interactive interview to gather PRD requirements
2. `02-recap.md` - Recap interview and request approval to create PRD
3. `03-save-interview.md` - Generate IDs and save interview transcript
4. `04-update-database.md` - Append PRD entry to PRD database
5. `05-generate-scripts.md` - Generate PRD-specific run scripts and configuration
6. `06-create-log.md` - Create initial PRD log file
7. `07-final-confirmation.md` - Display final confirmation and next steps

## Running Commands

Each command file contains a complete prompt that can be given to an AI agent. The agent will:
- Check if previous steps are completed (except for step 1)
- Execute the step with proper error handling
- Log all actions and outputs
- Provide clear status updates

## Step Completion Tracking

Steps are considered complete when:
- Step 1: Interview transcript captured in memory/context
- Step 2: User has approved PRD creation (recorded in memory)
- Step 3: Interview file exists in `/interviews/<interview-id>.md`
- Step 4: PRD entry exists in `/prd/prd.json` and `/prd/runs/<prd-id>/<prd-id>.json`
- Step 5: All script files exist in `/prd/runs/<prd-id>/`
- Step 6: Log file exists at `/prd/logs/<prd-id>.md`
- Step 7: Completion message displayed
