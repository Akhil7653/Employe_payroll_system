-- ✅ Select your database
USE payroll_system;

-- ✅ Change the delimiter to allow multiple statements
DELIMITER //

-- ✅ Drop old procedures if they exist
DROP PROCEDURE IF EXISTS add_employee;
DROP PROCEDURE IF EXISTS update_employee;
DROP PROCEDURE IF EXISTS generate_payroll;
DROP PROCEDURE IF EXISTS search_employee;

-- =====================================================
-- 🧩 1. Procedure: Add a new employee
-- =====================================================
CREATE PROCEDURE add_employee (
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_phone VARCHAR(20),
    IN p_hire_date DATE,
    IN p_job_title VARCHAR(50),
    IN p_dept_id INT,
    IN p_basic_salary DECIMAL(10,2)
)
BEGIN
    INSERT INTO employees (first_name, last_name, email, phone, hire_date, job_title, dept_id, basic_salary)
    VALUES (p_first_name, p_last_name, p_email, p_phone, p_hire_date, p_job_title, p_dept_id, p_basic_salary);
END //
-- =====================================================


-- =====================================================
-- 🧩 2. Procedure: Update an employee
-- =====================================================
CREATE PROCEDURE update_employee (
    IN p_emp_id INT,
    IN p_email VARCHAR(100),
    IN p_phone VARCHAR(20),
    IN p_job_title VARCHAR(50),
    IN p_basic_salary DECIMAL(10,2)
)
BEGIN
    UPDATE employees
    SET email = COALESCE(p_email, email),
        phone = COALESCE(p_phone, phone),
        job_title = COALESCE(p_job_title, job_title),
        basic_salary = COALESCE(p_basic_salary, basic_salary)
    WHERE emp_id = p_emp_id;
END //
-- =====================================================


-- =====================================================
-- 🧩 3. Procedure: Generate payroll (returns result)
-- =====================================================
CREATE PROCEDURE generate_payroll (
    IN p_emp_id INT,
    IN p_pay_month VARCHAR(7),
    IN p_allowance DECIMAL(10,2),
    IN p_deduction DECIMAL(10,2)
)
BEGIN
    DECLARE v_basic DECIMAL(10,2);
    DECLARE v_allowance_amt DECIMAL(10,2);
    DECLARE v_net DECIMAL(10,2);

    -- Get employee's basic salary
    SELECT basic_salary INTO v_basic FROM employees WHERE emp_id = p_emp_id;

    -- Calculate allowance and net pay
    SET v_allowance_amt = (v_basic * p_allowance / 100);
    SET v_net = v_basic + v_allowance_amt - p_deduction;

    -- Insert into payroll table
    INSERT INTO payroll (emp_id, pay_month, basic_pay, allowances, deductions, net_pay)
    VALUES (p_emp_id, p_pay_month, v_basic, v_allowance_amt, p_deduction, v_net);

    -- ✅ Return the inserted payroll record
    SELECT 
        payroll_id,
        emp_id,
        pay_month,
        basic_pay,
        allowances,
        deductions,
        net_pay,
        created_at
    FROM payroll
    WHERE payroll_id = LAST_INSERT_ID();
END //
-- =====================================================


-- =====================================================
-- 🧩 4. Procedure: Search employee by name
-- =====================================================
CREATE PROCEDURE search_employee (IN p_name VARCHAR(50))
BEGIN
    SELECT 
        emp_id, 
        first_name, 
        last_name, 
        email, 
        job_title, 
        basic_salary
    FROM employees
    WHERE CONCAT(first_name, ' ', last_name) LIKE CONCAT('%', p_name, '%');
END //
-- =====================================================

-- ✅ Reset the delimiter
DELIMITER ;

-- =====================================================
-- 🧩 5. Insert department data (if not already present)
-- =====================================================
INSERT INTO departments (dept_id, dept_name)
VALUES
(1, 'Human Resources'),
(2, 'Finance'),
(3, 'Engineering'),
(4, 'Sales'),
(5, 'IT'),
(6, 'Support') AS new_data
ON DUPLICATE KEY UPDATE dept_name = new_data.dept_name;

-- =====================================================
