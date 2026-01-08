# Ralph Folder Structure - Complete Guide

## Overview

Ralph is organized into a modular, hierarchical structure designed for clarity, maintainability, and scalability. Each folder has a specific purpose and contains related files that work together to enable the AI-powered development workflow.

```
ralph-test/dev/
├── RUN-ME.md                 # Entry point - triggers interview process
├── README.md                   # Root operation guide (≤200 words)
├── quickstart.md                # Quick reference table format
│
├── prd/                        # PRD management and execution
│   ├── prd.json              # Central PRD database
│   ├── prd.json.template     # PRD structure template
│   ├── README.md              # Folder guide (≤100 words)
│   ├── runs/                 # Generated scripts per PRD
│   │   └── <prd-id>/       # PRD-specific execution folder
│   │       ├── <prd-id>.json
│   │       ├── <prd-id>-run.ps1
│   │       ├── <prd-id>-run.sh
│   │       ├── <prd-id>-prompt.md
│   │       ├── <prd-id>-config.json
│   │       ├── <prd-id>-test.ps1
│   │       └── <prd-id>-test.sh
│   └── logs/                 # Execution logs
│       └── <prd-id>.md     # Per-PRD execution logs
│
├── interviews/                  # Interview transcripts
│   └── <interview-id>.md    # Complete Q&A transcripts
│
├── docs/                       # Comprehensive documentation
│   ├── ralph-architecture.md         # System design overview
│   ├── ralph-architecture-lite.md    # Shorthand version (≤100 words)
│   ├── ralph-operating-manual.md     # Complete usage guide
│   ├── ralph-operating-manual-lite.md  # Shorthand version (≤100 words)
│   ├── prd-creation-guide.md          # PRD writing best practices
│   ├── prd-creation-guide-lite.md     # Shorthand version (≤100 words)
│   ├── troubleshooting-guide.md          # Problem solving
│   ├── troubleshooting-guide-lite.md     # Shorthand version (≤100 words)
│   └── folder-structure.md            # This file
│
└── run/                        # Template system and modules
    ├── modules/              # Reusable PowerShell modules
    │   ├── Playwright-Tests.psm1    # E2E testing integration
    │   └── README.md                # Module documentation
    ├── templates/            # Base templates for generation
    │   ├── base-run-script.ps1
    │   ├── base-run-script.sh
    │   ├── base-prompt.md
    │   ├── base-test.ps1
    │   ├── base-test.sh
    │   └── base-config.json
    ├── prompts/              # Type-specific prompts (future use)
    ├── configs/              # Configuration templates (future use)
    ├── examples/             # Example files and documentation
    │   ├── example-prd.json
    │   └── README.md
    └── README.md            # Template system guide (≤100 words)
```

## Root Level Files

### RUN-ME.md

**Purpose**: Main entry point that triggers the complete Ralph workflow.

**When to Use**: Whenever you want to create a new PRD or start new work.

**What It Contains**:
- User-facing introduction to Ralph
- Instructions for AI agent conducting interview
- 9-step interview process (questions and expected answers)
- PRD generation workflow (7 detailed steps)
- Template generation instructions
- File creation and naming conventions

**Who Uses It**: 
- Users feed this to OpenCode to start interview
- AI agent follows instructions to conduct interview and generate files

**Key Features**:
- Self-documenting (contains both user instructions and AI instructions)
- Defines exact workflow to follow
- Specifies file naming conventions
- Links to all relevant documentation

### README.md

**Purpose**: Quick reference for operating Ralph at root level.

**Constraint**: Maximum 200 words.

**What It Contains**:
- Brief description of Ralph
- High-level workflow steps
- Quick commands for common operations
- Links to detailed documentation

**When to Read**: 
- First time using Ralph
- Quick reminder of basic workflow
- Sharing Ralph with team members

### quickstart.md

**Purpose**: Step-by-step quick reference in table format.

**Format**: Table with columns:
- Step number
- Description
- What it does
- Why it's needed

**When to Read**:
- Need quick command reference
- Step-by-step walkthrough
- Troubleshooting workflow issues

---

## prd/ Folder

### Purpose

Central repository for all Product Requirements Documents (PRDs) and their execution artifacts.

### prd.json

**Purpose**: Central database storing all work items.

**Format**: JSON array of PRD objects.

