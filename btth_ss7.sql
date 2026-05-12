CREATE DATABASE ss7;
USE ss7;

CREATE TABLE Courses(
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    duration VARCHAR(50),
    status ENUM('ACTIVE','INACTIVE') DEFAULT 'ACTIVE'
);

CREATE TABLE Subjects(
    subject_id CHAR(4) PRIMARY KEY,
    subject_name VARCHAR(100) NOT NULL,
    credit INT CHECK(credit > 0),
    status ENUM('ACTIVE','INACTIVE') DEFAULT 'ACTIVE',
    course_id INT NULL,
    FOREIGN KEY(course_id) REFERENCES Courses(course_id)
);

CREATE TABLE Students(
    student_id CHAR(5) PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    birth_year INT,
    gender ENUM('MALE','FEMALE','OTHER'),
    phone VARCHAR(15),
    address VARCHAR(255),
    status ENUM('STUDYING','PAUSE','SUSPENDED','GRADUATED')
);

CREATE TABLE CitizenCards(
    card_id INT PRIMARY KEY AUTO_INCREMENT,
    citizen_number VARCHAR(12) UNIQUE NOT NULL,
    issue_date DATE,
    issue_place VARCHAR(100),
    student_id CHAR(5) UNIQUE,
    FOREIGN KEY(student_id) REFERENCES Students(student_id)
);

CREATE TABLE Registrations(
    register_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id CHAR(5),
    FOREIGN KEY(student_id) REFERENCES Students(student_id),
	subject_id CHAR(4),
    FOREIGN KEY(subject_id) REFERENCES Subjects(subject_id),
    score DECIMAL(4,2),
    register_date DATE
);

INSERT INTO Courses(course_name,duration,status)
VALUES
('Java Backend','6 months','ACTIVE'),
('Web Frontend','4 months','ACTIVE'),
('Data Science','8 months','ACTIVE'),
('Mobile App','5 months','INACTIVE'),
('AI Engineer','10 months','ACTIVE');

INSERT INTO Subjects
VALUES
('MH01','Database',3,'ACTIVE',1),
('MH02','Java Core',4,'ACTIVE',1),
('MH03','HTML CSS',2,'ACTIVE',2),
('MH04','Machine Learning',4,'ACTIVE',3),
('MH05','Android',3,'INACTIVE',4);

INSERT INTO Students
VALUES
('SV001','Chu Van Ninh',2006,'MALE','0911111111','Ha Noi','STUDYING'),
('SV002','Nguyen Tai Minh Ngoc',2006,'FEMALE','0922222222','Hai Phong','PAUSE'),
('SV003','Nguyen Thi Binh',2005,'MALE','0933333333','Da Nang','STUDYING'),
('SV004','Doan Van Tu',2004,'FEMALE','0944444444','HCM','GRADUATED'),
('SV005','Chu Van Viet',2003,'MALE','0955555555','Nam Dinh','STUDYING');

INSERT INTO CitizenCards(citizen_number,issue_date,issue_place,student_id)
VALUES
('001111111111','2020-01-01','Ha Noi','SV001'),
('002222222222','2019-02-10','Hai Phong','SV002'),
('003333333333','2018-03-15','Da Nang','SV003'),
('004444444444','2021-04-20','HCM','SV004'),
('005555555555','2022-05-25','Nam Dinh','SV005');

INSERT INTO Registrations(student_id,subject_id,score,register_date)
VALUES
('SV001','MH01',8.5,'2025-01-10'),
('SV001','MH02',7.0,'2025-01-12'),
('SV002','MH03',6.5,'2025-01-15'),
('SV003','MH04',9.0,'2025-01-20'),
('SV005','MH01',5.5,'2025-01-25');

UPDATE Subjects
SET subject_name = 'Toan cao cap',
    credit = 3
WHERE subject_id = 'MH01';


DELETE FROM Subjects
WHERE status = 'INACTIVE';

/*
-Xóa được khi:
Môn học KHÔNG tồn tại trong bảng Registration
-Không xóa được khi:
Môn học đang được tham chiếu bởi bảng Registration vì
nếu xóa thì bảng Registraion sẽ có môn học ko còn tồn tại 
*/


