# SQLFluff Oracle/PL-SQL Formatter Setup Guide

## 1. Installation

### Install SQLFluff via pip

```bash
pip install sqlfluff
```

### Verify installation

```bash
sqlfluff --version
```

## 2. Project Setup

### Create project structure

```
your-project/
├── .sqlfluff              # Main configuration file
├── custom_rules.py        # Custom Oracle rules (optional)
├── sql/                   # Your SQL files
│   ├── queries.sql
│   └── procedures.pls
└── .sqlfluffignore        # Files to ignore (optional)
```

### Add configuration files

1. Copy the `.sqlfluff` configuration from the artifact above to your project root
2. Copy `custom_rules.py` to your project root (for the two custom rules)
3. Create `.sqlfluffignore` (optional):

```
# Ignore generated files
**/migrations/*.sql
**/build/*.sql
```

## 3. Configuration Customization

### Edit `.sqlfluff` for your team preferences

Open `.sqlfluff` and modify these key sections based on your team's template:

```ini
[sqlfluff:rules:capitalisation.keywords]
capitalisation_policy = upper  # Change to 'lower' if needed

[sqlfluff:rules:capitalisation.identifiers]
extended_capitalisation_policy = lower  # Your preference

[sqlfluff:layout:type:comma]
line_position = trailing  # Change to 'leading' for leading commas

[sqlfluff:indentation]
tab_space_size = 4  # Change to 2 if you prefer 2 spaces
```

### Enable/disable custom rules

In `.sqlfluff`, add or modify:

```ini
[sqlfluff]
# To use ONLY custom rules (not recommended):
# rules = custom_rules.Rule_Oracle_01,custom_rules.Rule_Oracle_02

# To add custom rules to all standard rules:
rules = all,custom_rules.Rule_Oracle_01,custom_rules.Rule_Oracle_02
```

## 4. Testing SQLFluff

### Test on a sample SQL file

Create `test.sql`:

```sql
select employee_id,first_name,last_name from employees e where status='A'
```

### Run linting

```bash
sqlfluff lint test.sql
```

Expected output will show violations based on your configuration.

### Run auto-fix

```bash
sqlfluff fix test.sql
```

This will automatically format the file according to your rules.

### Expected result after fix

```sql
SELECT employee_id,
       first_name,
       last_name
FROM employees
WHERE status = 'A'
```

## 5. VS Code Integration

### Install the SQLFluff extension

1. Open VS Code
2. Go to Extensions (Ctrl+Shift+X / Cmd+Shift+X)
3. Search for "SQLFluff"
4. Install the official SQLFluff extension by dorzey

### Configure VS Code settings

Add to your `.vscode/settings.json` on Mac:

```json
{
  "sqlfluff.executablePath": "${workspaceFolder}/.venv/bin/sqlfluff",
  "sqlfluff.format.enabled": true,
  "sqlfluff.linter.run": "onSave",
  "sqlfluff.dialect": "oracle",
  "[sql]": {
    "editor.defaultFormatter": "dorzey.vscode-sqlfluff",
    "editor.formatOnSave": true
  }
}
```

on Windows:

```json
{
  "sqlfluff.executablePath": "${workspaceFolder}\\.venv\\Scripts\\sqlfluff.exe",
  "sqlfluff.format.enabled": true,
  "sqlfluff.linter.run": "onSave",
  "sqlfluff.dialect": "oracle",
  "[sql]": {
    "editor.defaultFormatter": "dorzey.vscode-sqlfluff",
    "editor.formatOnSave": true
  }
}
```

### Test in VS Code

1. Open a `.sql` file
2. Save the file - linting should run automatically
3. Right-click → "Format Document" to run the formatter
4. Check the Problems panel (Ctrl+Shift+M) for linting errors

## 6. Team Sharing

### Commit configuration to version control

```bash
git add .sqlfluff custom_rules.py .sqlfluffignore
git commit -m "Add SQLFluff Oracle/PL-SQL configuration"
git push
```

