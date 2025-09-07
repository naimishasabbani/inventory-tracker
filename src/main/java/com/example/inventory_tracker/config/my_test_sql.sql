-- Create the inventory management database
CREATE DATABASE IF NOT EXISTS inventory_management 
DEFAULT CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE inventory_management;

-- Create Location table
CREATE TABLE location (
    location_id INT PRIMARY KEY AUTO_INCREMENT,
    location_name VARCHAR(100) NOT NULL,
    location_code VARCHAR(20) UNIQUE NOT NULL,
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100),
    warehouse_type ENUM('MAIN', 'BRANCH', 'STORAGE') DEFAULT 'MAIN',
    capacity INT DEFAULT 0,
    manager_name VARCHAR(100),
    phone_number VARCHAR(20),
    email VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create Users table
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    role ENUM('ADMIN', 'MANAGER', 'EMPLOYEE', 'VIEWER') DEFAULT 'EMPLOYEE',
    location_id INT,
    phone_number VARCHAR(20),
    hire_date DATE,
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (location_id) REFERENCES location(location_id) ON DELETE SET NULL
);

-- Create Products table
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_code VARCHAR(50) UNIQUE NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(100),
    brand VARCHAR(100),
    unit_of_measure VARCHAR(20) DEFAULT 'PCS',
    cost_price DECIMAL(10, 2) DEFAULT 0.00,
    selling_price DECIMAL(10, 2) DEFAULT 0.00,
    minimum_stock_level INT DEFAULT 0,
    maximum_stock_level INT DEFAULT 0,
    reorder_point INT DEFAULT 0,
    supplier_name VARCHAR(100),
    supplier_contact VARCHAR(100),
    barcode VARCHAR(100),
    weight DECIMAL(8, 2),
    dimensions VARCHAR(50),
    expiry_tracking BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE SET NULL
);

-- Create Transactions table
CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    transaction_type ENUM('IN', 'OUT', 'TRANSFER', 'ADJUSTMENT') NOT NULL,
    transaction_reference VARCHAR(100),
    product_id INT NOT NULL,
    location_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_cost DECIMAL(10, 2) DEFAULT 0.00,
    total_value DECIMAL(12, 2) DEFAULT 0.00,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expiry_date DATE NULL,
    batch_number VARCHAR(50),
    supplier_name VARCHAR(100),
    customer_name VARCHAR(100),
    notes TEXT,
    performed_by INT NOT NULL,
    approved_by INT NULL,
    status ENUM('PENDING', 'APPROVED', 'REJECTED', 'COMPLETED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (location_id) REFERENCES location(location_id) ON DELETE CASCADE,
    FOREIGN KEY (performed_by) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (approved_by) REFERENCES users(user_id) ON DELETE SET NULL
);

-- Create Inventory view for current stock levels
CREATE VIEW current_inventory AS
SELECT 
    p.product_id,
    p.product_code,
    p.product_name,
    l.location_id,
    l.location_name,
    COALESCE(SUM(
        CASE 
            WHEN t.transaction_type IN ('IN', 'ADJUSTMENT') THEN t.quantity
            WHEN t.transaction_type IN ('OUT', 'TRANSFER') THEN -t.quantity
            ELSE 0
        END
    ), 0) AS current_stock,
    p.minimum_stock_level,
    p.reorder_point,
    CASE 
        WHEN COALESCE(SUM(
            CASE 
                WHEN t.transaction_type IN ('IN', 'ADJUSTMENT') THEN t.quantity
                WHEN t.transaction_type IN ('OUT', 'TRANSFER') THEN -t.quantity
                ELSE 0
            END
        ), 0) <= p.minimum_stock_level THEN 'LOW_STOCK'
        WHEN COALESCE(SUM(
            CASE 
                WHEN t.transaction_type IN ('IN', 'ADJUSTMENT') THEN t.quantity
                WHEN t.transaction_type IN ('OUT', 'TRANSFER') THEN -t.quantity
                ELSE 0
            END
        ), 0) <= p.reorder_point THEN 'REORDER_NEEDED'
        ELSE 'SUFFICIENT'
    END AS stock_status
FROM products p
CROSS JOIN location l
LEFT JOIN transactions t ON p.product_id = t.product_id 
    AND l.location_id = t.location_id 
    AND t.status = 'COMPLETED'
WHERE p.is_active = TRUE AND l.is_active = TRUE
GROUP BY p.product_id, p.product_code, p.product_name, l.location_id, l.location_name, 
         p.minimum_stock_level, p.reorder_point;

-- Create indexes for better performance
CREATE INDEX idx_products_code ON products(product_code);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_transactions_date ON transactions(transaction_date);
CREATE INDEX idx_transactions_type ON transactions(transaction_type);
CREATE INDEX idx_transactions_product ON transactions(product_id);
CREATE INDEX idx_transactions_location ON transactions(location_id);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_location_code ON location(location_code);

-- Insert sample data
INSERT INTO location (location_name, location_code, address, city, state, country, warehouse_type) VALUES
('Main Warehouse', 'WH001', '123 Industrial Ave', 'Hyderabad', 'Telangana', 'India', 'MAIN'),
('Branch Store', 'BR001', '456 Commercial St', 'Hyderabad', 'Telangana', 'India', 'BRANCH');

INSERT INTO users (username, email, password_hash, first_name, last_name, role, location_id) VALUES
('admin', 'admin@company.com', '$2y$10$example_hash', 'System', 'Administrator', 'ADMIN', 1),
('manager1', 'manager@company.com', '$2y$10$example_hash', 'John', 'Manager', 'MANAGER', 1);

INSERT INTO products (product_code, product_name, description, category, cost_price, selling_price, minimum_stock_level, reorder_point, created_by) VALUES
('PROD001', 'Sample Product 1', 'Description for product 1', 'Electronics', 100.00, 150.00, 10, 20, 1),
('PROD002', 'Sample Product 2', 'Description for product 2', 'Accessories', 50.00, 75.00, 5, 15, 1);
