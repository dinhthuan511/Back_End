-- Tạo database
USE master;
CREATE DATABASE SalesAppDB;
GO

USE SalesAppDB;
GO

-- Tạo bảng User
CREATE TABLE Users (
    UserID INT PRIMARY KEY IDENTITY(1,1),
    Username NVARCHAR(50) NOT NULL,
    PasswordHash NVARCHAR(255) NOT NULL,
    Email NVARCHAR(100) NOT NULL,
    PhoneNumber NVARCHAR(15),
    Address NVARCHAR(255),
    Role NVARCHAR(50) NOT NULL
);
GO

-- Tạo bảng Category
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName NVARCHAR(100) NOT NULL
);
GO

-- Tạo bảng Product
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName NVARCHAR(100) NOT NULL,
    BriefDescription NVARCHAR(255),
    FullDescription NVARCHAR(MAX),
    TechnicalSpecifications NVARCHAR(MAX),
    Price DECIMAL(18, 2) NOT NULL,
    ImageURL NVARCHAR(255),
    -- For Book
    Author NVARCHAR(255) NULL,
    Publisher NVARCHAR(255) NULL,
    ISBN NVARCHAR(50) NULL,
    Stock INT NOT NULL DEFAULT 0,
    -- end of for Book
    CategoryID INT,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);
GO

