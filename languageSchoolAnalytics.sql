CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,

    student_code VARCHAR(20) UNIQUE NOT NULL,

    nationality VARCHAR(50) NOT NULL,

    gender CHAR(1) NOT NULL
        CHECK (gender IN ('M', 'F')),

    age INT NOT NULL
        CHECK (age BETWEEN 16 AND 65),

    placement_test_score NUMERIC(5,2) NOT NULL
        CHECK (placement_test_score BETWEEN 0 AND 100),

    start_date DATE NOT NULL,

    education_duration_months NUMERIC(3,1) NOT NULL
        CHECK (education_duration_months IN (1.5, 3, 6, 9)),

    current_level VARCHAR(30) NOT NULL
        CHECK (current_level IN (
            'Elementary',
            'Pre-Intermediate',
            'Intermediate',
            'Upper-Intermediate',
            'Advanced',
            'Exam Preparation'
        )),

    branch_name VARCHAR(30) NOT NULL
        CHECK (branch_name IN (
            'Camden',
            'Westminster',
            'Kensington',
            'Greenwich',
            'Islington'
        )),

    expected_end_date DATE NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


DROP TABLE IF EXISTS students;


CREATE TABLE students (
    student_id INT PRIMARY KEY,
    gender VARCHAR(10) CHECK (gender IN ('Female', 'Male')),
    age INT CHECK (age BETWEEN 18 AND 65),
    placement_score INT CHECK (placement_score BETWEEN 0 AND 100),
    start_date DATE,
    end_date DATE,
    course_duration_months NUMERIC(3,1),
    current_level VARCHAR(30),
    branch VARCHAR(50),
    weekly_lessons INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



INSERT INTO students (
    student_id,
    gender,
    age,
    placement_score,
    start_date,
    end_date,
    course_duration_months,
    current_level,
    branch,
    weekly_lessons
)
SELECT
    -- 6 haneli öğrenci ID
    (100000 + gs) AS student_id,

    -- Cinsiyet
    CASE 
        WHEN random() < 0.5 THEN 'Female'
        ELSE 'Male'
    END AS gender,

    -- Yaş dağılımı (%85 → 18–35, %15 → 36–65)
    CASE 
        WHEN random() < 0.85 THEN floor(random() * 18 + 18)
        ELSE floor(random() * 30 + 36)
    END AS age,

    -- Seviye tespit sınavı
    floor(random() * 101) AS placement_score,

    -- Başlangıç tarihi (2020–2025)
    start_date,

    -- Bitiş tarihi (kurs süresine göre)
    start_date + (course_duration_months * INTERVAL '1 month') AS end_date,

    course_duration_months,

    -- Dil seviyesi
    CASE floor(random() * 6)
        WHEN 0 THEN 'Elementary'
        WHEN 1 THEN 'Pre-Intermediate'
        WHEN 2 THEN 'Intermediate'
        WHEN 3 THEN 'Upper-Intermediate'
        WHEN 4 THEN 'Advanced'
        ELSE 'Exam Preparation'
    END AS current_level,

    -- Şubeler (Londra merkez bölgeleri)
    CASE floor(random() * 5)
        WHEN 0 THEN 'Camden'
        WHEN 1 THEN 'Westminster'
        WHEN 2 THEN 'Greenwich'
        WHEN 3 THEN 'Kensington'
        ELSE 'Islington'
    END AS branch,

    -- Haftalık ders saati
    CASE 
        WHEN course_duration_months <= 3 THEN 20
        WHEN course_duration_months <= 6 THEN 15
        ELSE 10
    END AS weekly_lessons

FROM (
    SELECT
        gs,

        -- Yaz döneminde (%40) kısa dönem kurs yoğunluğu
        CASE
            WHEN random() < 0.40 THEN
                CASE floor(random() * 2)
                    WHEN 0 THEN 1.5
                    ELSE 3
                END
            ELSE
                CASE floor(random() * 3)
                    WHEN 0 THEN 6
                    WHEN 1 THEN 9
                    ELSE 6
                END
        END AS course_duration_months,

        -- Yaz aylarında yoğun başlangıç
        CASE
            WHEN random() < 0.40 THEN
                DATE '2020-01-01' +
                (floor(random() * 6) * INTERVAL '1 year') +
                (floor(random() * 3 + 6) * INTERVAL '1 month') +
                (floor(random() * 28) * INTERVAL '1 day')
            ELSE
                DATE '2020-01-01' +
                (floor(random() * 6) * INTERVAL '1 year') +
                (floor(random() * 12) * INTERVAL '1 month') +
                (floor(random() * 28) * INTERVAL '1 day')
        END AS start_date

    FROM generate_series(1,10000) gs
) sub;


ALTER TABLE students
ADD COLUMN nationality VARCHAR(50);


WITH ranked_students AS (
    SELECT
        student_id,
        ROW_NUMBER() OVER (ORDER BY random()) AS rn
    FROM students
),
nationalities AS (
    SELECT
        student_id,
        CASE
            -- %20 Iranian
            WHEN rn <= 2000 THEN 'Iranian'

            -- %10 Ukrainian
            WHEN rn <= 3000 THEN 'Ukrainian'

            -- %23 Moroccan
            WHEN rn <= 5300 THEN 'Moroccan'

            -- %25 Asian Countries
            WHEN rn <= 7800 THEN
                CASE floor(random() * 8)
                    WHEN 0 THEN 'Japanese'
                    WHEN 1 THEN 'South Korean'
                    WHEN 2 THEN 'Chinese'
                    WHEN 3 THEN 'Thai'
                    WHEN 4 THEN 'Vietnamese'
                    WHEN 5 THEN 'Indonesian'
                    WHEN 6 THEN 'Filipino'
                    ELSE 'Malaysian'
                END

            -- %22 Other Non-English-Speaking Countries
            ELSE
                CASE floor(random() * 14)
                    WHEN 0 THEN 'Turkish'
                    WHEN 1 THEN 'Brazilian'
                    WHEN 2 THEN 'Mexican'
                    WHEN 3 THEN 'Colombian'
                    WHEN 4 THEN 'Italian'
                    WHEN 5 THEN 'Spanish'
                    WHEN 6 THEN 'French'
                    WHEN 7 THEN 'German'
                    WHEN 8 THEN 'Polish'
                    WHEN 9 THEN 'Romanian'
                    WHEN 10 THEN 'Bulgarian'
                    WHEN 11 THEN 'Egyptian'
                    WHEN 12 THEN 'Saudi'
                    when 13 then 'Czech '
                    when 14 then 'Kuwaiti'
                    when 15 then 'Lebanese'
                    when 16 then 'Hungarian'
                    when 17 then 'Uzbek'

                    ELSE 'Kazakh'
                END
        END AS nationality
    FROM ranked_students
)
UPDATE students s
SET nationality = n.nationality
FROM nationalities n
WHERE s.student_id = n.student_id;



SELECT *
FROM students
LIMIT 10000;





SELECT
    nationality,
    COUNT(*) AS total,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM students), 2) AS percentage
