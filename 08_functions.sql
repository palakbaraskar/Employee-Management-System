-- ============================================================================
-- File:        08_functions.sql
-- Purpose:     Creates Stored Functions for reusable calculations and lookups:
--              1. fn_calculate_annual_bonus
--              2. fn_get_employee_tenure_years
--              3. fn_get_department_total_salary
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE employee_management_system;

DROP FUNCTION IF EXISTS fn_calculate_annual_bonus;
DROP FUNCTION IF EXISTS fn_get_employee_tenure_years;
DROP FUNCTION IF EXISTS fn_get_department_total_salary;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- Function 1: fn_calculate_annual_bonus
-- Pure calculation returning bonus amount based on salary and percentage.
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_calculate_annual_bonus (
    p_salary        DECIMAL(10, 2),
    p_bonus_percent DECIMAL(5, 2)
)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
NO SQL
BEGIN
    IF p_salary IS NULL OR p_bonus_percent IS NULL OR p_salary < 0 OR p_bonus_percent < 0 THEN
        RETURN 0.00;
    END IF;

    RETURN ROUND(p_salary * (p_bonus_percent / 100), 2);
END$$

-- ----------------------------------------------------------------------------
-- Function 2: fn_get_employee_tenure_years
-- Returns completed years of service for a given employee_id.
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_get_employee_tenure_years (
    p_employee_id INT
)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_hire_date DATE;

    SELECT hire_date INTO v_hire_date
    FROM Employees
    WHERE employee_id = p_employee_id;

    IF v_hire_date IS NULL THEN
        RETURN 0;
    END IF;

    RETURN TIMESTAMPDIFF(YEAR, v_hire_date, CURDATE());
END$$

-- ----------------------------------------------------------------------------
-- Function 3: fn_get_department_total_salary
-- Returns the total monthly salary expense for a given department_id.
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_get_department_total_salary (
    p_department_id INT
)
RETURNS DECIMAL(12, 2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12, 2);

    SELECT COALESCE(SUM(salary), 0.00) INTO v_total
    FROM Employees
    WHERE department_id = p_department_id;

    RETURN v_total;
END$$

DELIMITER ;

-- ----------------------------------------------------------------------------
-- Sample Queries Using Stored Functions
-- ----------------------------------------------------------------------------

-- Calculate a 10% annual bonus and completed tenure years for all employees
SELECT
    employee_id,
    CONCAT(first_name, ' ', last_name)             AS employee_name,
    hire_date,
    fn_get_employee_tenure_years(employee_id)      AS completed_years,
    salary,
    fn_calculate_annual_bonus(salary, 10.00)       AS bonus_10_pct,
    salary + fn_calculate_annual_bonus(salary, 10.00) AS salary_with_bonus
FROM Employees
ORDER BY completed_years DESC, salary DESC;

-- Display total salary expense per department using fn_get_department_total_salary
SELECT
    department_id,
    department_name,
    department_location,
    fn_get_department_total_salary(department_id) AS total_department_payroll
FROM Departments
ORDER BY total_department_payroll DESC;
