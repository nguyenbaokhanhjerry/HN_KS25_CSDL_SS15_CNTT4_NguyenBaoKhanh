CREATE DATABASE StudentManagement;
USE StudentManagement;

CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

CREATE TABLE grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
    PRIMARY KEY (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

CREATE TABLE grade_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

-- Câu 1 (Trigger - 20đ): Nhà trường yêu cầu điểm số (score) nhập vào hệ thống phải luôn hợp lệ (từ 0 đến 10). Hãy viết một Trigger có tên tg_check_score chạy trước khi thêm (BEFORE INSERT) dữ liệu vào bảng grades.
-- Nếu người dùng nhập score < 0 thì tự động gán về 0.
-- Nếu người dùng nhập score > 10 thì tự động gán về 10.
DELIMITER //
CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    END IF;
    IF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END//
DELIMITER ;

-- Câu 2 (Transaction - 20đ): Viết một đoạn script sử dụng Transaction để thêm một sinh viên mới. Yêu cầu đảm bảo tính trọn vẹn "All or Nothing" của dữ liệu:
-- Bắt đầu Transaction.
-- Thêm sinh viên mới vào bảng students: student_id = 'SV02', full_name = 'Ha Bich Ngoc'.
-- Cập nhật nợ học phí (total_debt) cho sinh viên này là 5,000,000.
-- Xác nhận (COMMIT) Transaction.
START TRANSACTION;
INSERT INTO students (student_id, full_name, total_debt)
VALUES ('SV02', 'Ha Bich Ngoc', 0);
UPDATE students
SET total_debt = 5000000
WHERE student_id = 'SV02';
COMMIT;

-- Câu 3 (Trigger - 15đ): Để chống tiêu cực trong thi cử, mọi hành động sửa đổi điểm số cần được ghi lại. Hãy viết Trigger tên tg_log_grade_update chạy sau khi cập nhật (AFTER UPDATE) trên bảng grades.
-- Yêu cầu: Khi điểm số thay đổi, hãy tự động chèn một dòng vào bảng grade_log với các thông tin: student_id, old_score (lấy từ OLD), new_score (lấy từ NEW), và change_date là thời gian hiện tại (NOW()).
DELIMITER //
CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score <> NEW.score THEN
        INSERT INTO grade_log (student_id, old_score, new_score, change_date)
        VALUES (OLD.student_id, OLD.score, NEW.score, NOW());
    END IF;
END//
DELIMITER ;