**Key Characteristics**:
- **Append-only**: New PRDs are always appended, never overwritten
- **Immutable IDs**: Once created, PRD IDs never change
- **Status Tracking**: Tracks TODO → IN_PROGRESS → DONE → FAILED
- **Interview Links**: Each PRD references its interview transcript
- **Audit Trail**: Creation timestamps, status changes, completion tracking

**Schema**:
```json
{
  "id": "PRD-YYYYMMDD-HHMMSS",
  "type": "New Feature|Refactor|Bugfix",
  "title": "Descriptive title",
  "description": "Detailed explanation",
  "acceptanceCriteria": ["Criterion 1", "Criterion 2"],
  "priority": 1-5,
  "dependencies": "PRD-ID or null",
  "technologies": "List of technologies",
  "constraints": "Requirements or null",
  "notes": "Additional info or null",
  "passes": false,
  "interviewId": "INT-YYYYMMDD-HHMMSS",
  "createdAt": "ISO timestamp",
  "status": "TODO|IN_PROGRESS|DONE|FAILED"
}
```

**Operations**:
- **Read**: By AI during script generation and execution
- **Append**: When new PRDs created from interviews
- **Update**: When status changes (TODO → IN_PROGRESS → DONE)
- **Query**: For finding specific PRDs, filtering by status/type/priority

### prd.json.template

**Purpose**: Reference showing correct PRD structure and format.

**When to Use**:
- Understanding required PRD fields
- Creating example PRDs
- Validating PRD JSON structure
- Learning PRD schema

**Difference from prd.json**:
- This is a template/example
- prd.json contains actual PRD data
- Template has example values, prd.json has real values

### prd/README.md

**Purpose**: Quick guide to PRD folder structure.

**Constraint**: Maximum 100 words.

**What It Contains**:
- Folder structure overview
- Key files and their purposes
- Usage instructions

### prd/runs/ Folder

**Purpose**: Stores PRD-specific generated scripts and execution files.

**Structure**: Each PRD gets its own folder named by PRD ID.

**Naming Convention**: `runs/<prd-id>/`

**Contents per PRD**:

#### <prd-id>-run.ps1

**Purpose**: Main execution script for a specific PRD.

**What It Does**:
1. Loads PRD from database
2. Displays PRD information and acceptance criteria
3. Loads configuration
4. Constructs OpenCode prompt
5. Executes OpenCode with timeout
6. Runs acceptance criteria tests
7. Updates PRD status
8. Creates Git commit (if configured)
9. Provides execution summary

**Generated From**: `/tpl/templates/base-run-script.ps1`

**Placeholders Replaced**:
- `{{PRD_ID}}` → Actual PRD ID
- `{{TITLE}}` → Actual title
- `{{TYPE}}` → PRD type
- `{{PRIORITY}}` → Priority number
- `{{INTERVIEW_ID}}` → Interview reference
- `{{DESCRIPTION}}` → Detailed description
- `{{ACCEPTANCE_CRITERIA}}` → Formatted criteria list
- `{{TECHNOLOGIES}}` → Technology list
- `{{DEPENDENCIES}}` → Dependencies
- `{{CONSTRAINTS}}` → Constraints
- `{{NOTES}}` → Additional notes

**When to Run**:
- After PRD is created
- When ready to implement the work
- To re-execute PRD if needed

**Execution**:

**PowerShell**:
```powershell
cd prd\runs\PRD-20250107-123456
.\PRD-20250107-123456-run.ps1
```

**Bash**:
```bash
cd prd/runs/PRD-20250107-123456
./PRD-20250107-123456-run.sh
```

#### <prd-id>-run.sh

**Purpose**: Main execution script (Bash version) for a specific PRD.

**What It Does**: Same functionality as `<prd-id>-run.ps1` but implemented in Bash for Unix/Linux/macOS systems.

**Generated From**: `/tpl/templates/base-run-script.sh`

**Placeholders Replaced**: Same as `<prd-id>-run.ps1`

**When to Run**:
- On Unix/Linux/macOS systems
- After PRD is created
- When ready to implement the work
- To re-execute PRD if needed

**Execution**:
```bash
cd prd/runs/PRD-20250107-123456
./PRD-20250107-123456-run.sh
```

#### <prd-id>-prompt.md

**Purpose**: OpenCode prompt tailored to this specific PRD.

