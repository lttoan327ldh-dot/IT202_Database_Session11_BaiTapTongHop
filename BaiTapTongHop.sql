DROP PROCEDURE IF EXISTS ProcessPrescription;

DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_discount_code VARCHAR(50),
    OUT p_status_message VARCHAR(255)
)
BEGIN
    DECLARE v_current_stock INT;
    DECLARE v_unit_price DECIMAL(18,2);
    DECLARE v_final_amount DECIMAL(18,2);

    SELECT stock, price INTO v_current_stock, v_unit_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    IF p_quantity > v_current_stock THEN
        SET p_status_message = 'Thất bại: Kho không đủ thuốc';
    ELSE
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        IF p_discount_code = 'NV-RIKKEI' THEN
            SET v_final_amount = (p_quantity * v_unit_price) * 0.5;
        ELSE
            SET v_final_amount = p_quantity * v_unit_price;
        END IF;

        UPDATE Patient_Invoices
        SET total_due = total_due + v_final_amount
        WHERE patient_id = p_patient_id;

        SET p_status_message = 'Thành công: Đã xử lý đơn thuốc';
    END IF;
END //

DELIMITER ;

CALL ProcessPrescription(1, 1, 10, NULL, @msg1);
SELECT 'Test 1 (Normal)' AS TestCase, @msg1 AS StatusMessage;

CALL ProcessPrescription(2, 1, 10, 'NV-RIKKEI', @msg2);
SELECT 'Test 2 (Discount)' AS TestCase, @msg2 AS StatusMessage;

CALL ProcessPrescription(3, 2, 10, 'ANYCODE', @msg3);
SELECT 'Test 3 (Out of Stock)' AS TestCase, @msg3 AS StatusMessage;