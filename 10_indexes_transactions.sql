-- ============================================================================
-- File:        10_indexes_transactions.sql
-- Purpose:     Demonstrates performance optimization with Indexes and data
--              integrity with Transactions (COMMIT, ROLLBACK, SAVEPOINT).
-- Target DBMS: MySQL 8.0+
-- Note:        Run this script once after 01_create_database.sql through
--              09_triggers.sql (MySQL 8.0 CREATE INDEX does not use IF NOT EXISTS).
-- ============================================================================

USE employee_management_system;

-- ============================================================================
-- PART 1: INDEXES FOR QUERY PERFORMANCE
-- ============================================================================

-- 1. Single-column index on employee last_name for faster name searches
CREATE INDEX idx_employees_last_name
    ON Employees (last_name);

-- 2. Composite index on (department_id, salary) for department salary filters/sorts
CREATE INDEX idx_employees_dept_salary
    ON Employees (department_id, salary);

-- 3. Single-column index on hire_date for tenure and hiring-cohort reports
CREATE INDEX idx_employees_hire_date
    ON Employees (hire_date);

-- 4. Single-column index on Attendance(attendance_date) for daily attendance reports
CREATE INDEX idx_attendance_date
    ON Attendance (attendance_date);

-- 5. Single-column index on Salary_History(change_date) for audit date-range queries
CREATE INDEX idx_salary_history_change_date
    ON Salary_History (change_date);

-- Inspect all indexes on the Employees table
SHOW INDEX FROM Employees;

-- Use EXPLAIN to verify how MySQL optimizes indexed queries
EXPLAIN
SELECT employee_id, first_name, last_name, salary
FROM Employees
WHERE department_id = 1
  AND salary >= 90000.00;

EXPLAIN
SELECT employee_id, attendance_date, status
FROM Attendance
WHERE attendance_date = '2025-02-03';

-- ============================================================================
-- PART 2: TRANSACTIONS (COMMIT, ROLLBACK, SAVEPOINT)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Transaction 1: COMMIT Example
-- Onboard unassigned Employee 18 (Ishita Banerjee) into Research & Development
-- (department_id = 6) with a post-probation salary revision, and increase
-- the AI Analytics Sandbox project budget in one atomic unit of work.
-- Note: Updating Employees.salary also triggers trg_after_employee_salary_update.
-- ----------------------------------------------------------------------------
START TRANSACTION;

    UPDATE Employees
    SET department_id = 6,
        salary        = 55000.00
    WHERE employee_id = 18;

    UPDATE Projects
    SET budget = budget + 50000.00
    WHERE project_id = 6;

COMMIT;

-- Verify committed changes
SELECT employee_id, first_name, last_name, department_id, salary
FROM Employees
WHERE employee_id = 18;

SELECT project_id, project_name, budget
FROM Projects
WHERE project_id = 6;

-- ----------------------------------------------------------------------------
-- Transaction 2: ROLLBACK Example
-- Simulates an accidental salary update and demonstrates undoing it safely.
-- ----------------------------------------------------------------------------
SELECT employee_id, first_name, last_name, salary AS salary_before_tx
FROM Employees
WHERE employee_id = 10;

START TRANSACTION;

    -- Accidental update (e.g., wrong salary entered)
    UPDATE Employees
    SET salary = 10000.00
    WHERE employee_id = 10;

    -- Check uncommitted value inside current session
    SELECT employee_id, first_name, last_name, salary AS uncommitted_salary
    FROM Employees
    WHERE employee_id = 10;

-- Undo the mistaken change (also rolls back the trigger insert in Salary_History)
ROLLBACK;

-- Confirm salary was restored to its original value (68,000.00)
SELECT employee_id, first_name, last_name, salary AS salary_after_rollback
FROM Employees
WHERE employee_id = 10;

-- ----------------------------------------------------------------------------
-- Transaction 3: SAVEPOINT and Partial ROLLBACK Example
-- Keeps the first valid update while rolling back only the second change.
-- ----------------------------------------------------------------------------
START TRANSACTION;

    -- Change 1: Update Project 5 budget
    UPDATE Projects
    SET budget = 875000.00
    WHERE project_id = 5;

    SAVEPOINT sp_after_project_update;

    -- Change 2: Experimental change that we decide to undo
    UPDATE Employees
    SET salary = 999999.00
    WHERE employee_id = 11;

    -- Revert only Change 2 back to the savepoint
    ROLLBACK TO SAVEPOINT sp_after_project_update;

    -- Persist Change 1
COMMIT;

-- Verify Change 1 persisted and Change 2 was reverted
SELECT project_id, project_name, budget FROM Projects WHERE project_id = 5;
SELECT employee_id, first_name, last_name, salary FROM Employees WHERE employee_id = 11;
