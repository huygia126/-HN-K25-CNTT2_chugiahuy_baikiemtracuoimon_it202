DROP DATABASE IF EXISTS user;
CREATE DATABASE user;
USE user;

CREATE TABLE Customers (
    Customer_ID VARCHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Phone_Number VARCHAR(15) UNIQUE NOT NULL,
    Email VARCHAR(100) NOT NULL,
    Register_Date DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE Internet_Packages (
    Package_ID VARCHAR(5) PRIMARY KEY,
    Package_Name VARCHAR(100) NOT NULL UNIQUE,
    Max_Speed INT NOT NULL CHECK (Max_Speed > 0),
    Monthly_Fee DECIMAL(10,2) NOT NULL CHECK (Monthly_Fee > 0)
);

CREATE TABLE Subscriptions (
    Subscription_ID VARCHAR(10) PRIMARY KEY,
    Customer_ID VARCHAR(5) NOT NULL,
    Package_ID VARCHAR(5) NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Status VARCHAR(20) NOT NULL
	CHECK (Status IN ('Active', 'Expired', 'Cancelled')),

    CONSTRAINT fk_subscription_customer
	FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID),

    CONSTRAINT fk_subscription_package
	FOREIGN KEY (Package_ID) REFERENCES Internet_Packages(Package_ID),

    CONSTRAINT chk_subscription_date
	CHECK (End_Date > Start_Date)
);

CREATE TABLE Support_Tickets (
    Ticket_ID VARCHAR(10) PRIMARY KEY,
    Subscription_ID VARCHAR(10) NOT NULL,
    Created_Date DATE DEFAULT (CURRENT_DATE),
    Issue_Content VARCHAR(255) NOT NULL,
    Status VARCHAR(20) NOT NULL
        CHECK (Status IN ('Pending', 'Resolved', 'Rejected')),

    CONSTRAINT fk_ticket_subscription
	FOREIGN KEY (Subscription_ID) REFERENCES Subscriptions(Subscription_ID)
);

CREATE TABLE Ticket_Processing_Log (
    Log_ID VARCHAR(5) PRIMARY KEY,
    Ticket_ID VARCHAR(10) NOT NULL,
    Action_Detail VARCHAR(255) NOT NULL,
    Recorded_At DATETIME DEFAULT CURRENT_TIMESTAMP,
    Processor VARCHAR(50) NOT NULL,

    CONSTRAINT fk_log_ticket
	FOREIGN KEY (Ticket_ID) REFERENCES Support_Tickets(Ticket_ID)
       
);

INSERT INTO Customers
(Customer_ID, Full_Name, Phone_Number, Email, Register_Date)
VALUES
('C001', 'Nguyen Minh Quan', '0901112233', 'quan.nm@gmail.com', '2024-01-10'),
('C002', 'Tran Bao Chau', '0988777666', 'chau.tb@yahoo.com', '2024-04-15'),
('C003', 'Le Hoang Kiet', '0903334455', 'kiet.lh@gmail.com', '2025-03-20'),
('C004', 'Pham Gia Bao', '0355556677', 'bao.pg@outlook.com', '2025-09-01'),
('C005', 'Hoang Minh Thu', '0779998811', 'thu.hm@gmail.com', '2026-02-01');

 INSERT INTO Internet_Packages
(Package_ID, Package_Name, Max_Speed, Monthly_Fee)
VALUES
('PKG01', 'Fiber Basic', 100, 250000),
('PKG02', 'Fiber Premium', 300, 500000),
('PKG03', 'Fiber Business', 500, 1200000),
('PKG04', 'Gaming Ultra', 1000, 2000000),
('PKG05', 'Home Economy', 50, 180000);

INSERT INTO Subscriptions
(Subscription_ID, Customer_ID, Package_ID, Start_Date, End_Date, Status)
VALUES
('SUB101', 'C001', 'PKG01', '2024-01-10', '2025-01-10', 'Expired'),
('SUB102', 'C002', 'PKG02', '2024-04-15', '2026-04-15', 'Active'),
('SUB103', 'C003', 'PKG03', '2025-03-20', '2027-03-20', 'Active'),
('SUB104', 'C004', 'PKG05', '2025-09-01', '2026-09-01', 'Active'),
('SUB105', 'C005', 'PKG04', '2026-02-01', '2027-02-01', 'Active');

