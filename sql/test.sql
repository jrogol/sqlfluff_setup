SELECT
    a,
    b,
    c
FROM table_name
WHERE column_name = 'value';

SELECT
    id,
    name
FROM employees
INNER JOIN departments
    ON dept_id = id
