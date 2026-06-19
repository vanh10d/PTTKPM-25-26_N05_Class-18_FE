-- =============================================
-- DATABASE HOÀN CHỈNH CHO DỰ ÁN E-COMMERCE THIẾT BỊ ĐIỆN TỬ
-- PTTKPM25-26_ClassN05_Nhom18
-- =============================================

DROP DATABASE IF EXISTS databaseshop;
CREATE DATABASE databaseshop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE databaseshop;

-- =============================================
-- BẢNG USERS (Khách hàng + Admin)
-- =============================================
CREATE TABLE users (
    user_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    role ENUM('admin', 'customer') DEFAULT 'customer',
    email_verified_at TIMESTAMP NULL,
    remember_token VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- =============================================
-- BẢNG CATEGORIES
-- =============================================
CREATE TABLE categories (
    category_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- =============================================
-- BẢNG SUPPLIERS (Nhà cung cấp)
-- =============================================
CREATE TABLE suppliers (
    supplier_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(255),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- =============================================
-- BẢNG PRODUCTS
-- =============================================
CREATE TABLE products (
    product_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(15,2) NOT NULL DEFAULT 0,
    quantity INT NOT NULL DEFAULT 0,
    brand VARCHAR(100),
    warranty INT DEFAULT 12, -- tháng
    rating DECIMAL(3,2) DEFAULT 0,
    category_id VARCHAR(20),
    supplier_id VARCHAR(20),
    image VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE SET NULL,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE SET NULL
);

-- =============================================
-- BẢNG DISCOUNTS (Khuyến mãi)
-- =============================================
CREATE TABLE discounts (
    discount_id VARCHAR(20) PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    type ENUM('percent', 'amount') NOT NULL,
    value DECIMAL(15,2) NOT NULL,
    status ENUM('Đang diễn ra', 'Tạm dừng', 'Đã kết thúc') DEFAULT 'Đang diễn ra',
    start_date DATETIME,
    end_date DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- =============================================
-- BẢNG CARTS (Giỏ hàng)
-- =============================================
CREATE TABLE carts (
    cart_id VARCHAR(20) PRIMARY KEY,
    user_id VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- =============================================
-- BẢNG CART_ITEMS
-- =============================================
CREATE TABLE cart_items (
    cart_item_id VARCHAR(20) PRIMARY KEY,
    cart_id VARCHAR(20) NOT NULL,
    product_id VARCHAR(20) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (cart_id) REFERENCES carts(cart_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- =============================================
-- BẢNG ORDERS (Đơn hàng)
-- =============================================
CREATE TABLE orders (
    order_id VARCHAR(20) PRIMARY KEY,
    user_id VARCHAR(20) NOT NULL,
    total_amount DECIMAL(15,2) NOT NULL DEFAULT 0,
    status ENUM('Chờ xử lý', 'Đang xử lý', 'Đang giao', 'Đã giao', 'Hoàn tất', 'Đã hủy') DEFAULT 'Chờ xử lý',
    payment_status ENUM('Chưa thanh toán', 'Đã thanh toán', 'Hoàn tiền') DEFAULT 'Chưa thanh toán',
    shipping_address TEXT,
    note TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- =============================================
-- BẢNG ORDER_ITEMS
-- =============================================
CREATE TABLE order_items (
    order_item_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    product_id VARCHAR(20) NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(15,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- =============================================
-- BẢNG PAYMENTS (Thanh toán)
-- =============================================
CREATE TABLE payments (
    payment_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    method ENUM('COD', 'Banking', 'Momo', 'VNPay') DEFAULT 'COD',
    status ENUM('Chưa thanh toán', 'Đã thanh toán', 'Hoàn tiền') DEFAULT 'Chưa thanh toán',
    transaction_id VARCHAR(100),
    paid_at DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- =============================================
-- BẢNG RETURNS (Đổi trả)
-- =============================================
CREATE TABLE returns (
    return_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    reason TEXT,
    status ENUM('Chờ xử lý', 'Đã duyệt', 'Đã từ chối', 'Hoàn tất') DEFAULT 'Chờ xử lý',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- =============================================
-- BẢNG WARRANTIES (Bảo hành)
-- =============================================
CREATE TABLE warranties (
    warranty_id VARCHAR(20) PRIMARY KEY,
    product_id VARCHAR(20) NOT NULL,
    order_id VARCHAR(20),
    customer_id VARCHAR(20),
    start_date DATE,
    end_date DATE,
    status ENUM('Còn hạn', 'Hết hạn', 'Đã bảo hành') DEFAULT 'Còn hạn',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE SET NULL,
    FOREIGN KEY (customer_id) REFERENCES users(user_id) ON DELETE SET NULL
);

-- =============================================
-- BẢNG SUPPORT_TICKETS (Hỗ trợ khách hàng)
-- =============================================
CREATE TABLE support_tickets (
    ticket_id VARCHAR(20) PRIMARY KEY,
    user_id VARCHAR(20) NOT NULL,
    subject VARCHAR(255) NOT NULL,
    status ENUM('Mới', 'Đang xử lý', 'Đã đóng') DEFAULT 'Mới',
    priority ENUM('Thấp', 'Trung bình', 'Cao') DEFAULT 'Trung bình',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- =============================================
-- BẢNG SUPPORT_MESSAGES
-- =============================================
CREATE TABLE support_messages (
    message_id VARCHAR(20) PRIMARY KEY,
    ticket_id VARCHAR(20) NOT NULL,
    sender_id VARCHAR(20) NOT NULL,
    message TEXT NOT NULL,
    is_admin BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ticket_id) REFERENCES support_tickets(ticket_id) ON DELETE CASCADE,
    FOREIGN KEY (sender_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- =============================================
-- BẢNG IMPORT_BATCHES (Nhập hàng)
-- =============================================
CREATE TABLE import_batches (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    batch_id VARCHAR(50) UNIQUE,
    supplier_id VARCHAR(20),
    product_id VARCHAR(20),
    quantity INT NOT NULL,
    price DECIMAL(15,2) NOT NULL,
    total_value DECIMAL(15,2) NOT NULL,
    status ENUM('Chờ xử lý', 'Hoàn thành', 'Đã hủy') DEFAULT 'Chờ xử lý',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE SET NULL,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE SET NULL
);

-- =============================================
-- BẢNG PRODUCT_REVIEWS (Đánh giá sản phẩm)
-- =============================================
CREATE TABLE product_reviews (
    review_id VARCHAR(20) PRIMARY KEY,
    product_id VARCHAR(20) NOT NULL,
    user_id VARCHAR(20) NOT NULL,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- =============================================
-- INDEXES ĐỂ TỐI ƯU HIỆU NĂNG
-- =============================================
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_supplier ON products(supplier_id);
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_cart_items_cart ON cart_items(cart_id);
CREATE INDEX idx_import_batches_status ON import_batches(status);

-- =============================================
-- DỮ LIỆU MẪU (SEED DATA)
-- =============================================

-- Admin user
INSERT INTO users (user_id, name, email, password, role) VALUES 
('AD_001', 'Admin Hệ Thống', 'admin@shop.com', '$2y$12$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin');

-- Customer mẫu
INSERT INTO users (user_id, name, email, password, role, phone, address) VALUES 
('KH_001', 'Nguyễn Văn A', 'customer@example.com', '$2y$12$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'customer', '0901234567', '123 Đường ABC, Quận 1, TP.HCM');

-- Categories
INSERT INTO categories (category_id, name, description) VALUES 
('CAT_001', 'Điện thoại di động', 'Các loại smartphone mới nhất'),
('CAT_002', 'Laptop', 'Laptop văn phòng và gaming'),
('CAT_003', 'Phụ kiện', 'Tai nghe, sạc, ốp lưng...'),
('CAT_004', 'Máy tính bảng', 'Tablet các hãng');

-- Suppliers
INSERT INTO suppliers (supplier_id, name, phone, email) VALUES 
('SUP_001', 'Công ty TNHH FPT Trading', '02812345678', 'contact@fpt.com'),
('SUP_002', 'The Gioi Di Dong', '02898765432', 'info@thegioididong.com');

-- Products mẫu
INSERT INTO products (product_id, name, price, quantity, brand, warranty, category_id, supplier_id) VALUES 
('PRD_001', 'iPhone 15 Pro Max 256GB', 28990000, 50, 'Apple', 12, 'CAT_001', 'SUP_001'),
('PRD_002', 'Samsung Galaxy S24 Ultra', 26990000, 40, 'Samsung', 12, 'CAT_001', 'SUP_001'),
('PRD_003', 'MacBook Air M3 13 inch', 24990000, 30, 'Apple', 12, 'CAT_002', 'SUP_002'),
('PRD_004', 'Dell XPS 14', 32990000, 25, 'Dell', 12, 'CAT_002', 'SUP_002'),
('PRD_005', 'Tai nghe AirPods Pro 2', 5990000, 100, 'Apple', 12, 'CAT_003', 'SUP_001');

-- Discounts
INSERT INTO discounts (discount_id, code, type, value, status, start_date, end_date) VALUES 
('DIS_001', 'SALE10', 'percent', 10, 'Đang diễn ra', NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY)),
('DIS_002', 'GIAM500K', 'amount', 500000, 'Đang diễn ra', NOW(), DATE_ADD(NOW(), INTERVAL 15 DAY));

-- Import batch mẫu
INSERT INTO import_batches (batch_id, supplier_id, product_id, quantity, price, total_value, status) VALUES 
('IMP_202406_001', 'SUP_001', 'PRD_001', 20, 25000000, 500000000, 'Hoàn thành');

COMMIT;

-- =============================================
-- HƯỚNG DẪN SỬ DỤNG
-- =============================================
-- 1. Import file này vào MySQL (phpMyAdmin hoặc mysql command)
-- 2. Hoặc chạy: mysql -u root -p < database_complete.sql
-- 3. Sau đó chạy: php artisan migrate:fresh --seed (nếu muốn dùng migration gốc)
-- =============================================