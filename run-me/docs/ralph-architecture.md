# Ralph Architecture - System Design Overview

## Executive Summary

Ralph is an AI-powered development automation system that transforms human requirements into executable code through structured interviews, template-based script generation, and automated execution with comprehensive logging. The system bridges the gap between natural language requirements and production-ready code by leveraging AI agents, template engines, and workflow orchestration.

## System Philosophy

Ralph embodies these core principles:

1. **Interview-Driven Development** - Requirements are gathered through structured interactive interviews, ensuring complete understanding before code generation begins
2. **Template-Based Generation** - All code is generated from vetted templates, ensuring consistency and reliability across all work
3. **Atomic Work Units** - Each PRD (Product Requirements Document) represents one atomic unit of work with clear acceptance criteria
4. **Traceability** - Every piece of work is fully traceable from interview transcript through execution logs to final code
5. **Human-in-the-Loop Approval** - Critical decisions require human approval before proceeding to implementation

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Ralph System                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐      ┌──────────────┐      ┌──────────────┐ │
│  │   RUN-ME.md  │─────►│   AI Agent   │─────►│  Interview   │ │
│  │  (Trigger)   │      │ (Interviewer)│      │  Transcript  │ │
│  └──────────────┘      └──────────────┘      └──────────────┘ │
│         │                     │                      │          │
│         │                     ▼                      │          │
│         │            ┌──────────────┐              │          │
│         │            │   PRD JSON   │◄─────────────┘          │
│         │            │   Database   │                          │
│         │            └──────────────┘                          │
│         │                     │                                  │
│         │                     ▼                                  │
│         │            ┌──────────────┐                          │
│         └───────────►│ Template     │                          │
│                      │ Generator    │                          │
│                      └──────────────┘                          │
│                               │                                  │
│                    ┌──────────┴──────────┐                     │
│                    ▼                     ▼                      │
│           ┌──────────────┐      ┌──────────────┐              │
│           │  PRD Scripts │      │    Log File  │              │
│           │   Generated  │      │   Created    │              │
│           └──────────────┘      └──────────────┘              │
│                    │                     │                      │
│                    ▼                     ▼                      │
│           ┌──────────────┐      ┌──────────────┐              │
│           │   Execution  │─────►│  Progress    │              │
│           │   (PowerShell)│     │  Tracking    │              │
│           └──────────────┘      └──────────────┘              │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## Core Components

### 1. RUN-ME.md (Entry Point)

**Purpose**: Primary trigger file that initiates the Ralph workflow

**Responsibilities**:
- Defines the interview process for the AI agent
- Specifies approval workflow
- Outlines PRD generation steps
- Documents script generation process

**Key Features**:
- Human-readable documentation
- AI-executable instructions
- Structured interview questions
- Template generation guidelines

### 2. AI Agent (Interviewer & Generator)

**Purpose**: Conducts interviews, generates PRDs, and creates execution scripts

**Capabilities**:
- Natural language understanding
- Requirement extraction
- Template processing
- Code generation
- Documentation generation

**Modes of Operation**:
- **Interactive Mode**: Asks questions one-by-one, waits for responses
- **Approval Mode**: Presents recap, waits for human confirmation
- **Generation Mode**: Creates scripts from templates without human intervention

### 3. PRD Database (prd/prd.json)

**Purpose**: Central repository for all work items and their status

**Schema**:
```json
{
  "id": "PRD-YYYYMMDD-HHMMSS",
  "type": "feature|refactor|bugfix",
  "title": "Work Title",
  "description": "Detailed description",
  "acceptanceCriteria": [
    "Testable criterion 1",
    "Testable criterion 2"
  ],
  "priority": 1-5,
  "dependencies": "dependent-PRD-ID or null",
  "technologies": "list of technologies",
  "constraints": "any constraints",
  "notes": "additional notes",
  "passes": false,
  "interviewId": "INT-YYYYMMDD-HHMMSS",
  "createdAt": "ISO timestamp",
  "status": "TODO|IN_PROGRESS|DONE|FAILED"
}
```

**Operations**:
- **Append Only**: New PRDs are always appended, never overwritten
- **Status Updates**: Only status and passes fields are updated after creation
- **Reference Linking**: Each PRD links to its interview transcript
- **Atomic Transactions**: All updates are atomic to prevent corruption

### 4. Template System (/run/)

**Purpose**: Provides the foundation for generating PRD-specific code

