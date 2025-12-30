# Oracle/PL-SQL Code Formatting

This repository uses SQLFluff to enforce consistent Oracle/PL-SQL formatting across the team.

## Quick Start (New Team Members)

### 1. Install SQLFluff

```bash
pip install sqlfluff
```

### 2. Install VS Code Extension (Recommended)

1. Open VS Code
2. Extensions → Search "SQLFluff"
3. Install "SQLFluff" by dorzey

### 3. Start Working!

- Configuration is already in this repo (`.sqlfluff` file)
- Your SQL files will be auto-formatted on save
- Or manually: Right-click → Format Document

## Our Formatting Standards

### Keywords & Functions
- **Keywords:** UPPERCASE (`SELECT`, `FROM`, `WHERE`)
- **Functions:** UPPERCASE (`NVL`, `TO_CHAR`, `SYSDATE`)
- **Identifiers:** lowercase (`employees`, `employee_id`)

### Aliasing
- **Column aliases:** Use `AS` keyword
  ```sql
  SELECT salary * 12 AS annual_salary
  ```
- **Table aliases:** NO `AS` keyword
  ```sql
  FROM employees e  -- NOT: FROM employees AS e
  ```
- **Alias requirement:** Only required when joining multiple tables
  ```sql
  -- Single table - no alias needed
  SELECT id, name FROM employees
  
  -- Multiple tables - aliases required
  SELECT e.id, d.name
  FROM employees e
  JOIN departments d ON e.dept_id = d.id
  ```

### Table Qualification
- **Single table:** No qualification needed
  ```sql
  SELECT id, name, status FROM employees
  ```
- **Multiple tables:** Qualify ALL columns
  ```sql
  SELECT e.id, e.name, d.dept_name
  FROM employees e
  JOIN departments d ON e.dept_id = d.id
  ```

### Formatting
- **Indentation:** 4 spaces
- **Commas:** Trailing (end of line)
- **Line length:** 120 characters max
- **JOIN indent:** Indented with ON clause aligned

### Example

**Before:**
```sql
select employee_id,first_name,salary*12 from employees e join departments d on e.department_id=d.department_id where e.status='ACTIVE' and d.location_id in (100,200,300);
```

**After:**
```sql
SELECT e.employee_id,
       e.first_name,
       e.salary * 12 AS annual_salary
FROM employees e
JOIN departments d
     ON e.department_id = d.department_id
WHERE e.status = 'ACTIVE'
  AND d.location_id IN (100, 200, 300)
```

## Common Commands

```bash
# Check a file
sqlfluff lint path/to/file.sql

# Fix a file
sqlfluff fix path/to/file.sql

# Check all SQL files
sqlfluff lint sql/

# Fix all SQL files (careful!)
sqlfluff fix sql/
```

## VS Code Setup

**Enable format on save** (optional but recommended):

`.vscode/settings.json`:
```json
{
  "sqlfluff.format.enabled": true,
  "[sql]": {
    "editor.defaultFormatter": "dorzey.vscode-sqlfluff",
    "editor.formatOnSave": true
  }
}
```

## Ignoring Rules

If a specific SQL statement needs to bypass formatting:

```sql
-- Ignore all rules for this line
SELECT * FROM complex_table;  -- noqa

-- Ignore specific rules
SELECT col FROM tbl;  -- noqa: disable=CP01,AL05
```

## Files in This Repo

- **`.sqlfluff`** - Main configuration file (formatting rules)
- **`custom_rules.py`** - Custom Oracle-specific rules
- **`.sqlfluffignore`** - Files to exclude from linting
- **`test_formatting.sql`** - Test samples to verify setup

## Troubleshooting

### SQLFluff not found
```bash
pip install sqlfluff
```

### VS Code not formatting
1. Check Output panel → SQLFluff for errors
2. Ensure `.sqlfluff` is in workspace root
3. Reload VS Code window

### Parsing errors
Update SQLFluff:
```bash
pip install --upgrade sqlfluff
```

## Need Help?

- 📖 **Full Setup Guide:** See `SETUP_GUIDE.md`
- 📋 **Quick Reference:** See `QUICK_REFERENCE.md`
- 🔗 **SQLFluff Docs:** https://docs.sqlfluff.com
- 💬 **Ask the Team:** #dev-sql channel

## Pre-Commit Hook (Optional)

To automatically lint before committing:

`.git/hooks/pre-commit`:
```bash
#!/bin/sh
sqlfluff lint sql/ --dialect oracle
```

Make executable:
```bash
chmod +x .git/hooks/pre-commit
```

---

**Questions?** Ask in the team chat or check the setup guide!
