-- ============================================================================
-- File:        01_create_database.sql
-- Purpose:     Creates the employee_management_system database with UTF-8
--              support (utf8mb4) and selects it as the active schema.
-- Target DBMS: MySQL 8.0+
-- ============================================================================

-- Create the database only if it does not already exist
CREATE DATABASE IF NOT EXISTS employee_management_system
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- Switch to the newly created database
USE employee_management_system;

-- Confirm active database
SELECT DATABASE() AS active_database;