**Generated From**: `/tpl/templates/base-prompt.md`

**What It Contains**:
- PRD information (ID, title, type, priority)
- Detailed description
- All acceptance criteria
- Technologies involved
- Dependencies
- Constraints
- Additional notes
- Implementation instructions
- Testing requirements
- Workflow guidance

**Usage**:
- Loaded by run script
- Fed to OpenCode AI
- Provides context for implementation

#### <prd-id>-config.json

**Purpose**: Configuration specific to this PRD's execution.

**Generated From**: `/tpl/templates/base-config.json`

**What It Contains**:
- PRD ID and metadata
- Execution settings (timeout, retries)
- OpenCode configuration (model, temperature)
- Testing configuration (framework, coverage threshold)
- Logging configuration (level, format)
- Git configuration (auto-commit, commit message format)
- Environment settings (name, variables)
- Dependency checking settings
- Validation settings (syntax, style, security)

**Purpose**:
- Allows PRD-specific configuration without modifying global settings
- Enables fine-tuning for different PRD types
- Provides audit trail of execution parameters

#### <prd-id>-test.ps1

**Purpose**: Automated test script to verify acceptance criteria.

**Generated From**: `/tpl/templates/base-test.ps1`

**What It Does**:
1. Loads PRD from database
2. Displays acceptance criteria to be tested
3. Runs automated tests for each criterion
4. Reports test results (pass/fail)
5. Provides summary

**Note**: This is a template that AI would customize based on actual acceptance criteria. Real test logic depends on the specific work being done.

#### <prd-id>.json

**Purpose**: Individual PRD data file containing all PRD information.

**What It Contains**: Same data that was appended to `/prd/prd.json` for this PRD:
- `id` - PRD ID
- `type` - Work type (New Feature, Refactor, Bugfix, Other)
- `title` - Short descriptive title
- `description` - Detailed description
- `acceptanceCriteria` - Array of acceptance criteria
- `priority` - Priority level (1-5)
- `dependencies` - Dependencies or null
- `technologies` - Technologies involved or null
- `constraints` - Constraints or null
- `notes` - Additional notes or null
- `passes` - Boolean indicating if PRD passes tests
- `interviewId` - Reference interview ID
- `createdAt` - ISO timestamp of creation
- `status` - Current status (TODO, IN_PROGRESS, DONE, FAILED)

**Usage**:
- Reference for this specific PRD
- Individual PRD tracking
- Backup of PRD data
- Easy access without parsing full prd.json

#### <prd-id>-test.sh

**Purpose**: Automated test script (Bash version) to verify acceptance criteria.

**Generated From**: `/tpl/templates/base-test.sh`

**What It Does**: Same functionality as `<prd-id>-test.ps1` but implemented in Bash for Unix/Linux/macOS systems.

**When to Run**:
- On Unix/Linux/macOS systems
- After implementation is complete
- To verify acceptance criteria are met
- Before marking PRD as complete

**Execution**:
```bash
cd prd/runs/PRD-20250107-123456
./PRD-20250107-123456-test.sh
```

**Note**: This is a template that AI would customize based on actual acceptance criteria. Real test logic depends on the specific work being done.

### prd/logs/ Folder

**Purpose**: Stores execution logs for each PRD with timeline, achievements, and issues.

**Naming Convention**: `logs/<prd-id>.md`

**Structure per Log File**:
```markdown
# PRD Log: <prd-id> - <title>

## Metadata
- Created: <timestamp>
- Interview ID: <interview-id>
- Type: <type>
- Status: <current_status>
- Priority: <priority>

## Timeline
### <event_name>
- Timestamp: <timestamp>
- Event: <description>
- Status: <status>
- Details: <additional_info>

## Achievements
- List of completed milestones
- Tests passed
- Code generated
- Integration points established

## Issues
- Errors encountered
- Failures and resolutions
- Workarounds applied

## Status Changes
- TODO: <timestamp> - PRD created
- IN_PROGRESS: <timestamp> - Execution started
- DONE: <timestamp> - All acceptance criteria met

## Execution History
- Detailed execution logs
- OpenCode output
- Test results

## Notes
- Important observations
- Decisions made
- Future considerations
```

**When Updated**:
- PRD created (initial metadata)
- Execution started (status change)
- Milestones completed (achievements)
- Errors encountered (issues)
- Status changes (tracking)
- Execution completed (summary)

