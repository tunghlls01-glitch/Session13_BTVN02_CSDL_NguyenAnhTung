USE SS13_dataALL;
-- Để bảo vệ quy tắc trên, lập trình viên cũ đã viết một Trigger. Đoạn code không có lỗi cú pháp. Tuy nhiên, Trigger sai logic do kiểm tra trên NEW thay vì OLD, khiến hệ thống chặn cả các cập nhật hợp lệ.
DELIMITER //
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON appointments
FOR EACH ROW
BEGIN
	-- lỗi logic: dùng new thay vì old khiến toàn bộ hệ thống bị tê liệt
    IF NEW.status = 'Completed' THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LỖI: không được phép thao tác lịch khám này!';
	END IF;
END //
DELIMITER ;

-- Phần A: Phân tích
-- test -- 
SELECT * FROM appointments;
UPDATE appointments
SET status = 'Completed'
WHERE appointment_id = 104;
-- Để kiểm tra xem một lịch khám trong quá khứ đã hoàn thành hay chưa, bạn phải dùng đối tượng OLD hay NEW? Vì sao? 
/*
Trả lời:
Sau khi chạy đoạn trên xong trigge đã ngăn chặn update, khi em đã lấy đúng tài khoản chưa phải 'Completed', nên em sẽ dùng OLD.
Vì do:
có 2 lỗi của NEW.status = 'Completed': trả giá trị mới do mình update.
Lỗi 1: bệnh nhân ở trạng thái COMPLETED rồi, mà mình update trạng thái mới ví dụ là PENDING thì vẫn nhận do không thỏa mãn điều kiện 
-> sai vì bài yêu cầu không cập nhật bệnh nhân complete.
Lỗi 2: Bệnh nhân ở trạng thái khác complete mà mình muốn cho nó thành complete thì lại không nhận vì thỏa mã điều kiện.
-> sai vì bệnh nhân ko thuộc trạng thái complete phải được cập nhật.

Vậy nên dùng OLD.status là trạng thái cũ hiện có trong database trước khi UPDATE. 
*/
-- xóa cũ --
DROP TRIGGER PreventStatusRevert;
DELIMITER //
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON appointments
FOR EACH ROW
BEGIN
	-- lỗi logic: dùng new thay vì old khiến toàn bộ hệ thống bị tê liệt
    IF OLD.status = 'Completed' THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'LỖI: không được phép thao tác lịch khám này!';
	END IF;
END //
DELIMITER ;

-- test lại --
UPDATE appointments
SET status = 'Completed'
WHERE appointment_id = 104;
