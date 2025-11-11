USE payroll_system;

DELIMITER //

-- Drop old ones if they exist
DROP PROCEDURE IF EXISTS add_employee;
DROP PROCEDURE IF EXISTS update_employee;
DROP PROCEDURE IF EXISTS generate_payroll;
DROP PROCEDURE IF EXISTS search_employee;

-- ✅ Add new employee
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

-- ✅ Generate payroll for one employee
CREATE PROCEDURE generate_payroll (
    IN p_emp_id INT,
    IN p_pay_month VARCHAR(7),
    IN p_allowance_pct DECIMAL(5,2),
    IN p_deduction DECIMAL(10,2)
)
BEGIN
    DECLARE v_basic DECIMAL(10,2);
    DECLARE v_allowances DECIMAL(10,2);
    DECLARE v_net DECIMAL(10,2);

    SELECT basic_salary INTO v_basic FROM employees WHERE emp_id = p_emp_id;

    SET v_allowances = (v_basic * (p_allowance_pct / 100));
    SET v_net = v_basic + v_allowances - p_deduction;

    INSERT INTO payroll (emp_id, pay_month, basic_pay, allowances, deductions, net_pay)
    VALUES (p_emp_id, p_pay_month, v_basic, v_allowances, p_deduction, v_net);
END //

-- ✅ Search employee by name
CREATE PROCEDURE search_employee (IN p_name VARCHAR(50))
BEGIN
    SELECT emp_id, first_name, last_name, email, job_title, basic_salary
    FROM employees
    WHERE CONCAT(first_name, ' ', last_name) LIKE CONCAT('%', p_name, '%');
END //
SHOW PROCEDURE STATUS WHERE Db = 'payroll_system';
