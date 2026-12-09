CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    department VARCHAR(100),
    salary NUMERIC(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO employees (name, email, department, salary)
VALUES
('Rahul Sharma', 'rahul@example.com', 'IT', 45000),
('Priya Singh', 'priya@example.com', 'HR', 40000),
('Amit Kumar', 'amit@example.com', 'Finance', 50000);
