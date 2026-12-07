-- ============================================================================
-- File:        09_triggers.sql
-- Purpose:     Creates Triggers for data validation and automated auditing:
--              1. trg_before_employee_insert_validate (BEFORE INSERT)
--              2. trg_before_employee_update_validate (BEFORE UPDATE)
--              3. trg_after_employee_salary_update    (AFTER UPDATE -> Salary_History)
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE employee_management_system;

DROP TRIGGER IF EXISTS trg_before_employee_insert_validate;
DROP TRIGGER IF EXISTS trg_before_employee_update_validate;
DROP TRIGGER IF EXISTS trg_after_employee_salary_update;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- Trigger 1: trg_before_employee_insert_validate
-- Validates and normalizes employee data before a new record is inserted.
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_before_employee_insert_validate
BEFORE INSERT ON Employees
FOR EACH ROW
BEGIN
    -- Normalize text fields
    SET NEW.first_name = TRIM(NEW.first_name);
    SET NEW.last_name  = TRIM(NEW.last_name);
    SET NEW.email      = LOWER(TRIM(NEW.email));
    SET NEW.phone      = TRIM(NEW.phone);

    -- Reject blank names
    IF NEW.first_name = '' OR NEW.last_name = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: First name and last name cannot be empty.';
    END IF;

    -- Reject non-positive salary
    IF NEW.salary <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: Employee salary must be greater than zero.';
    END IF;

    -- Prevent unrealistic future hire dates (more than 30 days ahead)
    IF NEW.hire_date > DATE_ADD(CURDATE(), INTERVAL 30 DAY) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: Hire date cannot be more than 30 days in the future.';
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- Trigger 2: trg_before_employee_update_validate
-- Validates and normalizes employee fields before an existing row is updated.
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_before_employee_update_validate
BEFORE UPDATE ON Employees
FOR EACH ROW
BEGIN
    SET NEW.first_name = TRIM(NEW.first_name);
    SET NEW.last_name  = TRIM(NEW.last_name);
    SET NEW.email      = LOWER(TRIM(NEW.email));
    SET NEW.phone      = TRIM(NEW.phone);

    IF NEW.first_name = '' OR NEW.last_name = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: First name and last name cannot be empty.';
    END IF;

    IF NEW.salary <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: Employee salary must be greater than zero.';
    END IF;

    -- Prevent self-management loops
    IF NEW.manager_id IS NOT NULL AND NEW.manager_id = NEW.employee_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: An employee cannot be assigned as their own manager.';
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- Trigger 3: trg_after_employee_salary_update
-- Automatically logs every salary change into the Salary_History audit table.
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_after_employee_salary_update
AFTER UPDATE ON Employees
FOR EACH ROW
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO Salary_History (employee_id, old_salary, new_salary, change_date)
        VALUES (NEW.employee_id, OLD.salary, NEW.salary, NOW());
    END IF;
END$$

DELIMITER ;

-- ----------------------------------------------------------------------------
-- Verify Installed Triggers
-- ----------------------------------------------------------------------------
SHOW TRIGGERS FROM employee_management_system;

-- ----------------------------------------------------------------------------
-- Test Trigger Behavior Inside a Rollback Transaction
-- Demonstrates that updating an employee's salary automatically inserts an
-- audit record into Salary_History.
-- ----------------------------------------------------------------------------
START TRANSACTION;
    CALL sp_update_employee_salary(9, 78000.00);

    SELECT
        salary_history_id,
        employee_id,
        old_salary,
        new_salary,
        change_date
    FROM Salary_History
    WHERE employee_id = 9
    ORDER BY salary_history_id DESC;
ROLLBACK;
