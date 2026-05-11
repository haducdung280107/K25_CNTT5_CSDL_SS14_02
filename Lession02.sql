DELIMITER / /
CREATE PROCEDURE TransferBed(IN p_patient_id INT, IN p_new_bed_id INT) 
BEGIN
-- Thao tác 1: Giải phóng giường cũ 
UPDATE Beds SET patient_id = NULL WHERE patient_id = p_patient_id;
-- Thao tác 2: Gán giường mới 
UPDATE Beds SET patient_id = p_patient_id WHERE bed_id = p_new_bed_id; 
END / /
DELIMITER ;

DROP trigger TransferBed;

DELIMITER / /
CREATE PROCEDURE TransferBed(IN p_patient_id INT, IN p_new_bed_id INT) 
BEGIN
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	begin
ROLLBACK;
	signal sqlstate'45000' SET message_text='Lỗi: Hệ thống gặp sự cố, giao dịch đã được hủy!';
    END;
start transaction ;
	UPDATE Beds SET patient_id = NULL WHERE patient_id = p_patient_id;
	UPDATE Beds SET patient_id = p_patient_id WHERE bed_id = p_new_bed_id; 
    COMMIT;
END//
DELIMITER ;
/*
Việc bệnh nhân tạm thời không có giường khi thao tác 1 hoàn tất nhưng thao tác 2 chưa chạy xong vi phạm tính Consistency 
(Tính nhất quán). Nó phá vỡ quy tắc nghiệp vụ là bệnh nhân luôn phải được gắn với một giường cụ thể trong suốt quá trình 
điều trị, đưa hệ thống vào trạng thái dữ liệu không hợp lệ
*/