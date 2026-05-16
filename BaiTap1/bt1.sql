
USE rikkeiclinicdb;

-- sự khác biệt cốt lỗi giữa old và new là 
-- old thì sẽ là biến lữu trữ dữ liệu cũ khong phải dữ liệu mới được cập nhật
-- vì vậy nếu lấy nó ra kiểm tra sẽ lấy ra lỗi logic 

DELIMITER //
CREATE TRIGGER prevent_past_appointment 
BEFORE UPDATE ON appointments
FOR EACH ROW
BEGIN 
	IF NEW.appointment_date < CURRENT_DATE THEN 
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LỖI: KHÔNG THỂ ĐẶT LỊCH KHÁM THỜI GIAN TRONG QUÁ KHỨ';
    END IF;
END //
DELIMITER ;