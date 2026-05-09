/* 
1. PHÂN TÍCH & GIẢI PHÁP
- Cấu trúc bảng Price_Changes_Log:
    + log_id: Khóa chính, tự tăng.
    + medicine_id: Liên kết bảng Medicines.
    + old_price
    + new_price
    + status
    + price_difference
    + changed_at
- Thời điểm kích hoạt: 
    + BEFORE UPDATE trên bảng Medicines.
- Mô tả logic:
    + Sử dụng NEW.price để kiểm tra giá mới: Nếu <= 0 thì phát tín hiệu lỗi (SIGNAL) để dừng cập nhật.
    + So sánh OLD.price và NEW.price: Nếu khác nhau mới tiến hành tính toán và INSERT vào bảng log.
*/

-- 2. TRIỂN KHAI: TẠO BẢNG LOG VÀ TRIGGER

CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT,
    old_price DECIMAL(18,2),
    new_price DECIMAL(18,2),
    status VARCHAR(20),
    price_difference DECIMAL(18,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);

DELIMITER //

CREATE TRIGGER trg_Medicines_Price_Update
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';

    ELSEIF NEW.price <> OLD.price THEN
        IF NEW.price > OLD.price THEN
            INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, status, price_difference)
            VALUES (NEW.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price);
            
        ELSE
            INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, status, price_difference)
            VALUES (NEW.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price);
        END IF;
    END IF;
END //

DELIMITER ;

UPDATE Medicines SET price = 18000 WHERE medicine_id = 1;

UPDATE Medicines SET price = 4500 WHERE medicine_id = 2;

UPDATE Medicines SET stock = 200 WHERE medicine_id = 1;

SELECT * FROM Price_Changes_Log;