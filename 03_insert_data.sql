-- ============================================================================
-- File:        03_insert_data.sql
-- Purpose:     Populates all tables with realistic sample data:
--              - 6 Departments (including 1 empty dept for JOIN demos)
--              - 18 Employees (including 1 unassigned dept for JOIN demos)
--              - 6 Projects
--              - 16 Employee_Projects assignments
--              - 36 Attendance records (across 2 workdays)
--              - 10 Historical Salary_History records
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE employee_management_system;

-- ----------------------------------------------------------------------------
-- 1. Insert Departments (6 Departments)
-- ----------------------------------------------------------------------------
INSERT INTO Departments (department_id, department_name, department_location) VALUES
(1, 'Engineering', 'Bengaluru'),
(2, 'Human Resources', 'Mumbai'),
(3, 'Finance', 'Delhi'),
(4, 'Marketing', 'Hyderabad'),
(5, 'Operations', 'Pune'),
(6, 'Research & Development', 'Chennai');

-- ----------------------------------------------------------------------------
-- 2. Insert Employees (18 Employees)
-- Managers (IDs 1-5) are inserted first to satisfy self-referencing FK.
-- ----------------------------------------------------------------------------
INSERT INTO Employees
    (employee_id, first_name, last_name, email, phone, hire_date, salary, department_id, manager_id)
VALUES
(1, 'Aarav',   'Sharma', 'aarav.sharma@company.com', '+91-9876543201', '2019-03-15', 145000.00, 1, NULL),
(2, 'Priya',   'Nair',   'priya.nair@company.com',   '+91-9876543202', '2019-07-01', 120000.00, 2, NULL),
(3, 'Rohan',   'Mehta',  'rohan.mehta@company.com',  '+91-9876543203', '2020-01-10', 132000.00, 3, NULL),
(4, 'Ananya',  'Iyer',   'ananya.iyer@company.com',  '+91-9876543204', '2020-05-18', 115000.00, 4, NULL),
(5, 'Vikram',  'Desai',  'vikram.desai@company.com', '+91-9876543205', '2020-09-22', 118000.00, 5, NULL);

INSERT INTO Employees
    (employee_id, first_name, last_name, email, phone, hire_date, salary, department_id, manager_id)
VALUES
(6,  'Neha',      'Kulkarni',  'neha.kulkarni@company.com',    '+91-9876543206', '2021-02-14', 98000.00, 1, 1),
(7,  'Kabir',     'Verma',     'kabir.verma@company.com',      '+91-9876543207', '2021-06-01', 92000.00, 1, 1),
(8,  'Sneha',     'Reddy',     'sneha.reddy@company.com',      '+91-9876543208', '2022-01-17', 78000.00, 1, 6),
(9,  'Arjun',     'Patel',     'arjun.patel@company.com',      '+91-9876543209', '2022-08-08', 72000.00, 1, 6),
(10, 'Meera',     'Joshi',     'meera.joshi@company.com',      '+91-9876543210', '2021-11-03', 68000.00, 2, 2),
(11, 'Siddharth', 'Rao',       'siddharth.rao@company.com',    '+91-9876543211', '2023-03-12', 54000.00, 2, 2),
(12, 'Divya',     'Kapoor',    'divya.kapoor@company.com',     '+91-9876543212', '2021-04-19', 88000.00, 3, 3),
(13, 'Karan',     'Malhotra',  'karan.malhotra@company.com',   '+91-9876543213', '2022-10-25', 65000.00, 3, 3),
(14, 'Pooja',     'Bhatt',     'pooja.bhatt@company.com',      '+91-9876543214', '2022-04-04', 76000.00, 4, 4),
(15, 'Aditya',    'Sen',       'aditya.sen@company.com',       '+91-9876543215', '2023-07-15', 58000.00, 4, 4),
(16, 'Nisha',     'Gupta',     'nisha.gupta@company.com',      '+91-9876543216', '2021-09-09', 74000.00, 5, 5),
(17, 'Rahul',     'Choudhary', 'rahul.choudhary@company.com',  '+91-9876543217', '2024-01-08', 60000.00, 5, 5),
(18, 'Ishita',    'Banerjee',  'ishita.banerjee@company.com',  '+91-9876543218', '2025-02-01', 50000.00, NULL, 2);

-- ----------------------------------------------------------------------------
-- 3. Insert Projects (6 Projects)
-- ----------------------------------------------------------------------------
INSERT INTO Projects (project_id, project_name, start_date, end_date, budget) VALUES
(1, 'Core HR Portal Revamp',          '2024-01-15', '2024-09-30',  450000.00),
(2, 'Cloud Data Warehouse Migration',  '2024-03-01', '2025-06-30', 1200000.00),
(3, 'Automated Payroll Engine',        '2024-06-10', '2025-03-31',  600000.00),
(4, 'Q4 Brand Growth Campaign',        '2024-10-01', '2025-01-31',  300000.00),
(5, 'Supply Chain Optimization',       '2025-01-05', NULL,          850000.00),
(6, 'AI Analytics Sandbox',            '2025-04-01', NULL,          950000.00);