**Purpose**:
- Complete traceability of PRD execution
- Debugging and troubleshooting support
- Audit trail of work
- Knowledge base for future reference

---

## interviews/ Folder

### Purpose

Stores complete interview transcripts for traceability and reference.

### Naming Convention

`<interview-id>.md` where ID is `INT-{YYYYMMDD-HHMMSS}`

### What Each File Contains

```markdown
# Interview: <interview-id>

**Date**: <ISO timestamp>
**PRD ID**: <prd-id>
**Type**: <type>

## Transcript

**Q1: What type of work is this?**
A: [Answer]

**Q2: What is a short, descriptive title?**
A: [Answer]

[... all 9 Q&A pairs ...]

## Summary

[Complete recap of work]
```

### Purpose of Interview Transcripts

1. **Traceability**: Links interview to PRD and implementation
2. **Audit Trail**: Complete record of requirements gathering
3. **Reference**: Can be consulted during implementation
4. **Learning**: Improves future interviews by showing what worked
5. **Dispute Resolution**: Clarifies ambiguous requirements
6. **Knowledge Base**: Captures context and decisions

### When to Read

- During implementation to clarify requirements
- When debugging implementation issues
- When creating similar PRDs
- During team reviews
- For retrospective analysis

---

## docs/ Folder

### Purpose

Comprehensive documentation for Ralph system covering architecture, usage, PRD creation, and troubleshooting.

### Documentation Philosophy

- **Full Versions**: Detailed, comprehensive guides for deep understanding
- **Lite Versions**: Concise summaries (≤100 words) for quick reference
- **Topic-Based**: Each document covers specific aspect of system
- **Progressive**: Start with lite, read full for details

### Document Types

#### Architecture Documents

**ralph-architecture.md**: Complete system design
- High-level architecture overview
- Component descriptions
- Data flow diagrams
- Design patterns
- Technical decisions
- Integration points

**ralph-architecture-lite.md**: Quick overview (≤100 words)
- System overview
- Core components
- Data flow summary

#### Operating Manual Documents

**ralph-operating-manual.md**: Complete usage guide
- Getting started
- PRD creation process
- Executing PRDs
- Monitoring progress
- Managing multiple PRDs
- Advanced usage
- Best practices

**ralph-operating-manual-lite.md**: Quick reference (≤100 words)
- Quick start steps
- Key commands
- Common operations

#### PRD Creation Guide Documents

**prd-creation-guide.md**: Comprehensive PRD writing guide
- PRD structure explained
- Field-by-field explanation
- Writing effective PRDs
- Acceptance criteria best practices
- Examples (feature, refactor, bugfix)
- Common mistakes
- Best practices

**prd-creation-guide-lite.md**: Quick reference (≤100 words)
- Quick process
- Key tips
- Example criteria

#### Troubleshooting Guide Documents

**troubleshooting-guide.md**: Complete problem-solving guide
- Common issues and solutions
- Errors and resolutions
- Debugging techniques
- Recovery procedures
- Preventive measures

**troubleshooting-guide-lite.md**: Quick fixes (≤100 words)
- Common issues
- Quick solutions
- Key commands

### When to Read Documentation

**Learning Ralph**:
1. Start with lite versions for quick understanding
2. Read full versions when you need depth
3. Reference examples for practical guidance

**Creating PRDs**:
1. Read `prd-creation-guide-lite.md` for quick process
2. Study `prd-creation-guide.md` for best practices
3. Reference examples for format and quality

**Operating Ralph**:
1. Start with `ralph-operating-manual-lite.md` for quick start
2. Use `ralph-operating-manual.md` for detailed workflows
3. Reference `troubleshooting-guide-lite.md` for quick fixes

**Troubleshooting**:
1. Check `troubleshooting-guide-lite.md` for quick solutions
2. Read `troubleshooting-guide.md` for complex issues
3. Review architecture docs to understand system

---

## run/ Folder

### modules/

**Purpose**: Contains reusable PowerShell modules that extend Ralph's functionality.

**Contents**:
- **Playwright-Tests.psm1**: Comprehensive E2E testing integration with Playwright MCP
  - Automated test generation from acceptance criteria
  - Test execution and result parsing
  - Development loop with automatic retries
  - Detailed feedback generation for AI-driven fixes
  - Comprehensive test reporting (HTML, JSON, Markdown)
  - Screenshot and video capture on failures