**Structure**:
```
/run/
├── templates/          # PowerShell script templates
│   ├── base-run-script.ps1
│   ├── base-test.ps1
│   ├── base-prompt.md
│   └── base-config.json
├── modules/            # PowerShell modules
│   ├── Playwright-Tests.psm1    # E2E testing integration
│   └── README.md                # Module documentation
├── prompts/           # OpenCode prompt templates (future use)
├── configs/           # Configuration file templates (future use)
└── examples/          # Example files and documentation
    ├── example-prd.json
    └── README.md
```

**Template Mechanism**:
1. **Placeholders**: Templates use `{{PLACEHOLDER}}` syntax for variable substitution
2. **Conditional Logic**: Templates support conditional sections based on PRD type
3. **Iteration Support**: Templates can iterate over arrays (acceptance criteria)

### 5. Modules System (/run/modules/)

**Purpose**: Provides reusable PowerShell modules that extend Ralph's functionality

**Structure**:
```
/run/modules/
├── Playwright-Tests.psm1    # E2E testing integration
└── README.md                # Module documentation
```

**Module Loading Mechanism**:
1. **Automatic Import**: Generated run scripts automatically import available modules
2. **Graceful Degradation**: Scripts continue to work if modules are not available
3. **Conditional Execution**: Module features are only used when modules are loaded

**Example Module Import**:
```powershell
# Import Playwright testing module
$modulesPath = Join-Path $BaseDir "run-me.dev\run\modules"
$playwrightModule = Join-Path $modulesPath "Playwright-Tests.psm1"

if (Test-Path $playwrightModule) {
    Import-Module $playwrightModule -Force
    # Module functions are now available
}
```

**Current Modules**:

**Playwright-Tests.psm1** - Comprehensive E2E testing integration:
- `Initialize-PlaywrightTests`: Sets up testing environment
- `New-PlaywrightTest`: Generates tests from acceptance criteria
- `Invoke-PlaywrightTests`: Executes tests and returns results
- `Test-AndDecide`: Determines loop continuation based on results
- `Get-TestFeedback`: Generates detailed failure feedback for AI
- `New-TestReport`: Creates comprehensive test reports

**Module Benefits**:
- **Code Reusability**: Common functionality centralized in modules
- **Maintainability**: Easier to update and fix issues in one place
- **Extensibility**: Easy to add new modules without modifying templates
- **Testing**: Modules can be tested independently
- **Documentation**: Each module has its own documentation



4. **Validation**: Generated scripts are validated before execution

**Template Example**:
```powershell
# {{PRD_ID}} - Run Script
# Generated from template: /tpl/templates/run-script.template.ps1

param(
    [Parameter(Mandatory=$false)]
    [string]$PRDPath = "../../prd.json"
)

# PRD Information
$PRD_ID = "{{PRD_ID}}"
$TITLE = "{{TITLE}}"
$TYPE = "{{TYPE}}"
$PRIORITY = {{PRIORITY}}

# Load PRD
$prd = Get-Content $PRDPath | ConvertFrom-Json
$feature = $prd | Where-Object { $_.id -eq $PRD_ID }

# Implementation logic based on {{TYPE}}
if ($TYPE -eq "feature") {
    # Feature-specific implementation
} elseif ($TYPE -eq "refactor") {
    # Refactor-specific implementation
} elseif ($TYPE -eq "bugfix") {
    # Bugfix-specific implementation
}

# Verify acceptance criteria
{{ACCEPTANCE_CRITERIA_FOREACH}}
# Verify: {{CRITERION}}
# Add test logic here
{{ACCEPTANCE_CRITERIA_END}}
```

### 5. Script Generation Engine

**Purpose**: Transforms PRD data into executable PowerShell scripts

**Process Flow**:
1. **Read PRD**: Extract data from PRD database
2. **Load Templates**: Read all templates from `/run/`
3. **Substitute Placeholders**: Replace template variables with actual PRD data
4. **Generate Files**: Create PRD-specific files in `/prd/runs/<prd-id>/`
5. **Validate**: Ensure generated scripts are syntactically correct
6. **Package**: Bundle scripts with necessary configurations

**Generated Files**:
- `<prd-id>.json` - PRD data file
- `<prd-id>-run.ps1` - Main execution script (PowerShell)
- `<prd-id>-run.sh` - Main execution script (Bash)
- `<prd-id>-prompt.md` - OpenCode prompt for implementation
- `<prd-id>-config.json` - Configuration for this PRD
- `<prd-id>-test.ps1` - Automated test script based on acceptance criteria (PowerShell)
- `<prd-id>-test.sh` - Automated test script based on acceptance criteria (Bash)

