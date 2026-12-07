-- ============================================================================
-- File:        02_create_tables.sql
-- Purpose:     Creates all 6 relational tables with Primary Keys, Foreign Keys,
--              UNIQUE, NOT NULL, and CHECK constraints.
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE employee_management_system;

-- Drop child tables before parent tables so the script can be re-run cleanly
DROP TABLE IF EXISTS Salary_History;
DROP TABLE IF EXISTS Attendance;
DROP TABLE IF EXISTS Employee_Projects;
DROP TABLE IF EXISTS Projects;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Departments;

-- ----------------------------------------------------------------------------
-- 1. Departments Table
-- Stores organizational departments and their office locations.
-- ----------------------------------------------------------------------------
CREATE TABLE Departments (
    department_id       INT AUTO_INCREMENT PRIMARY KEY,
    department_name     VARCHAR(100) NOT NULL,
    department_location VARCHAR(100) NOT NULL,
    CONSTRAINT uq_department_name UNIQUE (department_name)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. Employees Table
-- Stores core employee details, salary, department link, and manager hierarchy.
-- ----------------------------------------------------------------------------
CREATE TABLE Employees (
    employee_id   INT AUTO_INCREMENT PRIMARY KEY,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    email         VARCHAR(100) NOT NULL,
    phone         VARCHAR(20) NOT NULL,
    hire_date     DATE NOT NULL,
    salary        DECIMAL(10, 2) NOT NULL,
    department_id INT NULL,
    manager_id    INT NULL,
    CONSTRAINT uq_employee_email UNIQUE (email),
    CONSTRAINT uq_employee_phone UNIQUE (phone),
    CONSTRAINT chk_employee_salary CHECK (salary > 0),
    CONSTRAINT chk_employee_email CHECK (email LIKE '%_@__%.__%'),
    CONSTRAINT fk_emp_department
        FOREIGN KEY (department_id)
        REFERENCES Departments(department_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT fk_emp_manager
        FOREIGN KEY (manager_id)
        REFERENCES Employees(employee_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. Projects Table
-- Stores company projects, timelines, and allocated budgets.
-- ----------------------------------------------------------------------------
CREATE TABLE Projects (
    project_id   INT AUTO_INCREMENT PRIMARY KEY,
    project_name VARCHAR(150) NOT NULL,
    start_date   DATE NOT NULL,
    end_date     DATE NULL,
    budget       DECIMAL(12, 2) NOT NULL,
    CONSTRAINT uq_project_name UNIQUE (project_name),
    CONSTRAINT chk_project_dates CHECK (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT chk_project_budget CHECK (budget >= 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. Employee_Projects Table (Junction / Bridge Table)
-- Resolves the many-to-many relationship between Employees and Projects.
-- ----------------------------------------------------------------------------
CREATE TABLE Employee_Projects (
    employee_project_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id         INT NOT NULL,
    project_id          INT NOT NULL,
    assigned_date       DATE NOT NULL,
    role                VARCHAR(80) NOT NULL,
    CONSTRAINT uq_emp_project UNIQUE (employee_id, project_id),
    CONSTRAINT fk_ep_employee
        FOREIGN KEY (employee_id)
        REFERENCES Employees(employee_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_ep_project
        FOREIGN KEY (project_id)
        REFERENCES Projects(project_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. Attendance Table
-- Tracks daily employee attendance status.
-- ----------------------------------------------------------------------------
CREATE TABLE Attendance (
    attendance_id   INT AUTO_INCREMENT PRIMARY KEY,
    employee_id     INT NOT NULL,
    attendance_date DATE NOT NULL,
    status          VARCHAR(20) NOT NULL,
    CONSTRAINT chk_attendance_status
        CHECK (status IN ('Present', 'Absent', 'Half Day', 'On Leave')),
    CONSTRAINT uq_emp_attendance_date UNIQUE (employee_id, attendance_date),
    CONSTRAINT fk_att_employee
        FOREIGN KEY (employee_id)
        REFERENCES Employees(employee_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. Salary_History Table
-- Audit log recording historical and trigger-captured salary changes.
-- ----------------------------------------------------------------------------
CREATE TABLE Salary_History (
    salary_history_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id       INT NOT NULL,
    old_salary        DECIMAL(10, 2) NOT NULL,
    new_salary        DECIMAL(10, 2) NOT NULL,
    change_date       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_old_salary CHECK (old_salary >= 0),
    CONSTRAINT chk_new_salary CHECK (new_salary > 0),
    CONSTRAINT fk_sh_employee
        FOREIGN KEY (employee_id)
        REFERENCES Employees(employee_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Verify created tables
SHOW TABLES;
