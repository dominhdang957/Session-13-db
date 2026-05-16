DELIMITER //
CREATE TRIGGER prevent_past_appointment 
BEFORE UPDATE ON appointments
FOR EACH ROW
BEGIN 
	IF OLD.status = 'Completed' THEN 
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LỖI: KHÔNG ĐƯỢC THAO TÁC TRÊN LỊCH KHÁM NÀY';
    END IF;
END //
DELIMITER ;

-- để kiểm tra một lịch đã khám chưa bạn phải dùng đối tượng old vì đối tượng này sẽ lấy ra trạng thái
-- đã tồn tại trong bảng