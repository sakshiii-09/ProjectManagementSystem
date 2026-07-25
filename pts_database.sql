-- ============================================================
--  PTS - Project Tracking System
--  Database Setup Script
--  Run this once in MySQL to create all tables
-- ============================================================

CREATE DATABASE IF NOT EXISTS pts_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE pts_db;

-- ============================================================
--  1. tbl_employees
-- ============================================================
CREATE TABLE IF NOT EXISTS tbl_employees (
    emp_id       INT           NOT NULL AUTO_INCREMENT,
    emp_code     VARCHAR(20)   NOT NULL,
    emp_name     VARCHAR(100)  NOT NULL,
    email        VARCHAR(100)  NOT NULL,
    mobile       VARCHAR(15)   NOT NULL,
    dob          VARCHAR(20)   DEFAULT NULL,
    gender       VARCHAR(10)   DEFAULT NULL,
    department   VARCHAR(50)   NOT NULL,
    designation  VARCHAR(100)  NOT NULL,
    joining_date VARCHAR(20)   NOT NULL,
    address      TEXT          DEFAULT NULL,
    status       VARCHAR(10)   NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_emp     PRIMARY KEY (emp_id),
    CONSTRAINT uq_emp_code  UNIQUE (emp_code),
    CONSTRAINT uq_emp_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
--  2. tbl_clients
-- ============================================================
CREATE TABLE IF NOT EXISTS tbl_clients (
    client_id      INT           NOT NULL AUTO_INCREMENT,
    client_name    VARCHAR(100)  NOT NULL,
    company_name   VARCHAR(150)  NOT NULL,
    contact_person VARCHAR(100)  NOT NULL,
    email          VARCHAR(100)  NOT NULL,
    phone          VARCHAR(20)   NOT NULL,
    country        VARCHAR(50)   NOT NULL,
    address        TEXT          DEFAULT NULL,
    status         VARCHAR(10)   NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_client       PRIMARY KEY (client_id),
    CONSTRAINT uq_client_name  UNIQUE (client_name),
    CONSTRAINT uq_client_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
--  3. tbl_users
-- ============================================================
CREATE TABLE IF NOT EXISTS tbl_users (
    user_id    INT           NOT NULL AUTO_INCREMENT,
    username   VARCHAR(50)   NOT NULL,
    full_name  VARCHAR(100)  NOT NULL,
    email      VARCHAR(100)  NOT NULL,
    password   VARCHAR(255)  NOT NULL,          -- SHA-256 hex hash
    role       VARCHAR(20)   NOT NULL,          -- ROLE_ADMIN | ROLE_MANAGER | ROLE_EMPLOYEE
    emp_name   VARCHAR(100)  DEFAULT NULL,
    emp_code   VARCHAR(20)   DEFAULT NULL,
    status     VARCHAR(10)   NOT NULL DEFAULT 'Active',
    last_login DATETIME      DEFAULT NULL,
    CONSTRAINT pk_user       PRIMARY KEY (user_id),
    CONSTRAINT uq_username   UNIQUE (username),
    CONSTRAINT uq_user_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
--  4. tbl_projects
-- ============================================================
CREATE TABLE IF NOT EXISTS tbl_projects (
    project_id   INT            NOT NULL AUTO_INCREMENT,
    project_name VARCHAR(150)   NOT NULL,
    description  TEXT           DEFAULT NULL,
    client_name  VARCHAR(100)   NOT NULL,
    manager_name VARCHAR(100)   NOT NULL,
    start_date   VARCHAR(20)    NOT NULL,
    end_date     VARCHAR(20)    NOT NULL,
    budget       DECIMAL(15,2)  NOT NULL DEFAULT 0.00,
    status       VARCHAR(20)    NOT NULL DEFAULT 'Not Started',
    priority     VARCHAR(10)    NOT NULL DEFAULT 'Medium',
    CONSTRAINT pk_project      PRIMARY KEY (project_id),
    CONSTRAINT uq_project_name UNIQUE (project_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
--  5. tbl_tasks
-- ============================================================
CREATE TABLE IF NOT EXISTS tbl_tasks (
    task_id       INT          NOT NULL AUTO_INCREMENT,
    task_name     VARCHAR(150) NOT NULL,
    description   TEXT         DEFAULT NULL,
    project_name  VARCHAR(150) NOT NULL,
    assignee_name VARCHAR(100) NOT NULL,
    priority      VARCHAR(10)  NOT NULL DEFAULT 'Medium',
    status        VARCHAR(20)  NOT NULL DEFAULT 'Not Started',
    start_date    VARCHAR(20)  NOT NULL,
    due_date      VARCHAR(20)  NOT NULL,
    progress      INT          NOT NULL DEFAULT 0,
    CONSTRAINT pk_task PRIMARY KEY (task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
--  Sample seed data  (optional — remove if not needed)
-- ============================================================

-- Employees
INSERT INTO tbl_employees (emp_code, emp_name, email, mobile, gender, department, designation, joining_date, status) VALUES
('EMP1001', 'Amit Verma',   'amit.verma@example.com',   '9876543210', 'Male',   'Development', 'Senior Developer',  '2022-01-15', 'Active'),
('EMP1002', 'Neha Singh',   'neha.singh@example.com',   '9876543211', 'Female', 'Testing',     'QA Engineer',       '2022-03-10', 'Active'),
('EMP1003', 'Rajeev Nair',  'rajeev.nair@example.com',  '9876543212', 'Male',   'Development', 'Team Lead',         '2021-04-05', 'Active'),
('EMP1004', 'Priya Sharma', 'priya.sharma@example.com', '9876543213', 'Female', 'HR',          'HR Executive',      '2022-06-18', 'Active'),
('EMP1005', 'Sanjay Patel', 'sanjay.patel@example.com', '9876543214', 'Male',   'Design',      'UI/UX Designer',    '2022-08-22', 'Inactive'),
('EMP1006', 'Pooja Mehta',  'pooja.mehta@example.com',  '9876543215', 'Female', 'Testing',     'Test Engineer',     '2022-09-12', 'Active'),
('EMP1007', 'Vikas Kumar',  'vikas.kumar@example.com',  '9876543216', 'Male',   'Development', 'Junior Developer',  '2022-11-01', 'Active'),
('EMP1008', 'Anjali Reddy', 'anjali.reddy@example.com', '9876543217', 'Female', 'BA',          'Business Analyst',  '2022-12-15', 'Inactive');

-- Clients
INSERT INTO tbl_clients (client_name, company_name, contact_person, email, phone, country, status) VALUES
('Tech Solutions',  'Tech Solutions Pvt Ltd',   'Amit Verma',   'info@techsolutions.com',  '9876543210', 'India', 'Active'),
('Innovative Corp', 'Innovative Corporation',   'Neha Singh',   'contact@innovative.com',  '9876543211', 'India', 'Active'),
('FinServe Pvt Ltd','FinServe Pvt Ltd',          'Rajeev Nair',  'support@finserve.com',    '9876543212', 'India', 'Active'),
('Global Traders',  'Global Traders & Co.',     'Pooja Mehta',  'hello@globaltraders.com', '9876543213', 'UAE',   'Active'),
('HealthCare Ltd',  'HealthCare Limited',        'Sanjay Patel', 'info@healthcare.com',     '9876543214', 'India', 'Active'),
('EduSoft Systems', 'EduSoft Systems Pvt Ltd',  'Vikas Kumar',  'contact@edusoft.com',     '9876543215', 'India', 'Inactive'),
('BuildDreams Inc', 'BuildDreams Inc',           'Anjali Reddy', 'hello@builddreams.com',   '9876543216', 'USA',   'Active'),
('WebDigital',      'WebDigital Solutions',      'Rohit Sharma', 'info@webdigital.com',     '9876543217', 'India', 'Active');

-- Admin user  (password = "admin123"  →  SHA-256 hex)
INSERT INTO tbl_users (username, full_name, email, password, role, emp_name, emp_code, status) VALUES
('admin', 'Rahul Sharma', 'rahul.sharma@example.com',
 '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9',
 'ROLE_ADMIN', 'Rahul Sharma', 'EMP1001', 'Active');

-- Projects
INSERT INTO tbl_projects (project_name, description, client_name, manager_name, start_date, end_date, budget, status, priority) VALUES
('E-Commerce Platform',      'Online shopping web application', 'Tech Solutions',  'Amit Verma',  '2025-05-01', '2025-09-30', 1200000, 'In Progress', 'High'),
('Mobile Banking App',       'Android & iOS application',       'FinServe Pvt Ltd','Neha Singh',  '2025-04-15', '2025-10-15', 1850000, 'In Progress', 'High'),
('HR Management System',     'Employee management portal',      'Innovative Corp', 'Rajeev Nair', '2025-03-10', '2025-08-10', 800000,  'On Hold',     'Medium'),
('Inventory Management',     'Stock and inventory tracking',    'Global Traders',  'Pooja Mehta', '2025-01-05', '2025-07-05', 650000,  'In Progress', 'Medium'),
('Learning Management System','E-learning platform',            'EduSoft Systems', 'Vikas Kumar', '2025-02-20', '2025-08-20', 920000,  'Completed',   'Low');

-- Tasks
INSERT INTO tbl_tasks (task_name, description, project_name, assignee_name, priority, status, start_date, due_date, progress) VALUES
('Database Design',    'Design database schema',       'E-Commerce Platform',  'Amit Verma',  'High',   'In Progress', '2025-05-01', '2025-05-10', 60),
('Login Module',       'User authentication module',   'E-Commerce Platform',  'Neha Singh',  'High',   'In Progress', '2025-05-05', '2025-05-15', 40),
('Product Listing API','Develop product APIs',         'E-Commerce Platform',  'Rajeev Nair', 'Medium', 'On Hold',     '2025-05-08', '2025-05-20', 20),
('Payment Integration','Integrate Razorpay gateway',   'E-Commerce Platform',  'Pooja Mehta', 'High',   'Not Started', '2025-05-12', '2025-05-25', 0),
('User Dashboard',     'Create user dashboard',        'HR Management System', 'Vikas Kumar', 'Medium', 'In Progress', '2025-05-01', '2025-05-12', 70),
('Leave Approval Flow','Manager approval workflow',    'HR Management System', 'Anjali Reddy','Low',    'In Progress', '2025-05-03', '2025-05-18', 50),
('Reports Module',     'Generate attendance reports',  'HR Management System', 'Amit Verma',  'Low',    'Completed',   '2025-04-20', '2025-04-28', 100),
('Inventory API',      'Develop inventory APIs',       'Inventory Management', 'Neha Singh',  'Medium', 'Overdue',     '2025-04-25', '2025-05-05', 30);

-- ============================================================
--  Verify
-- ============================================================
SELECT 'tbl_employees' AS tbl, COUNT(*) AS rows FROM tbl_employees
UNION ALL
SELECT 'tbl_clients',  COUNT(*) FROM tbl_clients
UNION ALL
SELECT 'tbl_users',    COUNT(*) FROM tbl_users
UNION ALL
SELECT 'tbl_projects', COUNT(*) FROM tbl_projects
UNION ALL
SELECT 'tbl_tasks',    COUNT(*) FROM tbl_tasks;

-- ============================================================
--  6. tbl_project_team
-- ============================================================
CREATE TABLE IF NOT EXISTS tbl_project_team (
    team_id         INT          NOT NULL AUTO_INCREMENT,
    project_id      INT          NOT NULL,
    emp_id          INT          NOT NULL,
    role_in_project VARCHAR(50)  NOT NULL DEFAULT 'Developer',
    status          VARCHAR(20)  NOT NULL DEFAULT 'Active',
    CONSTRAINT pk_team  PRIMARY KEY (team_id),
    CONSTRAINT uq_team  UNIQUE (project_id, emp_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
--  7. tbl_activity_logs
-- ============================================================
CREATE TABLE IF NOT EXISTS tbl_activity_logs (
    log_id      INT           NOT NULL AUTO_INCREMENT,
    username    VARCHAR(50)   NOT NULL,
    full_name   VARCHAR(100)  NOT NULL,
    module      VARCHAR(50)   NOT NULL,
    action      VARCHAR(30)   NOT NULL,
    description TEXT          NOT NULL,
    ip_address  VARCHAR(45)   DEFAULT NULL,
    status      VARCHAR(10)   NOT NULL DEFAULT 'Success',
    created_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_log PRIMARY KEY (log_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
