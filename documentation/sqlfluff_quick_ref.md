# SQLFluff Oracle/PL-SQL Quick Reference

## Installation & Setup

```bash
# Install
pip install sqlfluff

# Verify
sqlfluff --version

# Project setup
# 1. Copy .sqlfluff to project root
# 2. Copy custom_rules.py to project root (optional)
# 3. Install VS Code extension: "SQLFluff" by dorzey
```

## Common Commands

| Command | Description |
| --------- | ------------- |
| `sqlfluff lint file.sql` | Check a single file |
| `sqlfluff lint sql/` | Check all SQL in directory |
| `sqlfluff fix file.sql` | Auto-fix a single file |
| `sqlfluff fix sql/ -f` | Auto-fix all (no confirmation) |
| `sqlfluff lint --rules CP01,AL05 file.sql` | Lint specific rules only |
| `sqlfluff lint --exclude-rules AL09 file.sql` | Exclude specific rules |

## Key Formatting Rules

### ✅ DO

```sql
-- Keywords: UPPERCASE
SELECT employee_id
FROM employees
WHERE status = 'ACTIVE'

-- Functions: UPPERCASE
SELECT NVL(salary, 0),
       TO_CHAR(hire_date, 'YYYY-MM-DD')

-- Identifiers: lowercase
FROM employees e
JOIN departments d

-- Column aliases: Use AS
SELECT salary * 12 AS annual_salary

-- Table aliases: NO AS (Oracle convention)
FROM employees e  -- NOT: FROM employees AS e

-- Multi-table: Qualify columns
SELECT e.id, d.name
FROM employees e
JOIN departments d

-- Single table: No qualification needed
SELECT id, name
FROM employees
```

### ❌ DON'T

```sql
-- Mixed case keywords
Select employee_id from EMPLOYEES

-- Mixed case functions
select Nvl(salary,0), TO_char(hire_date)

-- Missing AS for column aliases
SELECT salary*12 annual_salary

-- Using AS for table aliases
FROM employees AS e

-- Unqualified columns in joins
SELECT id, name
FROM employees e
JOIN departments d
```

## Rule Reference

| Rule Code | What It Checks | Config Section |
| ----------- | --------------- | --------------- |
| CP01 | Keyword capitalization | `capitalisation.keywords` |
| CP02 | Identifier capitalization | `capitalisation.identifiers` |
| CP03 | Function capitalization | `capitalisation.functions` |
| AL02 | Table alias style (AS vs implicit) | `aliasing.table` |
| AL05 | Column alias style (AS vs implicit) | `aliasing.column` |
| LT01-LT13 | Layout/spacing rules | `[sqlfluff:layout:*]` |
| Oracle_01 | Table aliases for joins only | Custom rule |
| Oracle_02 | Column qualification for joins | Custom rule |

## VS Code Integration

**Settings (.vscode/settings.json):**

```json
{
  "sqlfluff.executablePath": "sqlfluff",
  "sqlfluff.format.enabled": true,
  "sqlfluff.linter.run": "onSave",
  "[sql]": {
    "editor.defaultFormatter": "dorzey.vscode-sqlfluff",
    "editor.formatOnSave": true
  }
}
```

**Keyboard Shortcuts:**

- Format Document: `Shift+Alt+F` (Windows/Linux) or `Shift+Option+F` (Mac)
- View Problems: `Ctrl+Shift+M` (Windows/Linux) or `Cmd+Shift+M` (Mac)

## Ignoring Rules

**In .sqlfluff file:**

```ini
[sqlfluff]
exclude_rules = AL09,CP02
```

**Inline in SQL:**

```sql
SELECT * FROM table;  -- noqa: disable=all

SELECT col FROM tbl;  -- noqa: disable=CP01,AL05
```

## Configuration Cheat Sheet

```ini
[sqlfluff]
dialect = oracle
max_line_length = 120

[sqlfluff:indentation]
indent_unit = space
tab_space_size = 4
indented_joins = true

[sqlfluff:layout:type:comma]
line_position = trailing  # or 'leading'

[sqlfluff:rules:capitalisation.keywords]
capitalisation_policy = upper

[sqlfluff:rules:capitalisation.identifiers]
extended_capitalisation_policy = lower

[sqlfluff:rules:aliasing.column]
aliasing = explicit  # Requires AS

[sqlfluff:rules:aliasing.table]
aliasing = implicit  # Forbids AS
```

## Troubleshooting

| Problem | Solution |
| --------- | ---------- |
| "Command not found" | `pip install sqlfluff` |
| Custom rules not working | Check `custom_rules.py` in same dir as `.sqlfluff` |
| VS Code not formatting | Reload window, check Output → SQLFluff |
| Parsing errors | Update SQLFluff: `pip install --upgrade sqlfluff` |
| Too many violations | Start with `exclude_rules`, gradually enable |

## Testing Your Config

```bash
# Create test file
echo "select id,name from employees e where status='A'" > test.sql

# Lint it
sqlfluff lint test.sql

# Fix it
sqlfluff fix test.sql

# Check result
cat test.sql
```

## Team Workflow

1. **Initial Setup** (one-time per developer)
   - Install SQLFluff: `pip install sqlfluff`
   - Install VS Code extension
   - Pull repo (gets `.sqlfluff` and `custom_rules.py`)

2. **Daily Workflow**
   - Write SQL as usual
   - Save file → auto-format (if enabled)
   - Or manually: Right-click → Format Document

3. **Before Commit**
   - Run: `sqlfluff lint sql/`
   - Fix issues: `sqlfluff fix sql/`
   - Commit formatted code

## Links

- **Docs:** <https://docs.sqlfluff.com>
- **Rules:** <https://docs.sqlfluff.com/en/stable/reference/rules.html>
- **GitHub:** <https://github.com/sqlfluff/sqlfluff>
- **VS Code Extension:** Search "SQLFluff" in Extensions

---

**Pro Tip:** Start with a subset of rules, test on existing code, then gradually enable more rules as your team adapts!