-- ----------------------------------------------------------------------------
-- 4. Insert Employee_Projects (16 Assignments)
-- Note: Project 6 has no assignments yet; useful for LEFT JOIN demonstrations.
-- ----------------------------------------------------------------------------
INSERT INTO Employee_Projects (employee_id, project_id, assigned_date, role) VALUES
(2,  1, '2024-01-15', 'Project Sponsor'),
(10, 1, '2024-01-20', 'HR Functional Lead'),
(8,  1, '2024-02-01', 'Frontend Developer'),
(1,  2, '2024-03-01', 'Executive Architect'),
(6,  2, '2024-03-05', 'Tech Lead'),
(7,  2, '2024-03-05', 'Database Architect'),
(9,  2, '2024-03-15', 'ETL SQL Developer'),
(3,  3, '2024-06-10', 'Finance Sponsor'),
(12, 3, '2024-06-12', 'Compliance Analyst'),
(13, 3, '2024-06-15', 'Payroll Specialist'),
(7,  3, '2024-06-20', 'Database Consultant'),
(4,  4, '2024-10-01', 'Campaign Director'),
(14, 4, '2024-10-03', 'Digital Strategy Lead'),
(15, 4, '2024-10-05', 'Content Coordinator'),
(5,  5, '2025-01-05', 'Operations Lead'),
(16, 5, '2025-01-07', 'Supply Chain Analyst');

-- ----------------------------------------------------------------------------
-- 5. Insert Attendance Records (36 Records across 2 workdays)
-- ----------------------------------------------------------------------------
INSERT INTO Attendance (employee_id, attendance_date, status) VALUES
-- Day 1: 2025-02-03
(1,  '2025-02-03', 'Present'),
(2,  '2025-02-03', 'Present'),
(3,  '2025-02-03', 'Present'),
(4,  '2025-02-03', 'Present'),
(5,  '2025-02-03', 'Present'),
(6,  '2025-02-03', 'Present'),
(7,  '2025-02-03', 'Present'),
(8,  '2025-02-03', 'Half Day'),
(9,  '2025-02-03', 'Present'),
(10, '2025-02-03', 'Present'),
(11, '2025-02-03', 'On Leave'),
(12, '2025-02-03', 'Present'),
(13, '2025-02-03', 'Present'),
(14, '2025-02-03', 'Absent'),
(15, '2025-02-03', 'Present'),
(16, '2025-02-03', 'Present'),
(17, '2025-02-03', 'Present'),
(18, '2025-02-03', 'Present'),
-- Day 2: 2025-02-04
(1,  '2025-02-04', 'Present'),
(2,  '2025-02-04', 'Present'),
(3,  '2025-02-04', 'On Leave'),
(4,  '2025-02-04', 'Present'),
(5,  '2025-02-04', 'Present'),
(6,  '2025-02-04', 'Present'),
(7,  '2025-02-04', 'Half Day'),
(8,  '2025-02-04', 'Present'),
(9,  '2025-02-04', 'Present'),
(10, '2025-02-04', 'Present'),
(11, '2025-02-04', 'Present'),
(12, '2025-02-04', 'Present'),
(13, '2025-02-04', 'Absent'),
(14, '2025-02-04', 'Present'),
(15, '2025-02-04', 'Present'),
(16, '2025-02-04', 'Present'),
(17, '2025-02-04', 'Half Day'),
(18, '2025-02-04', 'Present');

-- ----------------------------------------------------------------------------
-- 6. Insert Historical Salary_History Records (10 Records)
-- Future updates after running 09_triggers.sql will insert rows automatically.
-- ----------------------------------------------------------------------------
INSERT INTO Salary_History (employee_id, old_salary, new_salary, change_date) VALUES
(1,  125000.00, 135000.00, '2021-04-01 10:00:00'),
(1,  135000.00, 145000.00, '2023-04-01 10:00:00'),
(2,  105000.00, 120000.00, '2022-04-01 10:00:00'),
(3,  118000.00, 132000.00, '2023-04-01 10:00:00'),
(6,   82000.00,  90000.00, '2022-04-01 10:00:00'),
(6,   90000.00,  98000.00, '2024-04-01 10:00:00'),
(7,   78000.00,  92000.00, '2023-04-01 10:00:00'),
(8,   65000.00,  78000.00, '2024-04-01 10:00:00'),
(12,  75000.00,  88000.00, '2023-04-01 10:00:00'),
(16,  64000.00,  74000.00, '2024-04-01 10:00:00');

-- Quick row-count verification across all tables
SELECT 'Departments'       AS table_name, COUNT(*) AS row_count FROM Departments
UNION ALL
SELECT 'Employees',         COUNT(*) FROM Employees
UNION ALL
SELECT 'Projects',          COUNT(*) FROM Projects
UNION ALL
SELECT 'Employee_Projects', COUNT(*) FROM Employee_Projects
UNION ALL
SELECT 'Attendance',        COUNT(*) FROM Attendance
UNION ALL
SELECT 'Salary_History',    COUNT(*) FROM Salary_History;
