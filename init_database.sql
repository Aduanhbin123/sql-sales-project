-- ============================================================
-- init_database.sql
-- Tạo CSDL, bảng và dữ liệu mẫu cho hệ thống bán hàng
-- Chạy file này sau khi SQL Server khởi động xong
-- ============================================================

-- 1. Tạo database mới tên SalesDB
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'SalesDB')
BEGIN
    CREATE DATABASE SalesDB;
    PRINT '✅ Đã tạo database SalesDB';
END
GO

-- Chuyển sang dùng SalesDB
USE SalesDB;
GO

-- ============================================================
-- 2. Tạo bảng Categories (Danh mục sản phẩm)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Categories' AND xtype='U')
BEGIN
    CREATE TABLE Categories (
        CategoryID   INT PRIMARY KEY IDENTITY(1,1),  -- Tự tăng ID
        CategoryName NVARCHAR(100) NOT NULL,           -- Tên danh mục
        Description  NVARCHAR(255)                     -- Mô tả
    );
    PRINT '✅ Đã tạo bảng Categories';
END
GO

-- ============================================================
-- 3. Tạo bảng Products (Sản phẩm)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Products' AND xtype='U')
BEGIN
    CREATE TABLE Products (
        ProductID    INT PRIMARY KEY IDENTITY(1,1),   -- ID sản phẩm tự tăng
        ProductName  NVARCHAR(200) NOT NULL,            -- Tên sản phẩm
        CategoryID   INT FOREIGN KEY REFERENCES Categories(CategoryID),  -- Khóa ngoại → Categories
        Price        DECIMAL(10, 2) NOT NULL,           -- Giá bán (2 chữ số thập phân)
        Stock        INT DEFAULT 0,                     -- Số lượng tồn kho
        CreatedAt    DATETIME DEFAULT GETDATE()         -- Ngày tạo (mặc định = hiện tại)
    );
    PRINT '✅ Đã tạo bảng Products';
END
GO

-- ============================================================
-- 4. Tạo bảng Customers (Khách hàng)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Customers' AND xtype='U')
BEGIN
    CREATE TABLE Customers (
        CustomerID   INT PRIMARY KEY IDENTITY(1,1),
        FullName     NVARCHAR(200) NOT NULL,
        Email        NVARCHAR(200) UNIQUE,
        Phone        NVARCHAR(20),
        City         NVARCHAR(100),
        CreatedAt    DATETIME DEFAULT GETDATE()
    );
    PRINT '✅ Đã tạo bảng Customers';
END
GO

-- ============================================================
-- 5. Tạo bảng Orders (Đơn hàng)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Orders' AND xtype='U')
BEGIN
    CREATE TABLE Orders (
        OrderID      INT PRIMARY KEY IDENTITY(1,1),
        CustomerID   INT FOREIGN KEY REFERENCES Customers(CustomerID),
        OrderDate    DATETIME DEFAULT GETDATE(),
        TotalAmount  DECIMAL(12, 2),
        Status       NVARCHAR(50) DEFAULT 'Pending',   -- Trạng thái: Pending/Completed/Cancelled
        PaymentMethod NVARCHAR(50)                      -- COD, Credit Card, Bank Transfer
    );
    PRINT '✅ Đã tạo bảng Orders';
END
GO

-- ============================================================
-- 6. Tạo bảng OrderItems (Chi tiết đơn hàng)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='OrderItems' AND xtype='U')
BEGIN
    CREATE TABLE OrderItems (
        ItemID      INT PRIMARY KEY IDENTITY(1,1),
        OrderID     INT FOREIGN KEY REFERENCES Orders(OrderID),
        ProductID   INT FOREIGN KEY REFERENCES Products(ProductID),
        Quantity    INT NOT NULL,
        UnitPrice   DECIMAL(10, 2) NOT NULL            -- Giá tại thời điểm mua
    );
    PRINT '✅ Đã tạo bảng OrderItems';
END
GO

-- ============================================================
-- 7. Chèn dữ liệu mẫu - Categories
-- ============================================================
IF NOT EXISTS (SELECT TOP 1 * FROM Categories)
BEGIN
    INSERT INTO Categories (CategoryName, Description) VALUES
    (N'Điện thoại',     N'Điện thoại thông minh và phụ kiện'),
    (N'Laptop',         N'Máy tính xách tay các loại'),
    (N'Tablet',         N'Máy tính bảng'),
    (N'Phụ kiện',       N'Tai nghe, sạc, cáp...'),
    (N'Đồng hồ thông minh', N'Smartwatch và wearables');
    PRINT '✅ Đã thêm dữ liệu Categories';
