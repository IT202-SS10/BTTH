CREATE DATABASE Emergency_Room_DB;
USE Emergency_Room_DB;

CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

CREATE INDEX idx_patient_record
ON Vitals_Logs(Patient_ID, Record_Time);

INSERT INTO Patients (Patient_ID, Full_Name)
VALUES
('BN001', 'Nguyen Van An'),
('BN002', 'Tran Thi Lan'),
('BN003', 'Le Minh Khoa');

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure)
VALUES
('BN001', 85, '120/80'),
('BN001', 130, '150/100'),
('BN002', 45, '90/60');

CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    p.Admission_Time,
    COALESCE(v.Heart_Rate, 'Pending') AS Heart_Rate,
    COALESCE(v.Blood_Pressure, 'Pending') AS Blood_Pressure,
    v.Record_Time,
    CASE
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level
FROM Patients p
LEFT JOIN Vitals_Logs v
ON p.Patient_ID = v.Patient_ID
AND v.Record_Time = (
    SELECT MAX(v2.Record_Time)
    FROM Vitals_Logs v2
    WHERE v2.Patient_ID = p.Patient_ID
);

SELECT * FROM ER_Dashboard_View;

UPDATE ER_Dashboard_View
SET Heart_Rate = 100
WHERE Patient_ID = 'BN001';

INSERT INTO ER_Dashboard_View (
    Patient_ID,
    Full_Name,
    Heart_Rate
)
VALUES (
    'BN004',
    'Pham Van B',
    90
);