- **README.md**: Module documentation and usage examples

**When to Use**:
- When generated run scripts need E2E testing capabilities
- When implementing automated testing workflows
- When integrating Playwright with development loops

**Key Features**:
- **Test Generation**: Automatically creates Playwright tests from acceptance criteria
- **Smart Execution**: Runs tests with configurable retries and timeouts
- **Result Analysis**: Parses test results and generates detailed feedback
- **Decision Logic**: Determines whether to continue, retry, or exit based on results
- **Reporting**: Creates comprehensive test reports in multiple formats

**Module Functions**:
- `Initialize-PlaywrightTests`: Sets up testing environment for a PRD
- `New-PlaywrightTest`: Generates Playwright test code from acceptance criteria
- `Invoke-PlaywrightTests`: Executes tests and captures results
- `Test-AndDecide`: Runs tests and determines loop continuation
- `Get-TestFeedback`: Generates detailed failure feedback for AI
- `New-TestReport`: Creates comprehensive test reports
- `New-TestPlan`: Generates test plan from acceptance criteria

**Documentation**: See [Ralph Modules](../run/modules/README.md) for complete usage guide


### Purpose

Template repository containing all base templates used to generate PRD-specific execution scripts.

### Philosophy

**Template-Based Generation**: All generated scripts are created from these base templates by replacing placeholders with actual PRD data.

**Why This Approach**:
1. **Consistency**: All PRD scripts follow same patterns
2. **Maintainability**: Update once template, affects all PRDs
3. **Customization**: Easy to adapt for specific needs
4. **Quality**: Vetted templates ensure reliable generation
5. **Flexibility**: Placeholders allow PRD-specific customization

### templates/ Subfolder

**Purpose**: Contains base templates for all generated files.

#### base-run-script.ps1

**Purpose**: Main execution script template.

**What It Does** (when generated):
1. Loads PRD from database
2. Displays PRD information
3. Updates status to IN_PROGRESS
4. Loads configuration
5. Constructs OpenCode prompt
6. Executes OpenCode with timeout
7. Runs tests
8. Updates PRD status (DONE/FAILED)
9. Creates Git commit
10. Provides summary

**Placeholders**:
- `{{PRD_ID}}` - PRD identifier
- `{{TITLE}}` - PRD title
- `{{TYPE}}` - Work type
- `{{PRIORITY}}` - Priority level
- `{{INTERVIEW_ID}}` - Interview reference
- `{{TIMESTAMP}}` - Creation timestamp
- `{{DESCRIPTION}}` - Detailed description
- `{{ACCEPTANCE_CRITERIA}}` - Testable criteria
- `{{ACCEPTANCE_CRITERIA_FOREACH}}` - For iteration
- `{{ACCEPTANCE_CRITERIA_END}}` - End iteration
- `{{TECHNOLOGIES}}` - Technology stack
- `{{DEPENDENCIES}}` - Dependencies
- `{{CONSTRAINTS}}` - Constraints
- `{{NOTES}}` - Additional notes

#### base-prompt.md

**Purpose**: OpenCode prompt template for AI implementation.

**What It Contains** (when generated):
- PRD information
- Complete description
- All acceptance criteria
- Technologies and constraints
- Implementation instructions
- Testing requirements
- Workflow guidance
- Quality standards

**Key Sections**:
- PRD Overview
- Description
- Acceptance Criteria (TEST THESE EXACTLY)
- Important Instructions
- Workflow
- Testing Checklist
- Final Deliverables

**Approach**: Provides both context and explicit instructions to AI.

#### base-test.ps1

**Purpose**: Acceptance criteria test script template.

**What It Does** (when generated):
1. Loads PRD from database
2. Displays acceptance criteria
3. Tests each criterion
4. Reports results
5. Provides summary

**Note**: Actual test logic depends on PRD type and acceptance criteria. This is a template framework.

#### base-config.json

**Purpose**: Configuration file template.

**What It Contains** (when generated):
- PRD metadata (ID, title, type, priority)
- Execution settings (timeout, retries, verbose)
- OpenCode settings (model, temperature, tokens)
- Testing settings (framework, coverage)
- Logging settings (level, format)
- Git settings (enabled, auto-commit, commit format)
- Environment settings (name, variables, secrets)
- Dependency settings (check, fail-on-missing)
- Validation settings (syntax, style, security)

