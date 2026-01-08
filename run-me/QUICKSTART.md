# Ralph Quick Start Guide

Step-by-step instructions to get started with Ralph.

| Step | Description | What It Does | Why It's Needed |
|------|-------------|--------------|-----------------|
| 1 | Feed `RUN-ME.md` to OpenCode | Starts interactive interview to gather requirements | Captures all necessary details for the work item |
| 2 | Answer interview questions | Provides title, description, acceptance criteria, priority, dependencies, technologies | Ensures complete understanding of the work scope |
| 3 | Review and approve recap | Shows summary of work before proceeding | Allows verification and prevents misunderstandings |
| 4 | Wait for PRD creation | Generates interview transcript, appends to PRD database, creates run folder | Stores work in structured format for execution |
| 5 | Navigate to run folder | `cd prd\runs\<prd-id>` | Accesses generated scripts for this specific work |
| 6 | Execute run script | `.\<prd-id>-run.ps1` | Runs the AI-powered development loop with automated E2E testing |
| 7 | Monitor progress | `Get-Content prd\logs\<prd-id>.md` | Tracks loop iterations, test results, fixes, and status |
| 8 | Review test reports | View automated E2E test results in `tests\<prd-id>\` | Verifies all acceptance criteria are met with real-world tests |

## Next Steps

- Ensure your application is running (`npm run dev` or equivalent) before executing run script
- Review generated scripts before execution
- Customize Playwright settings in `<prd-id>-config.json` if needed
- View test reports in `tests\<prd-id>\TEST-REPORT.md` for detailed results
- Run multiple PRDs by repeating steps 1-7
- All documentation available in `/docs/` folder (see `e2e-testing-integration.md` for testing details)

## Need Help?

- See `docs/ralph-architecture-lite.md` for system overview
- Check `docs/ralph-operating-manual-lite.md` for detailed usage
- Review `docs/e2e-testing-integration.md` for comprehensive E2E testing guide
- Review `/prd/logs/` for execution history
- Check `/tests/<prd-id>/` for detailed test reports and screenshots