### Team members setup

Each team member needs to:
1. Pull the repository
2. Install SQLFluff: `pip install sqlfluff`
3. Install VS Code extension
4. Start working - configuration is automatically detected!

## 7. Common Commands

### Lint a single file
```bash
sqlfluff lint path/to/file.sql
```

### Lint all SQL files in a directory
```bash
sqlfluff lint sql/
```

### Fix a single file
```bash
sqlfluff fix path/to/file.sql
```

### Fix all files (with confirmation)
```bash
sqlfluff fix sql/
```

### Fix without confirmation (dangerous!)
```bash
sqlfluff fix sql/ -f
```

### Lint with specific rules only
```bash
sqlfluff lint test.sql --rules CP01,CP02,AL05
```

### Exclude specific rules
```bash
sqlfluff lint test.sql --exclude-rules AL09
```

## 8. Custom Rules Notes

The two custom rules (Rule_Oracle_01 and Rule_Oracle_02) implement:

### Rule_Oracle_01: Table aliases required only for joins
- ✅ Single table query → No alias required
- ✅ Multi-table query → Aliases required

### Rule_Oracle_02: Table qualification required only for joins
- ✅ Single table query → `SELECT id, name` is fine
- ✅ Multi-table query → Must use `SELECT e.id, d.name`

**Note:** These custom rules are **basic implementations**. They may need refinement based on your specific Oracle syntax patterns (CTEs, subqueries, etc.). Test thoroughly!

## 9. Troubleshooting

### "Command not found: sqlfluff"
- Ensure SQLFluff is installed: `pip install sqlfluff`
- Check Python is in PATH

### Custom rules not working
- Ensure `custom_rules.py` is in the same directory as `.sqlfluff`
- Check the `rules` setting in `.sqlfluff` includes the custom rules
- Try running with verbose mode: `sqlfluff lint --verbose test.sql`

### VS Code extension not formatting
- Check the Output panel → SQLFluff for errors
- Ensure `.sqlfluff` is in the workspace root
- Try reloading VS Code window

### Parsing errors with PL/SQL
- Oracle PL/SQL support was added recently
- Update SQLFluff: `pip install --upgrade sqlfluff`
- If still failing, the specific syntax might not be supported yet

## 10. Next Steps

### Fine-tune rules
Run SQLFluff on your existing codebase and adjust rules based on false positives:

```bash
sqlfluff lint sql/ > lint_results.txt
```

Review `lint_results.txt` and disable problematic rules in `.sqlfluff`:

```ini
exclude_rules = AL09,CP02  # Example
```

### Create a pre-commit hook
Ensure code is formatted before commit:

```bash
# .git/hooks/pre-commit
#!/bin/sh
sqlfluff lint sql/ --dialect oracle
```

### Continuous Integration
Add to your CI pipeline:

```yaml
# .github/workflows/lint.yml
name: SQL Lint
on: [push, pull_request]
jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Install SQLFluff
        run: pip install sqlfluff
      - name: Run SQLFluff
        run: sqlfluff lint sql/
```

## 11. Limitations to Remember

### What SQLFluff CAN'T do (needs manual review):
1. **Context-aware formatting** - It follows rules mechanically
2. **Business logic validation** - Won't catch logical errors
3. **Performance optimization** - Won't suggest better queries
4. **Oracle-specific best practices** - Beyond syntax formatting

### Edge cases with custom rules:
- Subqueries in FROM clause may not trigger correctly
- CTEs might not be detected as "multiple tables"
- Complex nested queries may produce false positives

Test the custom rules extensively and refine as needed!

## 12. Getting Help

- **SQLFluff Docs:** https://docs.sqlfluff.com
- **SQLFluff GitHub:** https://github.com/sqlfluff/sqlfluff
- **SQLFluff Slack:** https://github.com/sqlfluff/sqlfluff#sqlfluff-on-slack

---

**Ready to start?** Test with a few files first, then gradually roll out to the team!