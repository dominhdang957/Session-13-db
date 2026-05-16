DELIMITER //

CREATE TRIGGER AutoDeductWallet
BEFORE INSERT ON Service_Usages
FOR EACH ROW
BEGIN
    DECLARE v_price         DECIMAL(15,2);
    DECLARE v_balance       DECIMAL(15,2);
    DECLARE v_wallet_status VARCHAR(20);

    -- Bước 1: Tra cứu đơn giá dịch vụ
    SELECT price INTO v_price
    FROM Services
    WHERE service_id = NEW.service_id;

    -- Bước 2: Tra cứu thông tin ví của bệnh nhân
    SELECT balance, status INTO v_balance, v_wallet_status
    FROM Wallets
    WHERE patient_id = NEW.patient_id;

    -- Bước 3: Kiểm tra ràng buộc — Thẻ khóa
    IF v_wallet_status = 'Inactive' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Thất bại: Ví trả trước đang bị khóa';

    -- Bước 4: Kiểm tra ràng buộc — Cháy ví
    ELSEIF v_balance < v_price THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Thất bại: Số dư ví không đủ để thanh toán';

    -- Bước 5: Hợp lệ — gán actual_price và trừ tiền ví
    ELSE
        SET NEW.actual_price = v_price;

        UPDATE Wallets
        SET balance = balance - v_price
        WHERE patient_id = NEW.patient_id;
    END IF;

END //

DELIMITER ;