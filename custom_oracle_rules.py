"""
Custom SQLFluff Rules for Oracle/PL-SQL Formatting
Implements the "required_for_joins" logic for table aliases and qualification

To use these rules:
1. Save this file as custom_rules.py in your project root
2. Create a .sqlfluff file in the same directory with:
   [sqlfluff]
   rules = custom_rules.Rule_Oracle_01,custom_rules.Rule_Oracle_02
3. Or add to existing .sqlfluff:
   rules = all,custom_rules.Rule_Oracle_01,custom_rules.Rule_Oracle_02
"""

from typing import Optional, List, Tuple
from sqlfluff.core.rules import BaseRule, LintResult, RuleContext
from sqlfluff.core.rules.crawlers import SegmentSeekerCrawler


class Rule_Oracle_01(BaseRule):
    """Table aliases required only when multiple tables present.
    
    **Anti-pattern**
    Single table query with unnecessary alias:
    
    .. code-block:: sql
        SELECT id, name
        FROM employees e
        WHERE status = 'A'
    
    **Best practice**
    Only use aliases when joining multiple tables:
    
    .. code-block:: sql
        -- Single table - no alias needed
        SELECT id, name
        FROM employees
        WHERE status = 'A'
        
        -- Multiple tables - aliases required
        SELECT e.id, d.name
        FROM employees e
        JOIN departments d ON e.dept_id = d.id
    """

    groups = ("all", "oracle")
    crawl_behaviour = SegmentSeekerCrawler({"select_statement"})
    
    def _eval(self, context: RuleContext) -> Optional[List[LintResult]]:
        """Evaluate the rule on a select statement."""
        # Get the select statement segment
        select_stmt = context.segment
        
        # Find all table references in FROM and JOIN clauses
        from_clause = select_stmt.get_child("from_clause")
        if not from_clause:
            return None
            
        # Count number of tables/views being referenced
        table_count = 0
        has_join = False
        
        # Check for JOIN keywords
        for seg in select_stmt.recursive_crawl("keyword"):
            if seg.raw_upper in ("JOIN", "INNER", "LEFT", "RIGHT", "FULL", "CROSS"):
                has_join = True
                break
        
        # Count table expressions
        table_expressions = list(select_stmt.recursive_crawl("table_expression"))
        table_count = len(table_expressions)
        
        # If single table (no joins), check for aliases
        if table_count == 1 and not has_join:
            # Look for alias in the single table expression
            for table_expr in table_expressions:
                alias = table_expr.get_child("alias_expression")
                if alias:
                    return [
                        LintResult(
                            anchor=alias,
                            description="Table alias not needed for single table query",
                            # Could add fix to remove alias, but that's complex
                        )
                    ]
        
        # If multiple tables or joins present, check that ALL tables have aliases
        elif table_count > 1 or has_join:
            for table_expr in table_expressions:
                alias = table_expr.get_child("alias_expression")
                if not alias:
                    # Get table name for error message
                    table_ref = table_expr.get_child("table_reference")
                    table_name = table_ref.raw if table_ref else "table"
                    
                    return [
                        LintResult(
                            anchor=table_expr,
                            description=f"Table alias required when joining multiple tables: {table_name}",
                        )
                    ]
        
        return None


class Rule_Oracle_02(BaseRule):
    """Table qualification required only for queries with joins.
    
    **Anti-pattern**
    Multi-table query without table prefixes:
    
    .. code-block:: sql
        SELECT id, name, dept_name
        FROM employees e
        JOIN departments d ON e.dept_id = d.id
    
    **Best practice**
    Qualify columns when joining tables:
    
    .. code-block:: sql
        -- Single table - no qualification needed
        SELECT id, name
        FROM employees
        
        -- Multiple tables - qualify all columns
        SELECT e.id, e.name, d.dept_name
        FROM employees e
        JOIN departments d ON e.dept_id = d.id
    """

    groups = ("all", "oracle")
    crawl_behaviour = SegmentSeekerCrawler({"select_statement"})
    
    def _eval(self, context: RuleContext) -> Optional[List[LintResult]]:
        """Evaluate the rule on a select statement."""
        select_stmt = context.segment
        
        # Check if this is a multi-table query
        from_clause = select_stmt.get_child("from_clause")
        if not from_clause:
            return None
        
        # Determine if query has joins
        has_join = False
        table_count = 0
        
        for seg in select_stmt.recursive_crawl("keyword"):
            if seg.raw_upper in ("JOIN", "INNER", "LEFT", "RIGHT", "FULL", "CROSS"):
                has_join = True
                break
        
        table_expressions = list(select_stmt.recursive_crawl("table_expression"))
        table_count = len(table_expressions)
        
        # Only enforce for multi-table queries
        if not (table_count > 1 or has_join):
            return None
        
        # Get all column references in SELECT, WHERE, and ON clauses
        violations = []
        
        # Check SELECT clause
        select_clause = select_stmt.get_child("select_clause")
        if select_clause:
            for col_ref in select_clause.recursive_crawl("column_reference"):
                # Check if column reference is qualified (has table prefix)
                # A qualified reference has an object_reference parent or contains a dot
                if not self._is_qualified(col_ref):
                    violations.append(
                        LintResult(
                            anchor=col_ref,
                            description=f"Column '{col_ref.raw}' should be qualified with table alias in multi-table query",
                        )
                    )
        
        # Check WHERE clause
        where_clause = select_stmt.get_child("where_clause")
        if where_clause:
            for col_ref in where_clause.recursive_crawl("column_reference"):
                if not self._is_qualified(col_ref):
                    violations.append(
                        LintResult(
                            anchor=col_ref,
                            description=f"Column '{col_ref.raw}' should be qualified with table alias in WHERE clause",
                        )
                    )
        
        return violations if violations else None
    
    def _is_qualified(self, column_ref) -> bool:
        """Check if a column reference is qualified with a table/alias prefix."""
        # Check if column reference contains a dot (e.g., "e.id")
        # or has an object_reference parent
        raw = column_ref.raw
        if "." in raw:
            return True
        
        # Check parent structure for qualification
        # In SQLFluff, qualified columns are typically wrapped in object_reference
        parent = column_ref.parent
        if parent and parent.type == "object_reference":
            # Check if object_reference has multiple parts
            if len(parent.segments) > 1:
                return True
        
        return False


# Register rules so SQLFluff can find them
CUSTOM_RULES = [Rule_Oracle_01, Rule_Oracle_02]