-- Tạo bảng Cart
CREATE TABLE Carts (
    CartID INT PRIMARY KEY IDENTITY(1,1),
    UserID INT,
    TotalPrice DECIMAL(18, 2) NOT NULL,
    Status NVARCHAR(50) NOT NULL,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO

-- Tạo bảng CartItem
CREATE TABLE CartItems (
    CartItemID INT PRIMARY KEY IDENTITY(1,1),
    CartID INT,
    ProductID INT,
    Quantity INT NOT NULL,
    Price DECIMAL(18, 2) NOT NULL,
    FOREIGN KEY (CartID) REFERENCES Carts(CartID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

-- Tạo bảng Order
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    CartID INT,
    UserID INT,
    PaymentMethod NVARCHAR(50) NOT NULL,
    BillingAddress NVARCHAR(255) NOT NULL,
    OrderStatus NVARCHAR(50) NOT NULL,
    OrderDate DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (CartID) REFERENCES Carts(CartID),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO

-- Tạo bảng Payment
CREATE TABLE Payments (
    PaymentID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT,
    Amount DECIMAL(18, 2) NOT NULL,
    PaymentDate DATETIME NOT NULL DEFAULT GETDATE(),
    PaymentStatus NVARCHAR(50) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);
GO

-- Tạo bảng Notification
CREATE TABLE Notifications (
    NotificationID INT PRIMARY KEY IDENTITY(1,1),
    UserID INT,
    Message NVARCHAR(255),
    IsRead BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO

-- Tạo bảng ChatMessage
CREATE TABLE ChatMessages (
    ChatMessageID INT PRIMARY KEY IDENTITY(1,1),
    UserID INT,
    Message NVARCHAR(MAX),
    SentAt DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO

-- Tạo bảng StoreLocation
CREATE TABLE StoreLocations (
    LocationID INT PRIMARY KEY IDENTITY(1,1),
    Latitude DECIMAL(9, 6) NOT NULL,
    Longitude DECIMAL(9, 6) NOT NULL,
    Address NVARCHAR(255) NOT NULL
);
GO

-- Sample data

-- ============================
-- Users
-- ============================
INSERT INTO Users (Username, PasswordHash, Email, PhoneNumber, Address, Role)
VALUES
('admin', 'hashed_password_admin', 'admin@salesapp.com', '0900000000', '123 Admin Street', 'admin'),
('john_doe', 'hashed_password_john', 'john@example.com', '0911111111', '456 John Street', 'customer'),
('jane_smith', 'hashed_password_jane', 'jane@example.com', '0922222222', '789 Jane Avenue', 'customer');
GO

-- ============================
-- Categories
-- ============================
INSERT INTO Categories (CategoryName)
VALUES
(N'Books'),
(N'Stationery'),
(N'Gifts'),
(N'Children Books');
GO

-- ============================
-- Products (Books + Stationery)
-- ============================
INSERT INTO Products
(ProductName, BriefDescription, FullDescription, TechnicalSpecifications, Price, ImageURL, Author, Publisher, ISBN, Stock, CategoryID)
VALUES
(N'The Great Gatsby', N'Classic novel by F. Scott Fitzgerald', N'Published in 1925, set in Jazz Age', N'Paperback, 180 pages', 150000, N'/images/gatsby.jpg', N'F. Scott Fitzgerald', N'Scribner', N'9780743273565', 100, 1),
(N'Atomic Habits', N'Bestseller self-help book', N'Learn how habits work and how to build good ones.', N'Hardcover, 320 pages', 220000, N'/images/atomic.jpg', N'James Clear', N'Avery', N'9780735211292', 50, 1),
(N'Pencil HB', N'High-quality HB pencil', N'Ideal for writing and drawing', N'Length: 19 cm', 5000, N'/images/pencil.jpg', NULL, NULL, NULL, 500, 2),
(N'Notebook A5', N'Ruled notebook', N'100 pages, A5 size', N'A5, 80 gsm paper', 25000, N'/images/notebook.jpg', NULL, NULL, NULL, 200, 2),
(N'Harry Potter and the Philosopher''s Stone', N'Fantasy novel', N'First book in the Harry Potter series', N'Paperback, 332 pages', 180000, N'/images/hp1.jpg', N'J.K. Rowling', N'Bloomsbury', N'9780747532699', 80, 4);
GO

-- ============================
-- Carts (Active and Completed)
-- ============================
INSERT INTO Carts (UserID, TotalPrice, Status)
VALUES
(2, 0, N'active'),          -- John Doe's active cart
(3, 0, N'active'),          -- Jane's active cart
(2, 370000, N'completed');  -- John's completed cart (for test)
GO

-- ============================
-- CartItems
-- ============================
-- CartID 1: John's active cart
INSERT INTO CartItems (CartID, ProductID, Quantity, Price)
VALUES
(1, 1, 1, 150000),  -- Gatsby x1
(1, 3, 2, 10000);   -- Pencil x2

-- CartID 2: Jane's active cart
INSERT INTO CartItems (CartID, ProductID, Quantity, Price)
VALUES
(2, 2, 1, 220000),  -- Atomic Habits x1
(2, 4, 3, 75000);   -- Notebook x3

-- CartID 3: John's completed order
INSERT INTO CartItems (CartID, ProductID, Quantity, Price)
VALUES
(3, 5, 2, 360000),  -- Harry Potter x2
(3, 3, 2, 10000);   -- Pencil x2
GO

-- ============================
-- Orders
-- ============================
INSERT INTO Orders (CartID, UserID, PaymentMethod, BillingAddress, OrderStatus)
VALUES
(3, 2, N'VNPay', N'456 John Street', N'shipped');
GO

-- ============================
-- Payments
-- ============================
INSERT INTO Payments (OrderID, Amount, PaymentStatus)
VALUES
(1, 370000, N'Paid');
GO

-- ============================
-- Notifications
-- ============================
INSERT INTO Notifications (UserID, Message, IsRead)
VALUES
(2, N'Your order #1 has been shipped!', 0),
(3, N'Atomic Habits is back in stock!', 0);
GO

-- ============================
--  ChatMessages
-- ============================
INSERT INTO ChatMessages (UserID, Message)
VALUES
(2, N'Hi, when will my order arrive?'),
(1, N'Hello John, your order is on the way!'),
(3, N'Can you recommend good study notebooks?');
GO

-- ============================
--  StoreLocations
-- ============================
INSERT INTO StoreLocations (Latitude, Longitude, Address)
VALUES
(10.762622, 106.660172, N'Fahasa Ho Chi Minh Store'),
(21.028511, 105.804817, N'Fahasa Hanoi Store');
GO