### 6. Execution Engine (PowerShell)

**Purpose**: Executes generated scripts and manages work implementation

**Responsibilities**:
- Load PRD and configuration
- Invoke OpenCode with generated prompts
- Run automated tests
- Update PRD status
- Write comprehensive logs
- Handle errors gracefully

**Error Handling**:
- Try-catch blocks around all critical operations
- Detailed error logging to PRD log file
- Automatic rollback on failure
- Status updates even during errors

### 7. Logging System (/prd/logs/)

**Purpose**: Provides complete traceability of all work

**Log Structure**:
```markdown
# PRD Log: <prd-id> - <title>

## Metadata
- **Created**: <ISO timestamp>
- **Interview ID**: <interview-id>
- **Type**: <type>
- **Status**: <current status>
- **Priority**: <priority>

## Timeline
### Created
- **Timestamp**: <ISO timestamp>
- **Event**: PRD created from interview
- **Action**: Scripts generated in `/prd/runs/<prd-id>/`
- **Status**: Ready to execute

### Execution Started
- **Timestamp**: <ISO timestamp>
- **Event**: Execution script started
- **Action**: Running `<prd-id>-run.ps1` or `<prd-id>-run.sh` depending on platform
- **Status**: IN_PROGRESS

### [Additional timeline entries...]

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
[Detailed execution logs]

## Notes
- Important observations
- Decisions made
- Future considerations
```

**Logging Principles**:
- **Append Only**: New entries are always appended
- **Timestamped**: Every entry has precise timestamp
- **Categorized**: Entries are categorized by type (Event, Action, Status)
- **Complete**: All relevant information is captured
- **Searchable**: Log format enables easy searching

### 8. Interview Repository (/interviews/)

**Purpose**: Stores complete interview transcripts for reference and audit

**Interview Format**:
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

[... all Q&A pairs ...]

## Summary

[Full recap of the work]
```

**Value Provided**:
- **Audit Trail**: Complete record of requirement gathering
- **Reference**: Can be consulted during implementation
- **Learning**: Improves future interviews
- **Dispute Resolution**: Clarifies ambiguous requirements

## Data Flow

### Complete Workflow

```
1. USER INITIATES
   ↓
   [Feed RUN-ME.md to OpenCode]

2. AI INTERVIEW
   ↓
   [Ask questions one-by-one]
   [Capture user answers]
   [Build requirement model]

3. RECAP & APPROVAL
   ↓
   [Present work summary]
   [Wait for user confirmation]
   [If approved, continue; if not, stop]

4. PRD CREATION
   ↓
   [Generate unique IDs]
   [Save interview transcript]
   [Append to prd.json]

5. SCRIPT GENERATION
   ↓
   [Read templates from /run/]
   [Substitute placeholders]
   [Generate PRD-specific scripts]
   [Validate generated scripts]

6. LOG INITIALIZATION
   ↓
   [Create log file with metadata]
   [Set initial status to TODO]
   [Record creation event]

7. CONFIRMATION
   ↓
   [Present completion summary]
   [Provide execution instructions]

8. MANUAL EXECUTION (User-initiated)
   ↓
   [Run generated PowerShell script]
   [Implement work]
   [Run tests]
   [Update status]

9. LOGGING & TRACKING
   ↓
   [Update log file with progress]
   [Record achievements and issues]
   [Update PRD status in database]

10. COMPLETION
    ↓
    [Mark PRD as DONE]
    [Finalize log file]
    [Provide results summary]
