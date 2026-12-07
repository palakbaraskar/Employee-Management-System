-- ============================================================================
-- File:        04_basic_queries.sql
-- Purpose:     Demonstrates fundamental SQL operations:
--              - SELECT, WHERE, ORDER BY, DISTINCT, LIMIT
--              - INSERT, UPDATE, DELETE (Safe-Update Mode compatible)
--              - Aggregate functions: COUNT, SUM, AVG, MAX, MIN
--              - GROUP BY and HAVING
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE employee_management_system;

-- ----------------------------------------------------------------------------
-- 1. SELECT, WHERE, and ORDER BY Examples
-- ----------------------------------------------------------------------------

-- 1a. Retrieve all employees ordered by highest salary first
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name) AS full_name,
    email,
    hire_date,
    salary
FROM Employees
ORDER BY salary DESC;

-- 1b. Filter employees earning at least 80,000, sorted by hire date
SELECT
    employee_id,
    first_name,
    last_name,
    salary,
    hire_date
FROM Employees
WHERE salary >= 80000.00
ORDER BY hire_date ASC;

-- 1c. Filter with BETWEEN, IN, and LIKE
SELECT
    employee_id,
    first_name,
    last_name,
    department_id,
    salary
FROM Employees
WHERE department_id IN (1, 3)
  AND salary BETWEEN 65000.00 AND 135000.00
  AND email LIKE '%@company.com'
ORDER BY department_id ASC, salary DESC;

-- 1d. Find employees not yet assigned to any department (IS NULL)
SELECT
    employee_id,
    first_name,
    last_name,
    hire_date,
    salary
FROM Employees
WHERE department_id IS NULL;

-- 1e. List distinct office locations from Departments
SELECT DISTINCT
    department_location
FROM Departments
ORDER BY department_location ASC;

-- ----------------------------------------------------------------------------
-- 2. INSERT, UPDATE, and DELETE Demonstration
-- Uses LAST_INSERT_ID() and primary key in WHERE so it runs cleanly even
-- when MySQL Workbench Safe Updates mode (SQL_SAFE_UPDATES = 1) is enabled.
-- ----------------------------------------------------------------------------

-- 2a. INSERT a temporary onboarding employee
INSERT INTO Employees
    (first_name, last_name, email, phone, hire_date, salary, department_id, manager_id)
VALUES
    ('Tanvi', 'Saxena', 'tanvi.saxena.temp@company.com', '+91-9876543299', '2025-02-10', 62000.00, 1, 6);

SET @temp_emp_id = LAST_INSERT_ID();

-- Verify the inserted row
SELECT employee_id, first_name, last_name, salary
FROM Employees
WHERE employee_id = @temp_emp_id;

-- 2b. UPDATE the newly inserted employee's salary
UPDATE Employees
SET salary = 66000.00
WHERE employee_id = @temp_emp_id;

-- Verify the updated salary
SELECT employee_id, first_name, last_name, salary
FROM Employees
WHERE employee_id = @temp_emp_id;

-- 2c. DELETE the temporary test employee to keep the core dataset clean
DELETE FROM Employees
WHERE employee_id = @temp_emp_id;

-- ----------------------------------------------------------------------------
-- 3. Aggregate Functions: COUNT, SUM, AVG, MAX, MIN
-- ----------------------------------------------------------------------------

-- Company-wide compensation summary
SELECT
    COUNT(*)                        AS total_employees,
    COUNT(department_id)            AS assigned_employees,
    SUM(salary)                     AS total_monthly_payroll,
    ROUND(AVG(salary), 2)           AS average_salary,
    MIN(salary)                     AS lowest_salary,
    MAX(salary)                     AS highest_salary
FROM Employees;

-- Total and average budget across all projects
SELECT
    COUNT(*)               AS total_projects,
    SUM(budget)            AS total_project_budget,
    ROUND(AVG(budget), 2)  AS average_project_budget,
    MIN(budget)            AS smallest_budget,
    MAX(budget)            AS largest_budget
FROM Projects;

-- ----------------------------------------------------------------------------
-- 4. GROUP BY and HAVING Clauses
-- ----------------------------------------------------------------------------

-- 4a. Headcount and salary statistics per department_id (excluding unassigned)
SELECT
    department_id,
    COUNT(*)               AS employee_count,
    SUM(salary)            AS total_salary,
    ROUND(AVG(salary), 2)  AS avg_salary,
    MIN(salary)            AS min_salary,
    MAX(salary)            AS max_salary
FROM Employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY total_salary DESC;

-- 4b. Departments where total payroll exceeds 250,000 (HAVING filter)
SELECT
    department_id,
    COUNT(*)               AS employee_count,
    SUM(salary)            AS total_salary,
    ROUND(AVG(salary), 2)  AS avg_salary
FROM Employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING SUM(salary) > 250000.00
ORDER BY total_salary DESC;

-- 4c. Attendance breakdown by status
SELECT
    status,
    COUNT(*) AS record_count
FROM Attendance
GROUP BY status
ORDER BY record_count DESC;

-- 4d. Employees who have received more than one recorded salary revision
SELECT
    employee_id,
    COUNT(*) AS revision_count,
    MIN(old_salary) AS initial_recorded_salary,
    MAX(new_salary) AS latest_recorded_salary
FROM Salary_History
GROUP BY employee_id
HAVING COUNT(*) > 1;
