USE RikkeiClinicDB;

-- PHÂN TÍCH LỖI - TRIGGER CŨ (SAI LOGIC)

DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- LỖI: Kiểm tra OLD.appointment_date thay vì NEW.appointment_date
    -- Trigger này kiểm tra ngày CŨ có ở quá khứ không, không liên quan đến ngày mới
    IF OLD.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không thể đặt lịch khám vào thời điểm trong quá khứ';
    END IF;
END //

DELIMITER ;

-- TÁI HIỆN LỖI
-- Lệnh này sẽ KHÔNG bị chặn dù dời về quá khứ vì trigger dùng OLD (sai)
UPDATE Appointments
SET appointment_date = '2025-01-15 08:30:00'
WHERE appointment_id = 104;

-- PHẦN 5: SỬA CHỮA - XÓA TRIGGER CŨ VÀ TẠO LẠI ĐÚNG LOGIC

DROP TRIGGER IF EXISTS PreventPastAppointments;

DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- ĐÚNG: Kiểm tra NEW.appointment_date (ngày mới được cập nhật)
    IF NEW.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không thể đặt lịch khám vào thời điểm trong quá khứ';
    END IF;
END //

DELIMITER ;

-- PHẦN 6: KIỂM TRA SAU KHI SỬA

-- Reset lại ngày gốc trước khi test
UPDATE Appointments
SET appointment_date = '2026-06-10 08:30:00'
WHERE appointment_id = 104;

-- Test 1: Dời về quá khứ → phải báo lỗi
UPDATE Appointments
SET appointment_date = '2025-01-15 08:30:00'
WHERE appointment_id = 104;
-- Kết quả mong đợi: ERROR 1644 (45000): Lỗi: Không thể đặt lịch khám vào thời điểm trong quá khứ

-- Test 2: Dời về tương lai → phải thành công
UPDATE Appointments
SET appointment_date = '2026-07-20 09:00:00'
WHERE appointment_id = 104;
-- Kết quả mong đợi: Query OK, 1 row affected