**Purpose**: Allows per-PRD configuration without modifying global templates.

### prompts/ Subfolder

**Purpose**: Type-specific OpenCode prompt templates (future expansion).

**Current State**: Empty (placeholder)

**Future Use Cases**:
1. **Different AI Models**: Different prompts optimized for different models
2. **Type-Specific Prompts**:
   - `feature-prompt.md` - Optimized for new features
   - `refactor-prompt.md` - Optimized for refactoring
   - `bugfix-prompt.md` - Optimized for bug fixes
3. **Complexity Levels**: Different prompts for simple vs. complex PRDs
4. **Team Preferences**: Custom prompt structures for team workflows

### configs/ Subfolder

**Purpose**: Configuration file templates (future expansion).

**Current State**: Empty (placeholder)

**Future Use Cases**:
1. **Environment Configs**:
   - `dev.config.json` - Development environment
   - `staging.config.json` - Staging environment
   - `prod.config.json` - Production environment
2. **Type Configs**:
   - `feature.config.json` - Feature-specific settings
   - `refactor.config.json` - Refactor-specific settings
3. **Team Configs**:
   - `team-a.config.json` - Team A preferences
   - `team-b.config.json` - Team B preferences
4. **Technology Configs**:
   - `javascript.config.json` - JavaScript projects
   - `python.config.json` - Python projects

### examples/ Subfolder

**Purpose**: Example files demonstrating Ralph system structure and usage.

#### example-prd.json

**Purpose**: Complete example of a well-structured PRD.

**What It Demonstrates**:
- Complete JSON structure
- All required fields with proper format
- Well-written acceptance criteria
- Proper priority assignment
- Appropriate use of optional fields (dependencies, constraints)
- Example of New Feature PRD

**Why Included**:
- **Reference**: Shows correct format for new users
- **Learning**: Demonstrates best practices
- **Validation**: Can be used to validate PRD structure
- **Starting Point**: Copy and modify for first PRD

#### README.md (in examples/)

**Purpose**: Guide to using example files.

**What It Contains**:
- Purpose of examples folder
- Description of each example file
- How to use examples as learning resources
- How to use examples as templates
- Best practices for using examples

### run/README.md

**Purpose**: Quick guide to template system (≤100 words).

**What It Contains**:
- Template system overview
- Folder structure (templates/, prompts/, configs/, examples/)
- Placeholder syntax explanation
- How AI uses templates

**Constraint**: Maximum 100 words for quick reference.

---

## Folder Interactions

### How Folders Work Together

```
User Action: Feed RUN-ME.md to OpenCode
         ↓
Interview Process: Ask 9 questions
         ↓
Save Interview: /interviews/<interview-id>.md
         ↓
Create PRD: Append to /prd/prd.json
         ↓
Generate Scripts: From /tpl/templates/ → /prd/runs/<prd-id>/
         ↓
Create Log: Initialize /prd/logs/<prd-id>.md
         ↓
Execute PRD: Run /prd/runs/<prd-id>/<prd-id>-run.ps1
         ↓
Update Log: Append to /prd/logs/<prd-id>.md
         ↓
Update Status: Update /prd/prd.json (status: DONE)
         ↓
Complete: PRD done, ready for next
```

### Data Flow

1. **Interview → PRD**: Interview transcript captures requirements → PRD stored in database
2. **PRD → Scripts**: PRD data from database → Templates with placeholders replaced → Generated scripts
3. **Scripts → Execution**: Run scripts execute OpenCode → Implementation generated
4. **Execution → Logs**: Results captured → Log file updated with timeline
5. **Logs → Status**: Execution success/failure → PRD status updated
6. **All → Documentation**: All processes documented → Docs folder for reference

### Cross-References

- **Interview → PRD**: `interviewId` field links them
- **PRD → Scripts**: PRD ID used in folder naming and file naming
- **Scripts → Logs**: Log file named by PRD ID
- **PRD → Logs**: Log file references PRD ID and interview ID
- **Docs → All**: Documentation references all folder structures and files

---

## Future Expansion Possibilities

### Potential New Folders

#### metrics/ Folder

**Purpose**: Track Ralph usage and effectiveness metrics.

