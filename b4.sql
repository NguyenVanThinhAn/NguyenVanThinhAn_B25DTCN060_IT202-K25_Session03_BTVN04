SET SQL_SAFE_UPDATES = 0; -- Tắt safe mode
-- DROP DATABASE ORDER_MANAGEMENT;
CREATE DATABASE ORDER_MANAGEMENT;

USE ORDER_MANAGEMENT;

-- 1. Cấu trúc bảng đơn hàng hiện tại
CREATE TABLE ORDERS (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerName VARCHAR(100),
    OrderDate DATETIME,
    TotalAmount DECIMAL(18, 2),
    Status VARCHAR(20), -- 'Completed', 'Canceled', 'Pending'
    -- Giải pháp Soft Delete thường yêu cầu thêm cột này:
    IsDeleted BIT DEFAULT 0
);

-- 2. Dữ liệu thực tế: Hỗn hợp đơn hàng thành công và đơn hàng bị hủy
INSERT INTO ORDERS (CustomerName, OrderDate, TotalAmount, Status) VALUES
('Nguyễn Văn A', '2023-01-10', 500000, 'Completed'),
('Khách hàng vãng lai', '2023-02-15', 1200000, 'Canceled'), -- "Rác" cần xử lý
('Trần Thị B', '2023-05-20', 300000, 'Canceled'),           -- "Rác" cần xử lý
('Lê Văn C', '2024-01-05', 850000, 'Completed');

-- 3. Vấn đề truy vấn chậm:
-- Mỗi khi tìm đơn hàng "Sống", hệ thống vẫn phải quét qua đống đơn "Hủy"
-- SELECT * FROM ORDERS WHERE Status = 'Completed';

-- Solution 1(dùng solution này): Gán cờ xóa mềm cho các sản phẩm bị từ chối. Vì sao lại tối ưu: Vì sau này mở rộng sẽ dễ hơn, chỉ cần check 1 cờ. Nếu có thêm các status như "offline,banned" thì có thể quy chung về 1 cờ duy nhất.
-- Solution 2: Tách Canceled vào bảng riêng và xóa cứng ở bảng gốc. Đánh đổi dữ liệu để lấy hiệu năng.
-- Tóm lại về độ mở rộng thì Solution 1 sẽ nhỉnh hơn vì có cờ chung, tốc độ có thể kém với solution 2 nhưng về dữ liệu cũng sẽ hơn.

UPDATE ORDERS
SET isDeleted = 1
WHERE Status = "Canceled";

SELECT * FROM ORDERS WHERE isDeleted;