FROM students
GROUP BY nationality
ORDER BY total DESC;


SELECT COUNT(DISTINCT nationality) AS total_nationalities
FROM students;


DROP TABLE IF EXISTS teachers;

CREATE TABLE teachers (
    teacher_id SERIAL PRIMARY KEY,
    teacher_name VARCHAR(100) UNIQUE NOT NULL,
    branch VARCHAR(50) NOT NULL,
    level VARCHAR(30) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE   -- NULL = hâlâ görevde
);


INSERT INTO teachers (teacher_name, branch, level, start_date, end_date)
VALUES
-- Camden
('James Carter', 'Camden', 'Elementary', '2018-01-01', NULL),
('Emily Watson', 'Camden', 'Pre-Intermediate', '2018-01-01', NULL),
('Michael Brown', 'Camden', 'Intermediate', '2018-01-01', NULL),
('Sarah Collins', 'Camden', 'Upper-Intermediate', '2018-01-01', NULL),
('Daniel Foster', 'Camden', 'Advanced', '2018-01-01', NULL),
('Emma Hughes', 'Camden', 'Exam Preparation', '2018-01-01', NULL),

-- Westminster
('William Turner', 'Westminster', 'Elementary', '2018-01-01', NULL),
('Olivia Parker', 'Westminster', 'Pre-Intermediate', '2018-01-01', NULL),
('Thomas Reed', 'Westminster', 'Intermediate', '2018-01-01', NULL),
('Sophie Bennett', 'Westminster', 'Upper-Intermediate', '2018-01-01', NULL),
('David Miller', 'Westminster', 'Advanced', '2018-01-01', NULL),
('Hannah Scott', 'Westminster', 'Exam Preparation', '2018-01-01', NULL),

-- Greenwich
('Robert Evans', 'Greenwich', 'Elementary', '2018-01-01', NULL),
('Laura Mitchell', 'Greenwich', 'Pre-Intermediate', '2018-01-01', NULL),
('John Anderson', 'Greenwich', 'Intermediate', '2018-01-01', NULL),
('Jessica Moore', 'Greenwich', 'Upper-Intermediate', '2018-01-01', NULL),
('Christopher Hall', 'Greenwich', 'Advanced', '2018-01-01', NULL),
('Lucy Adams', 'Greenwich', 'Exam Preparation', '2018-01-01', NULL),

