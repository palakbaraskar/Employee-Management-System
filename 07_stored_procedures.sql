-- ============================================================================
-- File:        07_stored_procedures.sql
-- Purpose:     Creates Stored Procedures for core business operations:
--              1. sp_add_employee
--              2. sp_update_employee_salary
--              3. sp_search_employees_by_department
--              4. sp_get_employees_above_salary
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE employee_management_system;

DROP PROCEDURE IF EXISTS sp_add_employee;
DROP PROCEDURE IF EXISTS sp_update_employee_salary;
DROP PROCEDURE IF EXISTS sp_search_employees_by_department;
DROP PROCEDURE IF EXISTS sp_get_employees_above_salary;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- Procedure 1: sp_add_employee
-- Adds a new employee after validating salary, department_id, and manager_id.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_add_employee (
    IN p_first_name    VARCHAR(50),
    IN p_last_name     VARCHAR(50),
    IN p_email         VARCHAR(100),
    IN p_phone         VARCHAR(20),
    IN p_hire_date     DATE,
    IN p_salary        DECIMAL(10, 2),
    IN p_department_id INT,
    IN p_manager_id    INT
)
BEGIN
    DECLARE v_dept_exists INT DEFAULT 0;
    DECLARE v_mgr_exists  INT DEFAULT 0;

    IF p_salary <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: Salary must be greater than zero.';
    END IF;

    IF p_department_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_dept_exists
        FROM Departments
        WHERE department_id = p_department_id;

        IF v_dept_exists = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Validation Error: Specified department_id does not exist.';
        END IF;
    END IF;

    IF p_manager_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_mgr_exists
        FROM Employees
        WHERE employee_id = p_manager_id;

        IF v_mgr_exists = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Validation Error: Specified manager_id does not exist.';
        END IF;
    END IF;

    INSERT INTO Employees
        (first_name, last_name, email, phone, hire_date, salary, department_id, manager_id)
    VALUES
        (TRIM(p_first_name), TRIM(p_last_name), LOWER(TRIM(p_email)), TRIM(p_phone),
         p_hire_date, p_salary, p_department_id, p_manager_id);

    SELECT
        LAST_INSERT_ID()             AS new_employee_id,
        'Employee added successfully.' AS status_message;
END$$

-- ----------------------------------------------------------------------------
-- Procedure 2: sp_update_employee_salary
-- Updates an employee's salary by employee_id.
-- Note: Once 09_triggers.sql is executed, this UPDATE automatically logs
-- the old and new salaries in Salary_History.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_update_employee_salary (
    IN p_employee_id INT,
    IN p_new_salary  DECIMAL(10, 2)
)
BEGIN
    DECLARE v_emp_exists INT DEFAULT 0;

    SELECT COUNT(*) INTO v_emp_exists
    FROM Employees
    WHERE employee_id = p_employee_id;

    IF v_emp_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: Employee ID not found.';
    END IF;

    IF p_new_salary <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: New salary must be greater than zero.';
    END IF;

    UPDATE Employees
    SET salary = p_new_salary
    WHERE employee_id = p_employee_id;

    SELECT
        p_employee_id                  AS employee_id,
        p_new_salary                   AS updated_salary,
        'Salary updated successfully.' AS status_message;
END$$

-- ----------------------------------------------------------------------------
-- Procedure 3: sp_search_employees_by_department
-- Searches employees belonging to a department (supports partial name match).
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_search_employees_by_department (
    IN p_department_name VARCHAR(100)
)
BEGIN
    SELECT
        e.employee_id,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        e.email,
        e.phone,
        e.hire_date,
        e.salary,
        d.department_name,
        d.department_location
    FROM Employees e
    INNER JOIN Departments d
        ON e.department_id = d.department_id
    WHERE d.department_name LIKE CONCAT('%', TRIM(p_department_name), '%')
    ORDER BY e.salary DESC, e.employee_id ASC;
END$$

-- ----------------------------------------------------------------------------
-- Procedure 4: sp_get_employees_above_salary
-- Displays all employees earning strictly above a given salary threshold.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_get_employees_above_salary (
    IN p_min_salary DECIMAL(10, 2)
)
BEGIN
    SELECT
        e.employee_id,
        CONCAT(e.first_name, ' ', e.last_name)    AS employee_name,
        COALESCE(d.department_name, 'Unassigned') AS department_name,
        e.hire_date,
        e.salary
    FROM Employees e
    LEFT JOIN Departments d
        ON e.department_id = d.department_id
    WHERE e.salary > p_min_salary
    ORDER BY e.salary DESC, e.employee_id ASC;
END$$

DELIMITER ;

-- ----------------------------------------------------------------------------
-- Sample Procedure Calls
-- ----------------------------------------------------------------------------

-- Search employees in the Engineering department
CALL sp_search_employees_by_department('Engineering');

-- Find employees earning above 90,000
CALL sp_get_employees_above_salary(90000.00);

-- Test adding and updating an employee inside a rollback transaction
-- so this script can be re-executed safely without duplicate-key errors.
START TRANSACTION;
    CALL sp_add_employee(
        'Vikash', 'Sinha', 'vikash.sinha.demo@company.com', '+91-9876543298',
        '2025-02-15', 70000.00, 1, 6
    );
    SET @demo_id = LAST_INSERT_ID();
    CALL sp_update_employee_salary(@demo_id, 75000.00);
ROLLBACK;
