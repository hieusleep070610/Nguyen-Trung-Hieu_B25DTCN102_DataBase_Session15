create database  StudentManagement;
use  StudentManagement;

create table students (
	student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
	total_debt DECIMAL(10,2) DEFAULT 0
);

create table subjects  (
	subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

create table grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
    PRIMARY KEY (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
); 

create table grade_log  (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);
INSERT INTO students VALUES 
('SV01','Nguyen Van A',300000);

INSERT INTO subjects VALUES
('CL1','Toan',8);

INSERT INTO grades VALUES
('SV01','CL1',7);

INSERT INTO grade_log VALUES
(1,'SV01',8,7, NULL)

-- Câu 1 (Trigger - 20đ): Nhà trường yêu cầu điểm số (score) nhập vào hệ thống phải luôn hợp lệ (từ 0 đến 10). Hãy viết một Trigger có tên tg_check_score chạy trước khi thêm (BEFORE INSERT) dữ liệu vào bảng grades.
-- Nếu người dùng nhập score < 0 thì tự động gán về 0.
-- Nếu người dùng nhập score > 10 thì tự động gán về 10.
DELIMITER // 
Create trigger tg_check_score 
BEFORE INSERT ON grades
for each row
Begin
	IF new.score < 0 Then
		Set new.score = 0;
	End if;
    IF new.score > 10 then
		Set new.score = 10;
	End if;
End //
DELIMITER ;
-- Test case 
INSERT INTO grades  VALUES
('SV02','CL1',-5);
SELECT * FROM grades;
-- 2
Start Transaction;
	INSERT INTO students (student_id,full_name) VALUES
	('SV02','Ha Bich Ngoc');
    UPDATE students
    SET total_debt = 5000000
    WHERE student_id = 'SV02';
    commit;

SELECT * FROM students;
-- 3 

DROP TRIGGER tg_log_grade_update;
DELIMITER //
CREATE TRIGGER tg_log_grade_update 
AFTER UPDATE ON grades
for each row
Begin 
	IF old.score <> new.score then
		insert into grade_log(student_id,old_score ,new_score ,change_date ) values 
		(old.student_id, old.score, new.score, NOW());
    End IF;
end // 
Delimiter ;
-- Test case 
Update grades
SET score = 5
WHERE student_id = 'SV01';
SELECT * FROM grade_log;