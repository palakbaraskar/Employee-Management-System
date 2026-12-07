# Employee Management System (MySQL)

## Project Overview

The Employee Management System is a SQL-based database project designed to manage employees, departments, projects, attendance records, and salary history within an organization.

This project demonstrates database design, table relationships, data management, reporting queries, joins, views, stored procedures, and triggers using MySQL.

---

## Technologies Used

- MySQL
- SQL
- MySQL Workbench
- Git
- GitHub

---

## Database Schema

The database contains 6 interconnected tables:

### 1. departments

Stores department information.

| Column |
|----------|
| department_id |
| department_code |
| department_name |
| department_head |

---

### 2. employees

Stores employee details.

| Column |
|----------|
| employee_id |
| employee_code |
| first_name |
| last_name |
| email |
| phone |
| gender |
| hire_date |
| salary |
| department_id |
| manager_id |

---

### 3. projects

Stores project information.

| Column |
|----------|
| project_id |
| project_code |
| project_name |
| client_name |
| start_date |
| end_date |
| budget |

---

### 4. employee_projects

Manages employee-project assignments.

| Column |
|----------|
| employee_project_id |
| employee_id |
| project_id |
| role_in_project |
| assigned_date |

---

### 5. attendance

Stores attendance records.

| Column |
|----------|
| attendance_id |
| employee_id |
| attendance_date |
| status |

---

### 6. salary_history

Stores employee salary changes.

| Column |
|----------|
| salary_history_id |
| employee_id |
| old_salary |
| new_salary |
| change_date |

---

## Relationships Implemented

### One-to-Many

- Department → Employees
- Employee → Attendance
- Employee → Salary History

### Many-to-Many

- Employees ↔ Projects

Implemented using:

- employee_projects table

---

## SQL Concepts Used

### Database Design

- CREATE DATABASE
- CREATE TABLE

### Constraints

- PRIMARY KEY
- FOREIGN KEY
- UNIQUE
- NOT NULL
- ENUM
- AUTO_INCREMENT

### Data Manipulation

- INSERT
- UPDATE
- DELETE

### Data Retrieval

- SELECT
- WHERE
- ORDER BY
- LIMIT

### Aggregate Functions

- COUNT()
- SUM()
- AVG()
- MAX()
- MIN()

### Grouping

- GROUP BY
- HAVING

### Joins

- INNER JOIN

### Advanced SQL

- Views
- Stored Procedures
- Triggers
- Subqueries

---

## Project Files

### create_tables.sql

Contains all table creation scripts.

### insert_data.sql

Contains sample data insertion scripts.

### queries.sql

Contains reporting queries, joins, aggregate functions, views, procedures, and trigger examples.

---

## Sample Reports

- Employee Department Report
- Employee Project Assignment Report
- Attendance Report
- Salary History Report
- Department-wise Employee Count
- Average Salary by Department

---

## Screenshots

### Dashboard / Tables



```markdown
![Tables Screenshot](screenshots/tables.png)
```

### Query Outputs

```markdown
![Query Output](screenshots/query_output.png)
```

---

## How To Run

### Step 1

Run:

```sql
create_tables.sql
```

### Step 2

Run:

```sql
insert_data.sql
```

### Step 3

Run:

```sql
queries.sql
```

---

## What I Learned

Through this project I learned:

- Relational Database Design
- Primary and Foreign Key Relationships
- One-to-Many Relationships
- Many-to-Many Relationships
- SQL Query Writing
- Aggregate Functions
- Grouping and Filtering
- Joins
- Views
- Stored Procedures
- Triggers
- Database Documentation
---
