USE rikkeiclinicdb;

-- Giả sử bảng appointments có cấu trúc như sau:
-- appointment_id INT PK, doctor_id INT, patient_id INT,
-- start_time DATETIME, end_time DATETIME, status VARCHAR(20)

-- ============================================================
-- TRIGGER 1: Kiểm tra khi INSERT lịch mới
-- ============================================================
DELIMITER //

CREATE TRIGGER trg_check_insert_appointment
BEFORE INSERT ON appointments
FOR EACH ROW
BEGIN
    DECLARE v_conflict INT DEFAULT 0;

    SELECT COUNT(*) INTO v_conflict
    FROM appointments
    WHERE doctor_id  = NEW.doctor_id
      AND status    != 'Cancelled'
      AND NEW.start_time < end_time
      AND NEW.end_time   > start_time;

    IF v_conflict > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //

DELIMITER ;


-- ============================================================
-- TRIGGER 2: Kiểm tra khi UPDATE (dời lịch hoặc đổi trạng thái)
-- ============================================================
DELIMITER //

CREATE TRIGGER trg_check_update_appointment
BEFORE UPDATE ON appointments
FOR EACH ROW
BEGIN
    DECLARE v_conflict INT DEFAULT 0;

    SELECT COUNT(*) INTO v_conflict
    FROM appointments
    WHERE doctor_id        = NEW.doctor_id
      AND status          != 'Cancelled'
      AND appointment_id  != OLD.appointment_id   -- Ngoại lệ 2: loại trừ chính nó
      AND NEW.start_time   < end_time
      AND NEW.end_time     > start_time;

    IF v_conflict > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //

DELIMITER ;