END
GO

-- ============================================================
-- 8. Chèn dữ liệu mẫu - Products
-- ============================================================
IF NOT EXISTS (SELECT TOP 1 * FROM Products)
BEGIN
    INSERT INTO Products (ProductName, CategoryID, Price, Stock) VALUES
    (N'iPhone 15 Pro Max',       1, 29990000, 50),
    (N'Samsung Galaxy S24 Ultra',1, 26990000, 45),
    (N'Xiaomi 14 Ultra',         1, 18990000, 60),
    (N'OPPO Find X7',            1, 15990000, 55),
    (N'MacBook Pro M3 14"',      2, 52990000, 20),
    (N'Dell XPS 15',             2, 42990000, 25),
    (N'Asus ZenBook 14',         2, 28990000, 35),
    (N'HP Pavilion 15',          2, 18990000, 40),
    (N'iPad Pro M2 11"',         3, 23990000, 30),
    (N'Samsung Galaxy Tab S9',   3, 19990000, 28),
    (N'Xiaomi Pad 6 Pro',        3,  8990000, 50),
    (N'AirPods Pro 2',           4,  6490000, 80),
    (N'Samsung Galaxy Buds2 Pro',4,  4490000, 70),
    (N'Sạc nhanh 65W Anker',     4,   890000,120),
    (N'Apple Watch Series 9',    5, 11990000, 40),
    (N'Samsung Galaxy Watch 6',  5,  7990000, 45),
    (N'Garmin Forerunner 265',   5,  8490000, 25);
    PRINT '✅ Đã thêm dữ liệu Products';
END
GO

-- ============================================================
-- 9. Chèn dữ liệu mẫu - Customers (30 khách hàng)
-- ============================================================
IF NOT EXISTS (SELECT TOP 1 * FROM Customers)
BEGIN
    INSERT INTO Customers (FullName, Email, Phone, City) VALUES
    (N'Nguyễn Văn An',      'an.nguyen@email.com',     '0901234567', N'TP.HCM'),
    (N'Trần Thị Bình',      'binh.tran@email.com',     '0912345678', N'Hà Nội'),
    (N'Lê Văn Cường',       'cuong.le@email.com',      '0923456789', N'Đà Nẵng'),
    (N'Phạm Thị Dung',      'dung.pham@email.com',     '0934567890', N'TP.HCM'),
    (N'Hoàng Văn Em',       'em.hoang@email.com',      '0945678901', N'Cần Thơ'),
    (N'Ngô Thị Fương',      'fuong.ngo@email.com',     '0956789012', N'Hà Nội'),
    (N'Đặng Văn Giang',     'giang.dang@email.com',    '0967890123', N'TP.HCM'),
    (N'Bùi Thị Hoa',        'hoa.bui@email.com',       '0978901234', N'Hải Phòng'),
    (N'Vũ Văn Inh',         'inh.vu@email.com',        '0989012345', N'Đà Nẵng'),
    (N'Đỗ Thị Kim',         'kim.do@email.com',        '0990123456', N'TP.HCM'),
    (N'Trịnh Văn Long',     'long.trinh@email.com',    '0901111111', N'Hà Nội'),
    (N'Lý Thị Mai',         'mai.ly@email.com',        '0912222222', N'TP.HCM'),
    (N'Phan Văn Nam',       'nam.phan@email.com',      '0923333333', N'Cần Thơ'),
    (N'Huỳnh Thị Oanh',     'oanh.huynh@email.com',   '0934444444', N'TP.HCM'),
    (N'Cao Văn Phong',      'phong.cao@email.com',     '0945555555', N'Hà Nội'),
    (N'Đinh Thị Quỳnh',     'quynh.dinh@email.com',   '0956666666', N'Đà Nẵng'),
    (N'Mai Văn Rạng',       'rang.mai@email.com',      '0967777777', N'TP.HCM'),
    (N'Lâm Thị Sương',      'suong.lam@email.com',    '0978888888', N'Hải Phòng'),
    (N'Tống Văn Thắng',     'thang.tong@email.com',   '0989999999', N'TP.HCM'),
    (N'Dương Thị Uyên',     'uyen.duong@email.com',   '0901010101', N'Hà Nội'),
    (N'Trương Văn Vinh',    'vinh.truong@email.com',  '0912020202', N'TP.HCM'),
    (N'Hồ Thị Xuân',        'xuan.ho@email.com',       '0923030303', N'Đà Nẵng'),
    (N'Nguyễn Văn Yên',     'yen.nguyen2@email.com',  '0934040404', N'Cần Thơ'),
    (N'Trần Thị Zara',      'zara.tran@email.com',     '0945050505', N'TP.HCM'),
    (N'Lê Thị Ảnh',         'anh.le@email.com',        '0956060606', N'Hà Nội'),
    (N'Phạm Văn Bảo',       'bao.pham@email.com',      '0967070707', N'TP.HCM'),
    (N'Hoàng Thị Châu',     'chau.hoang@email.com',   '0978080808', N'Hải Phòng'),
    (N'Ngô Văn Dũng',       'dung.ngo@email.com',      '0989090909', N'TP.HCM'),
    (N'Đặng Thị Ế',         'e.dang@email.com',        '0901111222', N'Đà Nẵng'),
    (N'Bùi Văn Phú',        'phu.bui@email.com',       '0912222333', N'Hà Nội');
    PRINT '✅ Đã thêm 30 khách hàng';
