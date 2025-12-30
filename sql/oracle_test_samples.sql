-- Test file for SQLFluff Oracle/PL-SQL formatter
-- Run: sqlfluff fix test_formatting.sql

-- =================================================================
-- TEST 1: Keywords, Functions, Identifiers Casing
-- BEFORE formatting
-- =================================================================
select employee_id,FIRST_NAME,nvl(salary,0) as total_sal,to_char(hire_date,'YYYY-MM-DD') from EMPLOYEES where department_id=10;

-- EXPECTED AFTER:
-- SELECT employee_id,
--        first_name,
--        NVL(salary, 0) AS total_sal,
--        TO_CHAR(hire_date, 'YYYY-MM-DD')
-- FROM employees
-- WHERE department_id = 10


-- =================================================================
-- TEST 2: Single Table - No Alias Required (Custom Rule)
-- BEFORE formatting
-- =================================================================
select id,name,status from employees e where status='ACTIVE';

-- EXPECTED AFTER:
-- SELECT id,
--        name,
--        status
-- FROM employees  -- Alias 'e' should be removed (custom rule)
-- WHERE status = 'ACTIVE'


-- =================================================================
-- TEST 3: Multiple Tables - Aliases Required (Custom Rule)
-- BEFORE formatting
-- =================================================================
select employee_id,first_name,department_name from employees join departments on employees.department_id=departments.department_id;

-- EXPECTED AFTER:
-- SELECT e.employee_id,
--        e.first_name,
--        d.department_name
-- FROM employees e  -- Alias required
-- JOIN departments d ON e.department_id = d.department_id


-- =================================================================
-- TEST 4: JOIN Formatting with Table Qualification
-- BEFORE formatting
-- =================================================================
select e.employee_id,e.first_name,d.department_name,l.city from employees e inner join departments d on e.department_id=d.department_id left join locations l on d.location_id=l.location_id where e.salary>50000 and d.department_name='Sales';

-- EXPECTED AFTER:
-- SELECT e.employee_id,
--        e.first_name,
--        d.department_name,
--        l.city
-- FROM employees e
-- INNER JOIN departments d
--            ON e.department_id = d.department_id
-- LEFT JOIN locations l
--           ON d.location_id = l.location_id
-- WHERE e.salary > 50000
--   AND d.department_name = 'Sales'


-- =================================================================
-- TEST 5: CASE Statement Formatting
-- BEFORE formatting
-- =================================================================
select employee_id,case when salary<50000 then 'Low' when salary between 50000 and 100000 then 'Medium' else 'High' end as salary_grade from employees;

-- EXPECTED AFTER:
-- SELECT employee_id,
--        CASE
--            WHEN salary < 50000 THEN 'Low'
--            WHEN salary BETWEEN 50000 AND 100000 THEN 'Medium'
--            ELSE 'High'
--        END AS salary_grade
-- FROM employees


-- =================================================================
-- TEST 6: CTE (WITH Clause) Formatting
-- BEFORE formatting
-- =================================================================
with high_earners as (select employee_id,first_name,salary from employees where salary>100000),dept_avg as (select department_id,avg(salary) as avg_salary from employees group by department_id) select h.employee_id,h.first_name,h.salary,d.avg_salary from high_earners h join dept_avg d on h.department_id=d.department_id;

-- EXPECTED AFTER:
-- WITH high_earners AS (
--     SELECT employee_id,
--            first_name,
--            salary
--     FROM employees
--     WHERE salary > 100000
-- ),
-- dept_avg AS (
--     SELECT department_id,
--            AVG(salary) AS avg_salary
--     FROM employees
--     GROUP BY department_id
-- )
-- SELECT h.employee_id,
--        h.first_name,
--        h.salary,
--        d.avg_salary
-- FROM high_earners h
-- JOIN dept_avg d
--      ON h.department_id = d.department_id


-- =================================================================
-- TEST 7: Subquery Formatting
-- BEFORE formatting
-- =================================================================
select * from (select employee_id,first_name,salary,rank() over (partition by department_id order by salary desc) as salary_rank from employees) subq where salary_rank<=3;