```

## Key Design Patterns

### 1. Template Method Pattern

**Applied**: Script generation from templates

**Implementation**:
- Base templates define algorithm structure
- Placeholders allow customization
- Generated scripts follow consistent patterns

**Benefits**:
- Consistency across all generated code
- Easy to update patterns by modifying templates
- Reduces errors from manual code generation

### 2. Repository Pattern

**Applied**: PRD database management

**Implementation**:
- Single source of truth for all PRDs
- Atomic operations ensure data integrity
- Append-only design prevents accidental deletion

**Benefits**:
- Centralized PRD management
- Full history maintained
- Easy to query and analyze

### 3. Observer Pattern

**Applied**: Logging system

**Implementation**:
- All system components log events
- Log file acts as central observer
- Timeline maintains chronological order

**Benefits**:
- Complete traceability
- Easy debugging
- Audit capability

### 4. Builder Pattern

**Applied**: Interview process

**Implementation**:
- Step-by-step question building
- Progressive information gathering
- Final recap for approval

**Benefits**:
- Systematic requirement collection
- User has control over process
- Clear approval point before code generation

### 5. Strategy Pattern

**Applied**: Type-specific execution

**Implementation**:
- Different strategies for feature/refactor/bugfix
- Template selection based on type
- Execution logic adapts to PRD type

**Benefits**:
- Flexible handling of different work types
- Easy to add new types
- Clean separation of concerns

## Integration Points

### External Systems

**OpenCode AI**:
- Used for code implementation
- Prompt-based interface
- Integrated through generated prompts

**PowerShell**:
- Execution environment
- Script host
- Provides error handling and logging

**Git** (Optional):
- Version control integration
- Automatic commits
- History tracking

### Internal Integration

**PRD Database ↔ Log Files**:
- PRD ID links log files to database entries
- Status changes synchronized

**Interviews ↔ PRDs**:
- Interview ID stored in PRD
- Complete traceability from interview to implementation

**Templates ↔ Generated Scripts**:
- Templates serve as source
- Generated scripts track template origin

## Scalability Considerations

### Horizontal Scaling

**Multiple PRDs in Parallel**:
- Each PRD has its own run folder
- Independent execution scripts
- Separate log files
- No shared state between PRDs

### Vertical Scaling

**Large PRDs**:
- Break down into smaller PRDs
- Use dependencies field
- Execute sequentially based on dependencies

### Performance Optimization

**Template Caching**:
- Templates loaded once and cached
- Reduces I/O operations
- Faster script generation

**Incremental Logging**:
- Logs appended incrementally
- No need to reload entire log
- Faster progress tracking

## Security Considerations

### Input Validation

**Interview Answers**:
- Validate user inputs
- Sanitize before storage
- Prevent injection attacks

### Execution Safety

**Generated Scripts**:
- Validate syntax before execution
- Run in restricted environment
- Limit system access

### Data Protection

**PRD Database**:
- Atomic operations prevent corruption
- Append-only prevents accidental deletion
- Backup recommendations for production use

## Extensibility

### Adding New PRD Types

1. **Define Type**: Add to `type` field options
2. **Create Templates**: Add type-specific templates in `/tpl/templates/`
3. **Update Generator**: Add logic to handle new type
4. **Create Prompts**: Add OpenCode prompts for new type

### Custom Templates

**Adding Custom Templates**:
1. Place in `/tpl/templates/`
2. Use placeholder syntax
3. Add reference in generation logic
4. Test generation process

### Custom Log Formats

**Extending Logs**:
1. Define new log sections
2. Update log file creation logic
3. Ensure backward compatibility
4. Update documentation

## Monitoring and Observability

### Metrics to Track

**PRD Level**:
- Time from creation to completion
- Number of errors encountered
- Test pass rate
- Code quality metrics

**System Level**:
- Number of active PRDs
- Template usage statistics
- Execution success rate
- Average completion time

### Health Checks

**System Health**:
- PRD database integrity
- Template file availability
- Log file accessibility
- Disk space monitoring

## Best Practices

### For Users

1. **Start Small**: Begin with simple PRDs to understand the system
2. **Review Before Execute**: Always review generated scripts before running
3. **Monitor Progress**: Check log files regularly during execution
4. **Keep Interviews Clear**: Provide detailed, unambiguous answers
5. **Use Dependencies**: When appropriate, use dependency field for complex work

### For Developers

1. **Maintain Templates**: Keep templates up-to-date with best practices
2. **Validate Generated Code**: Ensure generated scripts are safe and correct
3. **Document Changes**: Update documentation when modifying system
4. **Test Thoroughly**: Test all changes before deployment
5. **Handle Errors Gracefully**: Ensure errors don't corrupt system state

## Conclusion

Ralph architecture is designed to provide a robust, scalable, and maintainable system for AI-powered development automation. By combining interview-driven requirements gathering, template-based code generation, and comprehensive logging, Ralph transforms the development process from ad-hoc coding to systematic, traceable production of working software.

The architecture's strength lies in its simplicity, extensibility, and focus on the human-AI collaboration model. Every component serves a clear purpose, every interaction is logged, and every piece of work is fully traceable from initial interview through final implementation.

This architecture enables teams to scale development efforts while maintaining quality, traceability, and control over the development process.