-- Kensington
('Matthew Baker', 'Kensington', 'Elementary', '2018-01-01', NULL),
('Anna Lewis', 'Kensington', 'Pre-Intermediate', '2018-01-01', NULL),
('Andrew Wilson', 'Kensington', 'Intermediate', '2018-01-01', NULL),
('Rachel Young', 'Kensington', 'Upper-Intermediate', '2018-01-01', NULL),
('Mark Robinson', 'Kensington', 'Advanced', '2018-01-01', NULL),
('Natalie Green', 'Kensington', 'Exam Preparation', '2018-01-01', NULL),

-- Islington
('Paul Wright', 'Islington', 'Elementary', '2018-01-01', NULL),
('Rebecca King', 'Islington', 'Pre-Intermediate', '2018-01-01', NULL),
('Steven Clark', 'Islington', 'Intermediate', '2018-01-01', NULL),
('Amy Phillips', 'Islington', 'Upper-Intermediate', '2018-01-01', NULL),
('Benjamin Wood', 'Islington', 'Advanced', '2018-01-01', NULL),
('Claire Morgan', 'Islington', 'Exam Preparation', '2018-01-01', NULL);

INSERT INTO teachers (teacher_name, branch, level, start_date, end_date)
VALUES
('Alex Turner', 'Camden', 'Intermediate', '2020-01-01', '2021-12-31'),
('Chris Johnson', 'Westminster', 'Elementary', '2019-01-01', '2020-12-31'),
('Ryan Cooper', 'Greenwich', 'Advanced', '2020-01-01', '2022-12-31'),
('Lucy White', 'Kensington', 'Upper-Intermediate', '2021-01-01', '2022-12-31'),
('Ben Harris', 'Islington', 'Pre-Intermediate', '2022-01-01', '2022-12-31'),
('Kate Nelson', 'Camden', 'Exam Preparation', '2021-01-01', '2023-12-31');




SELECT * FROM teachers
WHERE end_date IS NULL;

SELECT teacher_name, COUNT(*)
FROM teachers
GROUP BY teacher_name
HAVING COUNT(*) > 1;

SELECT teacher_name, COUNT(*)
FROM teachers
GROUP BY teacher_name
HAVING COUNT(*) > 1;


CREATE TABLE Levels (
    level_id SERIAL PRIMARY KEY,
    level_name VARCHAR(50) NOT NULL UNIQUE,
    level_order INT NOT NULL UNIQUE
);
 

 INSERT INTO Levels (level_name, level_order) VALUES
('Elementary', 1),
('Pre-Intermediate', 2),
('Intermediate', 3),
('Upper-Intermediate', 4),
('Advanced', 5),
('Exam Preparation', 6);


CREATE TABLE Placement_Exam (
    placement_id SERIAL PRIMARY KEY,
    student_id INT NOT NULL,
    exam_date DATE NOT NULL,
    score INT CHECK (score BETWEEN 0 AND 100),
    assigned_level_id INT NOT NULL,

    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (assigned_level_id) REFERENCES Levels(level_id)
);

CREATE TABLE Level_Exams (
    exam_id SERIAL PRIMARY KEY,
    student_id INT NOT NULL,
    teacher_id INT NOT NULL,
    level_id INT NOT NULL,
    exam_type VARCHAR(20) 
        CHECK (exam_type IN ('PROGRESS', 'LEVEL_UP')),
    exam_date DATE NOT NULL,
    score INT CHECK (score BETWEEN 0 AND 100),
    passed BOOLEAN,

    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (teacher_id) REFERENCES Teachers(teacher_id),
    FOREIGN KEY (level_id) REFERENCES Levels(level_id)
);

CREATE TABLE Student_Class_History (
    history_id SERIAL PRIMARY KEY,
    student_id INT NOT NULL,
    teacher_id INT NOT NULL,
    branch_id INT NOT NULL,
    level_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,

    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (teacher_id) REFERENCES Teachers(teacher_id),
    FOREIGN KEY (branch_id) REFERENCES Branches(branch_id),
    FOREIGN KEY (level_id) REFERENCES Levels(level_id)
);

CREATE TABLE Branches (
    branch_id SERIAL PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL UNIQUE
);

INSERT INTO Branches (branch_name) VALUES
('Camden'),
('Westminster'),
('Greenwich'),
('Kensington'),
('Islington');

SELECT * FROM Branches;


CREATE TABLE student_level_history (
    history_id SERIAL PRIMARY KEY,
    student_id INT NOT NULL,
    level_id INT NOT NULL,
    teacher_id INT NOT NULL,
    branch_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,

    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (level_id) REFERENCES levels(level_id),
    FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE teacher_assignments (
    assignment_id SERIAL PRIMARY KEY,
    teacher_id INT NOT NULL,
    level_id INT NOT NULL,
    branch_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,

    FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id),
    FOREIGN KEY (level_id) REFERENCES levels(level_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);


SELECT * FROM teacher_assignments