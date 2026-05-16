USE rikkeiclinicdb;

SELECT * FROM medicines;

CREATE TABLE Price_Changes_Log (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
	medicine_id INT  NOT NULL,
    price_old   DECIMAL(10,2) NOT NULL,
    price_new   DECIMAL(10,2) NOT NULL,
    status_discount VARCHAR(10) NOT NULL,
    price_different DECIMAL(10,2) NOT NULL
);

DELIMITER //
CREATE TRIGGER Price_Changes_Log_c 
BEFORE UPDATE ON medicines 
FOR EACH ROW 
BEGIN 
	IF NEW.price <= 0 THEN 
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LỖI: GIÁ THUỐC MỚI KHÔNG HỢP LỆ';
    ELSEIF NEW.price > OLD.price THEN 
    INSERT INTO Price_Changes_Log (medicine_id,price_old,price_new,status_discount,price_different)
    VALUES 
    (OLD.medicine_id,OLD.price,NEW.price,'TĂNG GIÁ',NEW.price - OLD.price);
    ELSEIF NEW.price < OLD.price THEN
    INSERT INTO Price_Changes_Log (medicine_id,price_old,price_new,status_discount,price_different)
    VALUES 
    (OLD.medicine_id,OLD.price,NEW.price,'GIẢM GIÁ',OLD.price - NEW.price);
    END IF;

END //
DELIMITER ;

UPDATE medicines
SET price = 85000
WHERE medicine_id = 1;   -- Giả sử giá cũ là 70000 → chênh lệch 15000

SELECT * FROM Price_Changes_Log LIMIT 1;

UPDATE medicines
SET stock = 200   -- Chỉ sửa tồn kho, không đụng price
WHERE medicine_id = 1;

-- Kiểm tra: đếm log — con số phải KHÔNG tăng thêm
SELECT COUNT(*) AS tong_log FROM Price_Changes_Log;

UPDATE medicines
SET price = -5000
WHERE medicine_id = 1;