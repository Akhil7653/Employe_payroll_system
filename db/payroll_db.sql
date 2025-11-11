-- 1️⃣ Create Database
CREATE DATABASE payroll_system;
USE payroll_system;

-- 2️⃣ Drop old tables if re-running
DROP TABLE IF EXISTS payroll;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

-- 3️⃣ Departments Table
CREATE TABLE departments (
    dept_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL
);

-- 4️⃣ Employees Table
CREATE TABLE employees (
    emp_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    hire_date DATE,
    job_title VARCHAR(50),
    dept_id INT,
    basic_salary DECIMAL(10,2),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- 5️⃣ Payroll Table
CREATE TABLE payroll (
    payroll_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_id INT,
    pay_month VARCHAR(7),  -- 'YYYY-MM'
    basic_pay DECIMAL(10,2),
    allowances DECIMAL(10,2),
    deductions DECIMAL(10,2),
    net_pay DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);
USE payroll_system;

INSERT INTO departments (dept_name) VALUES 
('HR'),
('IT'),
('Finance');

INSERT INTO employees (first_name, last_name, email, phone, hire_date, job_title, dept_id, basic_salary)
VALUES 
('Akhil', 'Lehhan', 'akhil@example.com', '9876543210', '2024-07-01', 'Software Engineer', 2, 40000),
('Rohit', 'Kumar', 'rohit@example.com', '9998887777', '2025-01-15', 'Accountant', 3, 30000);
