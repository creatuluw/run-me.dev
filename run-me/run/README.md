# Run Folder - Template Repository

Contains all template files for generating PRD-specific execution scripts.

## Structure

- **templates/** - PowerShell script, prompt, config, and test templates
- **prompts/** - Type-specific OpenCode prompts (feature, refactor, bugfix)
- **configs/** - Configuration file templates
- **examples/** - Example files and reference implementations

## Usage

AI reads these templates and replaces placeholders (`{{PLACEHOLDER}}`) with actual PRD data to generate files in `/prd/runs/<prd-id>/`.

All generated scripts are based on these templates. Modify templates to customize script generation behavior across all PRDs.