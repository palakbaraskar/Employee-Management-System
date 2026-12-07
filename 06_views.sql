-- ============================================================================
-- File:        06_views.sql
-- Purpose:     Creates reusable SQL Views for reporting and simplified querying:
--              1. vw_employee_department_details (Employee Department Details)
--              2. vw_department_salary_report    (Department-wise Salary Report)
--              3. vw_employee_project_details    (Employee Project Details)
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE employee_management_system;

-- ----------------------------------------------------------------------------
-- View 1: Employee Department Details
-- Combines employee profile, department name/location, and manager name.
-- Uses LEFT JOINs so unassigned employees or top-level managers still appear.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_employee_department_details AS
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name)         AS employee_name,
    e.email,
    e.phone,
    e.hire_date,
    e.salary,
    COALESCE(d.department_name, 'Unassigned')      AS department_name,
    COALESCE(d.department_location, 'N/A')         AS department_location,
    COALESCE(CONCAT(m.first_name, ' ', m.last_name), 'None (Top Level)') AS manager_name
FROM Employees e
LEFT JOIN Departments d
    ON e.department_id = d.department_id
LEFT JOIN Employees m
    ON e.manager_id = m.employee_id;

-- ----------------------------------------------------------------------------
-- View 2: Department-wise Salary Report
-- Summarizes headcount, total payroll, average, minimum, and maximum salaries
-- for every department (including empty departments).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_department_salary_report AS
SELECT
    d.department_id,
    d.department_name,
    d.department_location,
    COUNT(e.employee_id)                      AS total_employees,
    COALESCE(SUM(e.salary), 0.00)             AS total_salary,
    ROUND(COALESCE(AVG(e.salary), 0.00), 2)   AS average_salary,
    COALESCE(MIN(e.salary), 0.00)             AS min_salary,
    COALESCE(MAX(e.salary), 0.00)             AS max_salary
FROM Departments d
LEFT JOIN Employees e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name, d.department_location;

-- ----------------------------------------------------------------------------
-- View 3: Employee Project Details
-- Displays each employee's project assignments, roles, dates, and budgets.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_employee_project_details AS
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name)    AS employee_name,
    COALESCE(d.department_name, 'Unassigned') AS department_name,
    p.project_id,
    p.project_name,
    ep.role                                   AS project_role,
    ep.assigned_date,
    p.start_date                              AS project_start_date,
    p.end_date                                AS project_end_date,
    p.budget                                  AS project_budget
FROM Employee_Projects ep
INNER JOIN Employees e
    ON ep.employee_id = e.employee_id
INNER JOIN Projects p
    ON ep.project_id = p.project_id
LEFT JOIN Departments d
    ON e.department_id = d.department_id;

-- ----------------------------------------------------------------------------
-- Query the Views to Verify Output
-- ----------------------------------------------------------------------------
SELECT * FROM vw_employee_department_details ORDER BY employee_id;
SELECT * FROM vw_department_salary_report ORDER BY total_salary DESC;
SELECT * FROM vw_employee_project_details ORDER BY project_id, employee_id;
