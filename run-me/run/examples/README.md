# Examples Folder

This folder contains example files and templates that demonstrate how Ralph's template system works.

## Purpose

The `/tpl/examples/` folder serves as:
- **Reference** - Examples of working configurations
- **Learning** - Sample files to understand template structure
- **Starting Point** - Base templates for custom PRD types
- **Documentation** - Examples of different use cases

## Files in This Folder

### Example PRD Files

- **example-prd.json** - Complete example of a well-structured PRD
- **example-bugfix-prd.json** - Example bugfix PRD
- **example-refactor-prd.json** - Example refactor PRD

### Example Interview Files

- **example-interview.md** - Sample interview transcript showing proper format
- **example-interview-complex.md** - Interview with complex dependencies

### Example Generated Files

- **example-generated-run.ps1** - Example of generated run script
- **example-generated-prompt.md** - Example of generated OpenCode prompt
- **example-generated-config.json** - Example of generated configuration
- **example-generated-test.ps1** - Example of generated test script

## How to Use Examples

### As Learning Resources

1. **Review examples** before creating your first PRD
2. **Study structure** to understand expected format
3. **Copy patterns** that match your use case
4. **Adapt examples** to your specific needs

### As Templates

1. **Copy example file** to `/tpl/templates/` with new name
2. **Customize** for your specific PRD types or workflows
3. **Reference** in RUN-ME.md if you want AI to use new templates

### For Validation

1. **Compare** your PRD structure to example-prd.json
2. **Check** that all required fields are present
3. **Verify** that your acceptance criteria follow best practices

## Creating Custom Examples

When adding new examples:

1. **Use meaningful names** - prefix with `example-` for clarity
2. **Add descriptive comments** - explain why this example exists
3. **Keep examples current** - update as Ralph evolves
4. **Document complexity** - note if example is simple or advanced
5. **Include context** - when and why to use this example

## Best Practices

### For Example PRDs

✅ **Keep examples realistic** - Represent real-world use cases
✅ **Document decisions** - explain why certain choices were made
✅ **Show variety** - include different types, priorities, complexities
✅ **Add notes** - explain any special considerations
✅ **Validate format** - ensure examples follow PRD schema exactly

### For Example Scripts

✅ **Show complete structure** - don't skip sections
✅ **Include comments** - explain what each part does
✅ **Use real data** - placeholder values that make sense
✅ **Demonstrate patterns** - show best practices in action
✅ **Handle errors** - show proper error handling

## Example: Creating a New Example

To add an example for a new PRD type:

```powershell
# 1. Create example file
New-Item -ItemType File -Path "run\examples\example-ai-assistance-prd.json"

# 2. Add example PRD content
@'
{
  "id": "PRD-20250107-EXAMPLE",
  "type": "AI Assistance",
  "title": "Example: AI Code Review",
  "description": "This is an example of an AI assistance PRD type...",
  ...
}
'@ | Out-File "run\examples\example-ai-assistance-prd.json" -Encoding utf8

# 3. Update this README
# Add description of new example file
```

## Common Use Cases

### Before Creating Your First PRD

1. Read `example-prd.json` to understand structure
2. Review `example-interview.md` to see proper format
3. Study acceptance criteria examples for inspiration

### When Troubleshooting

1. Compare your PRD to examples to identify issues
2. Check generated scripts against example-generated files
3. Use examples to verify correct format

### When Extending Ralph

1. Review existing examples to understand patterns
2. Create new examples for your custom use cases
3. Test examples thoroughly before using them

## Related Documentation

- **Template System**: `../templates/` - Base templates for generation
- **Prompts**: `../prompts/` - OpenCode prompt templates
- **Configuration**: `../configs/` - Configuration examples
- **PRD Creation Guide**: `../../docs/prd-creation-guide.md` - How to write good PRDs
- **Operating Manual**: `../../docs/ralph-operating-manual.md` - How to use Ralph

## Maintenance

Keep examples up-to-date by:

1. **Reviewing** examples when updating Ralph
2. **Adding** new examples for common use cases
3. **Removing** outdated examples
4. **Validating** all examples still work with current Ralph version

## Questions?

If you have questions about examples:

1. Check the related documentation files listed above
2. Review the examples themselves for inline comments
3. Refer to troubleshooting guide: `../../docs/troubleshooting-guide.md`
4. Look at complete architecture: `../../docs/ralph-architecture.md`

---

Remember: Examples are learning tools. Adapt them to your needs, don't just copy blindly.