-- EXPECTED AFTER:
-- SELECT *
-- FROM (
--     SELECT employee_id,
--            first_name,
--            salary,
--            RANK() OVER (
--                PARTITION BY department_id
--                ORDER BY salary DESC
--            ) AS salary_rank
--     FROM employees
-- ) subq
-- WHERE salary_rank <= 3


-- =================================================================
-- TEST 8: IN Clause with Long Lists
-- BEFORE formatting
-- =================================================================
select * from employees where department_id in (10,20,30,40,50,60,70,80,90,100,110,120,130,140,150);

-- EXPECTED AFTER (wrapping at max_line_length):
-- SELECT *
-- FROM employees
-- WHERE department_id IN (10, 20, 30, 40, 50, 60, 70, 80, 90, 100,
--                         110, 120, 130, 140, 150)


-- =================================================================
-- TEST 9: PL/SQL Block Formatting
-- BEFORE formatting
-- =================================================================
declare v_count number; begin select count(*) into v_count from employees where department_id=10; if v_count>0 then dbms_output.put_line('Employees found: '||v_count); else dbms_output.put_line('No employees'); end if; exception when others then dbms_output.put_line('Error: '||sqlerrm); end;

-- EXPECTED AFTER:
-- DECLARE
--     v_count NUMBER;
-- BEGIN
--     SELECT COUNT(*)
--     INTO v_count
--     FROM employees
--     WHERE department_id = 10;
--     
--     IF v_count > 0 THEN
--         DBMS_OUTPUT.PUT_LINE('Employees found: ' || v_count);
--     ELSE
--         DBMS_OUTPUT.PUT_LINE('No employees');
--     END IF;
-- EXCEPTION
--     WHEN OTHERS THEN
--         DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
-- END;


-- =================================================================
-- TEST 10: Column Aliasing with AS (Required)
-- BEFORE formatting
-- =================================================================
select employee_id emp_id,first_name fname,salary*12 annual_salary from employees;

-- EXPECTED AFTER:
-- SELECT employee_id AS emp_id,
--        first_name AS fname,
--        salary * 12 AS annual_salary
-- FROM employees


-- =================================================================
-- TEST 11: Trailing vs Leading Commas
-- BEFORE formatting (if you change to leading commas)
-- =================================================================
select employee_id,first_name,last_name,email from employees;

-- WITH trailing (current config):
-- SELECT employee_id,
--        first_name,
--        last_name,
--        email
-- FROM employees

-- WITH leading (if you set line_position = leading):
-- SELECT employee_id
--      , first_name
--      , last_name
--      , email
-- FROM employees


-- =================================================================
-- TEST 12: Complex Multi-Table with All Rules
-- BEFORE formatting
-- =================================================================
with active_depts as (select department_id,department_name from departments where active_flag='Y') select e.employee_id,e.first_name||' '||e.last_name full_name,d.department_name,case when e.salary<(select avg(salary) from employees where department_id=e.department_id) then 'Below Average' else 'Above Average' end salary_status from employees e join active_depts d on e.department_id=d.department_id where e.hire_date>add_months(sysdate,-36) and e.status in ('ACTIVE','ON_LEAVE','PROBATION') order by e.employee_id;

-- EXPECTED AFTER:
-- WITH active_depts AS (
--     SELECT department_id,
--            department_name
--     FROM departments
--     WHERE active_flag = 'Y'
-- )
-- SELECT e.employee_id,
--        e.first_name || ' ' || e.last_name AS full_name,
--        d.department_name,
--        CASE
--            WHEN e.salary < (
--                SELECT AVG(salary)
--                FROM employees
--                WHERE department_id = e.department_id
--            ) THEN 'Below Average'
--            ELSE 'Above Average'
--        END AS salary_status
-- FROM employees e
-- JOIN active_depts d
--      ON e.department_id = d.department_id
-- WHERE e.hire_date > ADD_MONTHS(SYSDATE, -36)
--   AND e.status IN ('ACTIVE', 'ON_LEAVE', 'PROBATION')
-- ORDER BY e.employee_id