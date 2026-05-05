CREATE DATABASE ER;
USE ER;

-- thao tác 1
CREATE TABLE Patients(
	patient_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    admission_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs(
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id VARCHAR(5),
    heart_rate INT CHECK (heart_rate > 0),
    blood_pressure VARCHAR(10),
    record_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO Patients (Patient_ID, Full_Name, Admission_Time)
VALUES
('P0001', 'Nguyen Van A', '2026-05-01 08:30:00'),
('P0002', 'Tran Thi B', '2026-05-02 09:15:00'),
('P0003', 'Le Van C', '2026-05-03 10:45:00'),
('P0004', 'Pham Thi D', '2026-05-04 14:20:00'),
('P0005', 'Nguyen Khanh E', CURRENT_TIMESTAMP);
INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time)
VALUES
('P0001', 75, '120/80', '2026-05-01 08:45:00'),
('P0001', 78, '118/79', '2026-05-01 12:00:00'),
('P0002', 82, '125/85', '2026-05-02 09:30:00'),
('P0003', NULL, '130/88', '2026-05-03 11:00:00'),
('P0004', 70, '115/75', '2026-05-04 14:45:00'),
('P0005', 130, '120/80', CURRENT_TIMESTAMP);

-- thao tác 2
CREATE INDEX idx_patient_record_time ON Vitals_Logs(patient_id, record_time);

-- thao tác 3
CREATE VIEW ER_Dashboard_View AS(
	SELECT 
		p.patient_id, p.full_name, 
		IFNULL(CAST(vl.heart_rate AS CHAR), 'Pending') AS heart_rate_status, 
		(CASE 
			WHEN (vl.Heart_Rate > 120 OR vl.Heart_Rate < 50) THEN "CRITICAL" 
			ELSE "STABLE" 
		END) AS Urgency_Level 
    FROM Vitals_Logs vl
    LEFT JOIN Patients p
    ON vl.patient_id = p.patient_id
    AND vl.record_time = (
		SELECT MAX(Record_Time) 
		FROM Vitals_Logs vl
		WHERE vl.Patient_ID = p.Patient_ID
)
);

SELECT * FROM ER_Dashboard_View;

-- thao tác 4: kiểm tra tính bảo mật
UPDATE ER_Dashboard_View
SET heart_rate_status = 50
WHERE patient_id = 'P0001';

INSERT INTO ER_Dashboard_View(patient_id, full_name, heart_rate_status)
VALUES('P0006', 'Nguyen Khanh Linh', 88);

-- Error Code: 1288. The target table ER_Dashboard_View of the UPDATE is not updatable	0.000 sec