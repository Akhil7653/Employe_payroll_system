USE payroll_system;
DELIMITER //

CREATE PROCEDURE search_employee (
    IN p_name VARCHAR(50)
)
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

DELIMITER ;