END
GO

-- ============================================================
-- 10. Chèn dữ liệu mẫu - Orders và OrderItems
-- Script tạo 80 đơn hàng trong 12 tháng qua
-- ============================================================
IF NOT EXISTS (SELECT TOP 1 * FROM Orders)
BEGIN
    -- Tạo đơn hàng với nhiều thời điểm khác nhau
    DECLARE @i INT = 1;
    DECLARE @custID INT, @status NVARCHAR(50), @payment NVARCHAR(50);
    DECLARE @orderDate DATETIME;
    DECLARE @orderID INT;
    DECLARE @prod1 INT, @prod2 INT, @qty1 INT, @qty2 INT;
    DECLARE @price1 DECIMAL(10,2), @price2 DECIMAL(10,2);
    DECLARE @total DECIMAL(12,2);

    WHILE @i <= 80
    BEGIN
        -- Chọn ngẫu nhiên trong 365 ngày qua
        SET @orderDate = DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 365, GETDATE());
        SET @custID    = (@i % 30) + 1;

        -- Status theo tỉ lệ thực tế
        SET @status = CASE (@i % 10)
            WHEN 0 THEN 'Cancelled'
            WHEN 1 THEN 'Pending'
            ELSE 'Completed'
        END;

        -- Phương thức thanh toán
        SET @payment = CASE (@i % 4)
            WHEN 0 THEN 'COD'
            WHEN 1 THEN 'Credit Card'
            WHEN 2 THEN 'Bank Transfer'
            ELSE 'MoMo'
        END;

        -- Sản phẩm và số lượng ngẫu nhiên
        SET @prod1 = (@i % 17) + 1;
        SET @prod2 = ((@i + 5) % 17) + 1;
        SET @qty1  = (@i % 3) + 1;
        SET @qty2  = (@i % 2) + 1;

        SELECT @price1 = Price FROM Products WHERE ProductID = @prod1;
        SELECT @price2 = Price FROM Products WHERE ProductID = @prod2;
        SET @total = @price1 * @qty1 + @price2 * @qty2;

        INSERT INTO Orders (CustomerID, OrderDate, TotalAmount, Status, PaymentMethod)
        VALUES (@custID, @orderDate, @total, @status, @payment);

        SET @orderID = SCOPE_IDENTITY();

        INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice)
        VALUES (@orderID, @prod1, @qty1, @price1);

        IF @prod1 != @prod2
            INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice)
            VALUES (@orderID, @prod2, @qty2, @price2);

        SET @i = @i + 1;
    END
    PRINT '✅ Đã tạo 80 đơn hàng với chi tiết';
END
GO

-- Kiểm tra kết quả
SELECT 'Categories' AS TableName, COUNT(*) AS Records FROM Categories UNION ALL
SELECT 'Products',  COUNT(*) FROM Products  UNION ALL
SELECT 'Customers', COUNT(*) FROM Customers UNION ALL
SELECT 'Orders',    COUNT(*) FROM Orders    UNION ALL
SELECT 'OrderItems',COUNT(*) FROM OrderItems;
GO