**Could Contain**:
- PRD creation rates
- Execution success rates
- Average execution times
- Common issues and resolutions
- Performance trends

**Use Cases**:
- Team performance tracking
- Process improvement identification
- Resource planning
- ROI calculation

#### templates/ Team-Specific Subfolders

**Purpose**: Custom template sets for different teams or use cases.

**Could Contain**:
- `frontend-templates/` - Frontend-specific templates
- `backend-templates/` - Backend-specific templates
- `mobile-templates/` - Mobile development templates
- `devops-templates/` - DevOps and infrastructure templates

#### workflows/ Folder

**Purpose**: Predefined workflows for common scenarios.

**Could Contain**:
- `feature-development.md` - Step-by-step feature development
- `bug-triage.md` - Bug reporting and triaging workflow
- `deployment.md` - Deployment checklist and process

### Potential New Files

#### .env Configuration

**Purpose**: Environment variables for Ralph execution.

**Could Contain**:
- OpenCode API keys
- Database connection strings
- Email service credentials
- Repository paths

#### docker-compose.yml

**Purpose**: Containerized Ralph environment for easy setup.

**Use Cases**:
- Consistent development environments
- Easy team onboarding
- Isolated execution environments

#### ralph-cli.ps1

**Purpose**: Command-line interface for common Ralph operations.

**Could Support**:
- `ralph-cli create` - Quick PRD creation wizard
- `ralph-cli list` - List all PRDs
- `ralph-cli execute <id>` - Execute specific PRD
- `ralph-cli status <id>` - Check PRD status
- `ralph-cli logs <id>` - View PRD logs

---

## Maintenance Guidelines

### Regular Maintenance

**Weekly**:
- Review `/prd/logs/` for old logs, consider archiving
- Check `/prd/runs/` for old run folders, clean up if needed
- Review `/interviews/` for very old transcripts, archive

**Monthly**:
- Review `/tpl/templates/` for updates and improvements
- Check documentation for accuracy and completeness
- Review example files for relevance
- Update templates based on learnings

**Quarterly**:
- Review entire `/prd/` folder for cleanup
- Archive old completed PRDs
- Review and optimize template performance
- Update documentation based on user feedback

### Backup Strategy

**Critical Files to Backup**:
- `/prd/prd.json` - Central PRD database
- `/interviews/` - Interview transcripts
- `/prd/logs/` - Execution logs
- `/tpl/templates/` - Template definitions

**Backup Frequency**:
- Daily: Automated backup of prd.json
- Weekly: Full folder backup
- Monthly: Off-site backup

**Restore Process**:
1. Stop any active executions
2. Restore critical files from backup
3. Validate restored data (JSON integrity, file counts)
4. Resume operations

---

## Security Considerations

### File Permissions

**Sensitive Files**:
- `/prd/prd.json` - Contains all work items and potentially sensitive info
- `/prd/runs/<prd-id>/` - May contain code with sensitive logic
- `/run/configs/` - May contain configuration with credentials

**Recommendations**:
- Set appropriate file permissions
- Consider encryption for sensitive data
- Use environment variables for credentials
- Regularly review access logs

### Data Privacy

**Interview Transcripts**:
- May contain business requirements
- May reference proprietary information
- Should be treated as confidential

**PRD Database**:
- Contains all planned work
- May reveal strategy and priorities
- Should be protected and backed up

### Execution Environment

**Recommendations**:
- Run scripts in isolated environment when possible
- Use least privilege principle
- Review generated code for security issues
- Validate inputs before execution

---

## Summary

Ralph's folder structure is designed for:

✅ **Clarity**: Each folder has clear, specific purpose
✅ **Modularity**: Components are loosely coupled
✅ **Scalability**: Easy to add new features and folders
✅ **Maintainability**: Logical organization makes updates easy
✅ **Traceability**: Complete links between all components
✅ **Flexibility**: Template system allows customization
✅ **Documentation**: Comprehensive docs for all components

**Key Principles**:
1. One source of truth (prd.json)
2. Everything is traceable (interview → PRD → scripts → logs)
3. Templates drive consistency (run/templates/)
4. Documentation supports learning (docs/)
5. Examples guide usage (run/examples/)

This structure enables Ralph to scale from individual use to team-wide adoption while maintaining quality and traceability throughout the entire development workflow.