INSERT INTO Support_Tickets
(Ticket_ID, Subscription_ID, Created_Date, Issue_Content, Status)
VALUES
('TIC901', 'SUB102', '2024-06-01', 'Mat ket noi internet', 'Resolved'),
('TIC902', 'SUB103', '2025-05-10', 'Mang cham vao buoi toi', 'Pending'),
('TIC903', 'SUB101', '2024-11-15', 'Loi modem wifi', 'Resolved'),
('TIC904', 'SUB104', '2025-12-20', 'Khong vao duoc mang', 'Rejected'),
('TIC905', 'SUB105', '2026-03-05', 'Yeu cau nang cap modem', 'Pending');

INSERT INTO Ticket_Processing_Log
(Log_ID, Ticket_ID, Action_Detail, Recorded_At, Processor)
VALUES
('L001', 'TIC901', 'Da kiem tra duong truyen', '2024-06-01 09:00:00', 'Staff_01'),
('L002', 'TIC901', 'Hoan tat sua loi internet', '2024-06-01 14:00:00', 'Staff_01'),
('L003', 'TIC902', 'Dang xu ly toc do mang', '2025-05-11 10:30:00', 'Staff_02'),
('L004', 'TIC904', 'Tu choi ho tro do loi khach hang', '2025-12-21 15:00:00', 'Staff_03'),
('L005', 'TIC905', 'Da tiep nhan yeu cau nang cap', '2026-03-05 16:30:00', 'Staff_04');


-- 1. Tăng giá cước thêm 10%
-- cho các gói có tốc độ trên 300 Mbps
UPDATE Internet_Packages
SET Monthly_Fee = Monthly_Fee * 1.10
WHERE Max_Speed > 300;

-- 2. Xóa các nhật ký xử lý
-- trước ngày 2025-01-01
DELETE FROM Ticket_Processing_Log
WHERE Recorded_At < '2025-01-01';

-- PHẦN 2  
-- Câu 1
-- Liệt kê các đăng ký có trạng thái 'Active'
-- và ngày kết thúc trong năm 2027
SELECT *
FROM Subscriptions
WHERE Status = 'Active'
AND YEAR(End_Date) = 2027;

-- Câu 2
-- Lấy thông tin khách hàng có tên chứa 'Hoang'
-- và đăng ký từ năm 2025 trở lại đây

SELECT  Full_Name, Email
FROM Customers
WHERE Full_Name LIKE '%Hoang%'
    AND YEAR(Register_Date) >= 2025;

-- Câu 3
-- Sắp xếp Monthly_Fee giảm dần
-- bỏ qua 1 bản ghi đầu tiên
-- lấy 3 bản ghi tiếp theo

SELECT *
FROM Internet_Packages
ORDER BY Monthly_Fee DESC
LIMIT 3 OFFSET 1;



-- PHẦN 4: INDEX VÀ VIEW
-- Câu 1
-- Tạo Composite Index cho cột Status và Start_Date
CREATE INDEX idx_subscription_status_date
ON Subscriptions(Status, Start_Date);

-- Câu 2
-- Tạo View tổng hợp thông tin khách hàng
CREATE VIEW vw_customer_package_summary AS
SELECT
c.Full_Name AS Customer_Name,
COUNT(s.Subscription_ID) AS Total_Packages,
SUM(ip.Monthly_Fee) AS Total_Monthly_Fee
FROM Customers c

JOIN Subscriptions s
ON c.Customer_ID = s.Customer_ID

JOIN Internet_Packages ip
ON s.Package_ID = ip.Package_ID
WHERE s.Status = 'Active'
GROUP BY c.Customer_ID, c.Full_Name;



-- PHẦN 5: TRIGGER
-- Câu 1
-- Trigger tự động thêm log
-- khi trạng thái ticket chuyển sang 'Resolved'

DELIMITER $$

CREATE TRIGGER trg_after_ticket_resolved
AFTER UPDATE ON Support_Tickets
FOR EACH ROW
BEGIN
    IF NEW.Status = 'Resolved'
       AND OLD.Status <> 'Resolved' THEN

        INSERT INTO Ticket_Processing_Log
        (
            Log_ID,
            Ticket_ID,
            Action_Detail,
            Recorded_At,
            Processor
        )
        VALUES
        (
            CONCAT('L', FLOOR(RAND() * 10000)),
            NEW.Ticket_ID,
            'Issue resolved successfully',
            NOW(),
            'System'
        );

    END IF;
END $$

DELIMITER ;

-- Câu 2
-- Trigger ngăn xóa đăng ký
-- nếu trạng thái đang là 'Active'

DELIMITER $$
CREATE TRIGGER trg_prevent_delete_active_subscription
BEFORE DELETE ON Subscriptions
FOR EACH ROW
BEGIN
    IF OLD.Status = 'Active' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Cannot delete active subscription';

    END IF;
END $$
DELIMITER ;

 
	
 
 
 
 