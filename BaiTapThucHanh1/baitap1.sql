USE demo_db;

CREATE TABLE students (
	student_id INT PRIMARY KEY AUTO_INCREMENT,
    student_name VARCHAR(50) NOT NULL,
    birth_day DATE,
    phone VARCHAR(15) UNIQUE NOT NULL
);

INSERT INTO students (student_name,birth_day,phone)
VALUES 
('Minh Đặng','2026-2-13','04958850546');

DELIMITER //
CREATE TRIGGER tg_check_birthday_before_insert
BEFORE INSERT 
ON students FOR EACH ROW
BEGIN 
	IF NEW.birth_day >= CURRENT_DATE() THEN 
    SIGNAL SQLSTATE  '45000'
    SET MESSAGE_TEXT = 'Ngày sinh phải là ngày trong quá khứ';
    END IF;
END //
DELIMITER ;