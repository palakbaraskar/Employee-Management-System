-- ============================================================================
-- File:        05_joins_and_subqueries.sql
-- Purpose:     Demonstrates relational JOINs and Subqueries:
--              - INNER JOIN (multi-table & self-join)
--              - LEFT JOIN
--              - RIGHT JOIN
--              - Scalar, Multi-row (IN / NOT IN), Correlated, Derived Table,
--                and EXISTS subqueries
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE employee_management_system;

-- ----------------------------------------------------------------------------
-- 1. INNER JOIN Queries
-- ----------------------------------------------------------------------------

-- 1a. Employees along with their assigned department (excludes unassigned employees)
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    d.department_name,
    d.department_location,
    e.salary
FROM Employees e
INNER JOIN Departments d
    ON e.department_id = d.department_id
ORDER BY d.department_name ASC, e.salary DESC;

-- 1b. Employees mapped to their assigned projects and roles (Many-to-Many JOIN)
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    p.project_name,
    ep.role,
    ep.assigned_date,
    p.budget
FROM Employees e
INNER JOIN Employee_Projects ep
    ON e.employee_id = ep.employee_id
INNER JOIN Projects p
    ON ep.project_id = p.project_id
ORDER BY p.project_name ASC, ep.assigned_date ASC;

-- 1c. Self-Join: Show each employee alongside their reporting manager
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name
FROM Employees e
INNER JOIN Employees m
    ON e.manager_id = m.employee_id
ORDER BY manager_name ASC, employee_name ASC;

-- ----------------------------------------------------------------------------
-- 2. LEFT JOIN Queries
-- ----------------------------------------------------------------------------

-- 2a. Include ALL employees, even those not yet assigned to a department (e.g., Ishita Banerjee)
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COALESCE(d.department_name, 'Unassigned') AS department_name,
    COALESCE(d.department_location, 'N/A')   AS department_location,
    e.salary
FROM Employees e
LEFT JOIN Departments d
    ON e.department_id = d.department_id
ORDER BY e.employee_id ASC;

-- 2b. Include ALL projects and count how many employees are assigned to each
--     (Shows projects with 0 assigned employees, e.g., AI Analytics Sandbox)
SELECT
    p.project_id,
    p.project_name,
    p.budget,
    COUNT(ep.employee_id) AS assigned_team_size
FROM Projects p
LEFT JOIN Employee_Projects ep
    ON p.project_id = ep.project_id
GROUP BY p.project_id, p.project_name, p.budget
ORDER BY assigned_team_size DESC, p.project_name ASC;

-- ----------------------------------------------------------------------------
-- 3. RIGHT JOIN Queries
-- ----------------------------------------------------------------------------

-- 3a. Include ALL departments, even those with zero employees (e.g., Research & Development)
SELECT
    d.department_id,
    d.department_name,
    d.department_location,
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.salary
FROM Employees e
RIGHT JOIN Departments d
    ON e.department_id = d.department_id
ORDER BY d.department_id ASC, e.salary DESC;

-- 3b. Department headcount & average salary using RIGHT JOIN
SELECT
    d.department_id,
    d.department_name,
    COUNT(e.employee_id)             AS total_employees,
    COALESCE(SUM(e.salary), 0.00)    AS total_salary,
    ROUND(COALESCE(AVG(e.salary), 0.00), 2) AS avg_salary
FROM Employees e
RIGHT JOIN Departments d
    ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY total_salary DESC;

-- ----------------------------------------------------------------------------
-- 4. Subqueries
-- ----------------------------------------------------------------------------

-- 4a. Scalar Subquery: Employees earning more than the company-wide average salary
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    salary,
    (SELECT ROUND(AVG(salary), 2) FROM Employees) AS company_avg_salary
FROM Employees
WHERE salary > (SELECT AVG(salary) FROM Employees)
ORDER BY salary DESC;

-- 4b. Multi-row Subquery (IN): Employees assigned to at least one project
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    department_id,
    salary
FROM Employees
WHERE employee_id IN (SELECT DISTINCT employee_id FROM Employee_Projects)
ORDER BY employee_id ASC;

-- 4c. Multi-row Subquery (NOT IN): Employees not yet assigned to any project
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    department_id,
    salary
FROM Employees
WHERE employee_id NOT IN (SELECT DISTINCT employee_id FROM Employee_Projects)
ORDER BY employee_id ASC;

-- 4d. Correlated Subquery: Employees earning more than their own department's average
SELECT
    e1.employee_id,
    CONCAT(e1.first_name, ' ', e1.last_name) AS employee_name,
    d.department_name,
    e1.salary
FROM Employees e1
INNER JOIN Departments d
    ON e1.department_id = d.department_id
WHERE e1.salary > (
    SELECT AVG(e2.salary)
    FROM Employees e2
    WHERE e2.department_id = e1.department_id
)
ORDER BY d.department_name ASC, e1.salary DESC;

-- 4e. Subquery in FROM (Derived Table): Departments whose avg salary exceeds company avg
SELECT
    dept_stats.department_name,
    dept_stats.employee_count,
    dept_stats.dept_avg_salary
FROM (
    SELECT
        d.department_name,
        COUNT(e.employee_id) AS employee_count,
        ROUND(AVG(e.salary), 2) AS dept_avg_salary
    FROM Departments d
    INNER JOIN Employees e
        ON d.department_id = e.department_id
    GROUP BY d.department_id, d.department_name
) AS dept_stats
WHERE dept_stats.dept_avg_salary > (SELECT AVG(salary) FROM Employees)
ORDER BY dept_stats.dept_avg_salary DESC;

-- 4f. EXISTS Subquery: Departments that have at least one employee with an Absence record
SELECT
    d.department_id,
    d.department_name
FROM Departments d
WHERE EXISTS (
    SELECT 1
    FROM Employees e
    INNER JOIN Attendance a
        ON e.employee_id = a.employee_id
    WHERE e.department_id = d.department_id
      AND a.status = 'Absent'
);
