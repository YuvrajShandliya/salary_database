
CREATE DATABASE SalaryManagementDB;
USE SalaryManagementDB;

CREATE TABLE Departments (
    dept_id INT PRIMARY KEY AUTO_INCREMENT,
    dept_name VARCHAR(50) NOT NULL UNIQUE,
    dept_head VARCHAR(100),
    budget DECIMAL(15,2) DEFAULT 0
);

CREATE TABLE Employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    hire_date DATE NOT NULL,
    dept_id INT,
    position VARCHAR(50),
    status ENUM('Active', 'Inactive', 'Terminated') DEFAULT 'Active',
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id)
);

CREATE TABLE SalaryRecords (
    salary_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT NOT NULL,
    base_salary DECIMAL(10,2) NOT NULL,
    allowances DECIMAL(10,2) DEFAULT 0,
    bonuses DECIMAL(10,2) DEFAULT 0,
    deductions DECIMAL(10,2) DEFAULT 0,
    net_salary DECIMAL(10,2) GENERATED ALWAYS AS (base_salary + allowances + bonuses - deductions),
    effective_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (emp_id) REFERENCES Employees(emp_id)
);

CREATE TABLE Payroll (
    payroll_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT NOT NULL,
    pay_period VARCHAR(7) NOT NULL, 
    gross_pay DECIMAL(10,2) NOT NULL,
    tax_deduction DECIMAL(8,2) DEFAULT 0,
    insurance_deduction DECIMAL(8,2) DEFAULT 0,
    other_deductions DECIMAL(8,2) DEFAULT 0,
    net_pay DECIMAL(10,2) GENERATED ALWAYS AS (gross_pay - tax_deduction - insurance_deduction - other_deductions),
    payment_date DATE,
    status ENUM('Pending', 'Processed', 'Paid') DEFAULT 'Pending',
    FOREIGN KEY (emp_id) REFERENCES Employees(emp_id),
    UNIQUE KEY unique_emp_period (emp_id, pay_period)
);

INSERT INTO Departments (dept_name, dept_head, budget) VALUES
('Human Resources', 'Sarah Johnson', 500000.00),
('Information Technology', 'Michael Chen', 1200000.00),
('Finance', 'Emily Davis', 800000.00),
('Marketing', 'David Wilson', 600000.00),
('Operations', 'Lisa Anderson', 900000.00);

INSERT INTO Employees (first_name, last_name, email, phone, hire_date, dept_id, position) VALUES
('John', 'Smith', 'john.smith@company.com', '555-0101', '2022-01-15', 2, 'Software Engineer'),
('Emma', 'Johnson', 'emma.johnson@company.com', '555-0102', '2021-03-20', 1, 'HR Manager'),
('Robert', 'Brown', 'robert.brown@company.com', '555-0103', '2023-06-10', 3, 'Financial Analyst'),
('Maria', 'Garcia', 'maria.garcia@company.com', '555-0104', '2022-09-05', 4, 'Marketing Specialist'),
('James', 'Wilson', 'james.wilson@company.com', '555-0105', '2021-11-12', 2, 'Senior Developer'),
('Jennifer', 'Lee', 'jennifer.lee@company.com', '555-0106', '2023-02-28', 5, 'Operations Manager'),
('William', 'Taylor', 'william.taylor@company.com', '555-0107', '2022-07-18', 2, 'Database Administrator'),
('Linda', 'Martinez', 'linda.martinez@company.com', '555-0108', '2021-05-30', 3, 'Senior Accountant');

INSERT INTO SalaryRecords (emp_id, base_salary, allowances, bonuses, deductions, effective_date) VALUES
(1, 75000.00, 5000.00, 8000.00, 2000.00, '2024-01-01'),
(2, 85000.00, 6000.00, 10000.00, 2500.00, '2024-01-01'),
(3, 65000.00, 4000.00, 6000.00, 1800.00, '2024-01-01'),
(4, 55000.00, 3500.00, 5000.00, 1500.00, '2024-01-01'),
(5, 95000.00, 7000.00, 12000.00, 3000.00, '2024-01-01'),
(6, 78000.00, 5500.00, 9000.00, 2200.00, '2024-01-01'),
(7, 72000.00, 4800.00, 7500.00, 2000.00, '2024-01-01'),
(8, 70000.00, 4500.00, 7000.00, 1900.00, '2024-01-01');

INSERT INTO Payroll (emp_id, pay_period, gross_pay, tax_deduction, insurance_deduction, other_deductions, payment_date, status) VALUES
(1, '2024-01', 7166.67, 1433.33, 200.00, 100.00, '2024-01-31', 'Paid'),
(2, '2024-01', 8416.67, 1683.33, 250.00, 120.00, '2024-01-31', 'Paid'),
(3, '2024-01', 6100.00, 1220.00, 180.00, 90.00, '2024-01-31', 'Paid'),
(4, '2024-01', 5166.67, 1033.33, 150.00, 80.00, '2024-01-31', 'Paid'),
(5, '2024-01', 9416.67, 1883.33, 300.00, 150.00, '2024-01-31', 'Paid'),
(1, '2024-02', 7166.67, 1433.33, 200.00, 100.00, '2024-02-29', 'Paid'),
(2, '2024-02', 8416.67, 1683.33, 250.00, 120.00, '2024-02-29', 'Paid'),
(3, '2024-02', 6100.00, 1220.00, 180.00, 90.00, '2024-02-29', 'Processed');