-- 3a. Lấy thông tin sinh viên
-- cần dùng bảng student vì cần lấy ra các thông tin của sinh viên 
SELECT
    student_id,
    student_name,
    phone,
    address
FROM Students;

-- 3b. Môn học chưa thuộc khóa học
-- cần dùng bảng subject vì cần lấy ra thông tin các môn học chưa thuộc khóa học nào 
SELECT
    subject_id,
    subject_name,
    credit
FROM Subjects
WHERE course_id IS NULL;

-- 3c. Lấy mã khóa học đã có môn học
-- dùng bảng subject để lấy ra id của khóa học 
-- dùng DISTINCT để tránh trùng id 
SELECT DISTINCT course_id
FROM Subjects
WHERE course_id IS NOT NULL;
/*
3d. Thông tin đăng ký
 Bảng cần dùng Students vì cần lấy ra id và name của sinh viên 
 Registrations vì cần lấy ra ngày đăng ký và điểm 
 Subjects vì cần lấy ra tên môn học 
 CitizenCards vì cần lấy ra số cccd 
 
 cần JOIN
 Students với  Registrations
 Subjects với  Registrations
 Students với  CitizenCards
*/

SELECT s.student_id,s.student_name,r.register_date,sub.subject_name,r.score,c.citizen_number
FROM Registrations r JOIN Students s ON r.student_id = s.student_id
                     JOIN Subjects sub ON r.subject_id = sub.subject_id
                     JOIN CitizenCards c ON s.student_id = c.student_id
ORDER BY s.birth_year DESC;
/*
4a. Tổng số lần đăng ký của từng môn học
Bảng cần dùng Subjects vì cần lấy ra mã môn học ,tên môn học

bảng Registrations vì chứa các lượt đăng ký môn học của sinh viên
để biết đc số lần đk của môn học 

cần dùng đên hàm COUNT() Vì cần đếm số lần xuất hiện của từng môn học

Nhóm theo:mã môn học ,tên môn học
*/
SELECT sub.subject_id,sub.subject_name,
       COUNT(r.register_id) AS total_register
FROM Subjects sub LEFT JOIN Registrations r ON sub.subject_id = r.subject_id
GROUP BY sub.subject_id, sub.subject_name;

/*
4b. Thống kê số môn học của từng khóa học
Bảng Courses vì cần có id khoa học 
Bảng Subjects vì cần lấy ra name của môn học 

cần dùng COUNT() để đếm số môn học

nhóm theo:mã khóa học,tên khóa học
*/

SELECT c.course_id,c.course_name,
       COUNT(s.subject_id) AS total_subject
FROM Courses c LEFT JOIN Subjects s ON c.course_id = s.course_id
GROUP BY c.course_id,c.course_name;

/*
4c. Tính điểm trung bình của sinh viên
Bảng Students vì cần lấy ra mã sv và tên sv 
Bảng Registrations vì cần lấy ra điểm của các môn học rồi tính tb 

hàm cần dùng AVG(score) vì:
cần tính điểm trung bình của sv 

cần nhóm theo:mã sinh viên ,tên sinh viên
*/

SELECT s.student_id,s.student_name,
       AVG(r.score) AS avg_score
FROM Students s JOIN Registrations r ON s.student_id = r.student_id
GROUP BY s.student_id,s.student_name;

/*
4d. Lấy thông tin các môn học có điểm trung bình lớn hơn 5
các bảng cần dùng
Subject vì cần lấy ra mã và tên môn học
Registration vì có điểm của các lượt đk 
Course vì cần lấy ra tên khóa học

hàm cần dùng AVG(score) để tính điểm trung bình từng môn

nhóm theo:mã môn học, tên môn học, tên khóa học vì:
cần tính trung bình cho từng môn học

dùng:HAVING AVG(score) > 5 để lọc ra những môn học có điểm tb lớn hơn 5 
*/

SELECT sub.subject_id, sub.subject_name, c.course_name,
       AVG(r.score) AS avg_score
FROM Subjects sub JOIN Registrations r ON sub.subject_id = r.subject_id
                  LEFT JOIN Courses c ON sub.course_id = c.course_id
GROUP BY sub.subject_id, sub.subject_name, c.course_name
HAVING AVG(r.score) > 5;