CREATE VIEW employee_salary_view AS
SELECT 
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.email,
    d.dept_name,
    e.position,
    sr.base_salary,
    sr.net_salary,
    e.status
FROM Employees e
JOIN Departments d ON e.dept_id = d.dept_id
JOIN SalaryRecords sr ON e.emp_id = sr.emp_id
WHERE sr.effective_date = (
    SELECT MAX(effective_date) 
    FROM SalaryRecords 
    WHERE emp_id = e.emp_id
);

CREATE VIEW department_salary_summary AS
SELECT 
    d.dept_name,
    COUNT(e.emp_id) as total_employees,
    AVG(sr.net_salary) as avg_salary,
    MIN(sr.net_salary) as min_salary,
    MAX(sr.net_salary) as max_salary,
    SUM(sr.net_salary) as total_salary_cost
FROM Departments d
LEFT JOIN Employees e ON d.dept_id = e.dept_id AND e.status = 'Active'
LEFT JOIN SalaryRecords sr ON e.emp_id = sr.emp_id
WHERE sr.effective_date = (
    SELECT MAX(effective_date) 
    FROM SalaryRecords 
    WHERE emp_id = e.emp_id
) OR sr.effective_date IS NULL
GROUP BY d.dept_id, d.dept_name;

SELECT * FROM employee_salary_view 
WHERE net_salary > 70000 AND status = 'Active'
ORDER BY net_salary DESC;

SELECT 
    pay_period,
    COUNT(*) as employees_paid,
    SUM(gross_pay) as total_gross,
    SUM(net_pay) as total_net,
    AVG(net_pay) as avg_net_pay
FROM Payroll 
WHERE status = 'Paid'
GROUP BY pay_period 
ORDER BY pay_period DESC;

SELECT 
    CONCAT(first_name, ' ', last_name) AS employee_name,
    hire_date,
    DATEDIFF(CURDATE(), hire_date) as days_employed,
    position,
    dept_name
FROM Employees e
JOIN Departments d ON e.dept_id = d.dept_id
WHERE DATEDIFF(CURDATE(), hire_date) > 365 AND status = 'Active'
ORDER BY hire_date;

SELECT 
    employee_name,
    dept_name,
    position,
    net_salary
FROM employee_salary_view 
WHERE status = 'Active'
ORDER BY net_salary DESC 
LIMIT 5;

SELECT 
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    p.pay_period,
    p.gross_pay,
    p.status
FROM Employees e
JOIN Payroll p ON e.emp_id = p.emp_id
WHERE p.status = 'Pending'
ORDER BY p.pay_period DESC;

DELIMITER //
CREATE PROCEDURE AddEmployee(
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_phone VARCHAR(15),
    IN p_dept_id INT,
    IN p_position VARCHAR(50),
    IN p_base_salary DECIMAL(10,2)
)
BEGIN
    DECLARE new_emp_id INT;
    
    INSERT INTO Employees (first_name, last_name, email, phone, hire_date, dept_id, position)
    VALUES (p_first_name, p_last_name, p_email, p_phone, CURDATE(), p_dept_id, p_position);
    
    SET new_emp_id = LAST_INSERT_ID();
    
    INSERT INTO SalaryRecords (emp_id, base_salary, effective_date)
    VALUES (new_emp_id, p_base_salary, CURDATE());
    
    SELECT CONCAT('Employee added successfully with ID: ', new_emp_id) AS message;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE UpdateSalary(
    IN p_emp_id INT,
    IN p_new_base_salary DECIMAL(10,2),
    IN p_allowances DECIMAL(10,2),
    IN p_bonuses DECIMAL(10,2),
    IN p_deductions DECIMAL(10,2)
)
BEGIN
    INSERT INTO SalaryRecords (emp_id, base_salary, allowances, bonuses, deductions, effective_date)
    VALUES (p_emp_id, p_new_base_salary, p_allowances, p_bonuses, p_deductions, CURDATE());
    
    SELECT 'Salary updated successfully' AS message;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE GeneratePayroll(
    IN p_pay_period VARCHAR(7)  
)
BEGIN
    INSERT INTO Payroll (emp_id, pay_period, gross_pay, tax_deduction, insurance_deduction)
    SELECT 
        sr.emp_id,
        p_pay_period,
        sr.net_salary,
        sr.net_salary * 0.20,  
        200.00                 
    FROM SalaryRecords sr
    JOIN Employees e ON sr.emp_id = e.emp_id
    WHERE sr.effective_date = (
        SELECT MAX(effective_date) 
        FROM SalaryRecords 
        WHERE emp_id = sr.emp_id
    )
    AND e.status = 'Active'
    AND NOT EXISTS (
        SELECT 1 FROM Payroll 
        WHERE emp_id = sr.emp_id AND pay_period = p_pay_period
    );
    
    SELECT CONCAT('Payroll generated for period: ', p_pay_period) AS message;
END //
DELIMITER ;

SELECT 
    dept_name,
    total_employees,
    total_salary_cost as monthly_cost,
    total_salary_cost * 12 as annual_budget,
    budget as allocated_budget,
    (budget - (total_salary_cost * 12)) as budget_remaining
FROM department_salary_summary d
JOIN Departments dep ON d.dept_name = dep.dept_name;

