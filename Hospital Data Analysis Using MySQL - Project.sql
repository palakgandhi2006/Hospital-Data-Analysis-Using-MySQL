-- Project title: Hospital Data Analysis Using SQL

CREATE DATABASE Hospital_DB;
USE Hospital_DB;

-- 1. PATIENTS
CREATE TABLE patients (
	patient_id INT PRIMARY KEY,
    mrn VARCHAR(50) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    sex CHAR(1) NOT NULL CHECK (sex IN ('F', 'M')),
    date_of_birth DATE NOT NULL,
    blood_type VARCHAR(3) NOT NULL CHECK (blood_type IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')),
    city VARCHAR(100) NOT NULL,
    insurance_type VARCHAR(30) NOT NULL CHECK (insurance_type IN ('private', 'public', 'self_pay'))
);

-- 2. PROVIDERS
CREATE TABLE providers (
    provider_id INT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    specialty VARCHAR(100) NOT NULL,
    department VARCHAR(100) NOT NULL
);

-- 3. ENCOUNTERS
CREATE TABLE encounters (
    encounter_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    provider_id INT NOT NULL,
    encounter_type VARCHAR(30) NOT NULL CHECK (encounter_type IN ('outpatient', 'emergency', 'inpatient')),
    admit_date DATE NOT NULL,
    discharge_date DATE NOT NULL,
    length_of_stay INT NOT NULL CHECK (length_of_stay >= 0),
    icd10_code VARCHAR(20) NOT NULL,
    diagnosis VARCHAR(255) NOT NULL,
    total_charge DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (provider_id) REFERENCES providers(provider_id)
);

-- 4. CLAIMS
CREATE TABLE claims (
    claim_id INT PRIMARY KEY,
    encounter_id INT NOT NULL,
    payer VARCHAR(100) NOT NULL,
    billed_amount DECIMAL(12,2) NOT NULL,
    allowed_amount DECIMAL(12,2) NOT NULL,
    paid_amount DECIMAL(12,2) NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('paid', 'denied', 'pending', 'appealed')),
    submitted_on DATE NOT NULL,
    decided_on  VARCHAR(20) DEFAULT '0',
    FOREIGN KEY (encounter_id) REFERENCES encounters(encounter_id)
);

-- 5. PRESCRIPTIONS
CREATE TABLE prescriptions (
    prescription_id INT PRIMARY KEY,
    encounter_id INT NOT NULL,
    drug_name VARCHAR(150) NOT NULL,
    dose_mg DECIMAL(8,2) NOT NULL,
    frequency VARCHAR(50) NOT NULL CHECK (frequency IN ('once daily', 'twice daily', 'three times daily', 'as needed')),
    days_supply INT NOT NULL,
    prescribed_on DATE NOT NULL,
    FOREIGN KEY (encounter_id) REFERENCES encounters(encounter_id)
);

-- 6. VITALS
CREATE TABLE vitals (
    vital_id INT PRIMARY KEY,
    encounter_id INT NOT NULL,
    recorded_on DATE NOT NULL,
    heart_rate INT NOT NULL,
    systolic_bp INT NOT NULL,
    diastolic_bp INT NOT NULL,
    temperature_c DECIMAL(4,1) NOT NULL,
    spo2 INT NOT NULL,
    respiratory_rate INT NOT NULL,
    FOREIGN KEY (encounter_id) REFERENCES encounters(encounter_id)
);

USE hospital_db;
SHOW TABLES;

SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/patients.csv"
INTO TABLE patients
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS 
(patient_id, mrn, first_name, last_name, sex, date_of_birth, blood_type, city, insurance_type);

LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/encounters.csv"
INTO TABLE encounters
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS 
(encounter_id, patient_id, provider_id, encounter_type, admit_date, discharge_date, length_of_stay, icd10_code, diagnosis, total_charge);

LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/cleaned_claims_data.csv"
INTO TABLE claims
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS 
(claim_id, encounter_id, payer, billed_amount, allowed_amount, paid_amount, status, submitted_on, decided_on);

LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/prescriptions.csv"
INTO TABLE prescriptions
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS 
(prescription_id, encounter_id, drug_name, dose_mg, frequency, days_supply, prescribed_on);

LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/vitals.csv"
INTO TABLE vitals
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS 
(vital_id, encounter_id, recorded_on, heart_rate, systolic_bp, diastolic_bp,  temperature_c, spo2, respiratory_rate);


select count(*) from patients;
select count(*) from providers;
select count(*) from encounters;
select count(*) from claims;
select count(*) from prescriptions;
select count(*) from vitals;


-- Q1. What is the total number of registered patients?
SELECT COUNT(*) AS total_patients
FROM patients;

SELECT total_patients 
FROM
(SELECT COUNT(*) AS total_patients
FROM patients) AS total_no_of_patients;

WITH total_no_of_patients AS
(SELECT COUNT(*) AS total_patients
FROM patients) 
SELECT * FROM total_no_of_patients ;

-- Q2.What is the gender-wise distribution of registered patients, in terms of both count and percentage?
SELECT sex, COUNT(*) AS total_patients, ROUND(COUNT(*)*100.0/ (SELECT COUNT(*) FROM patients),2) as percentage
FROM patients
GROUP BY sex
order by total_patients DESC;

CREATE VIEW GenderDistribution AS
SELECT sex,COUNT(*) AS total_patients,
ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM patients),2) AS percentage
FROM patients
GROUP BY sex;
SELECT *
FROM GenderDistribution;

DELIMITER //
CREATE PROCEDURE GenderWiseDistribution()
BEGIN
SELECT sex,COUNT(*) AS total_patients,
ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM patients),2) AS percentage
FROM patients
GROUP BY sex;
END //
DELIMITER ;
CALL GenderWiseDistribution();

-- Q3. What is the distribution of patients across different insurance types?
SELECT insurance_type , COUNT(*) AS total_patients
FROM patients
GROUP BY insurance_type
ORDER BY total_patients DESC;

CREATE VIEW insurance_distribution AS
SELECT insurance_type, COUNT(*) AS total_patients
FROM patients
GROUP BY insurance_type;
SELECT *
FROM insurance_distribution
ORDER BY total_patients DESC;

WITH insurance_summary AS 
(SELECT insurance_type, COUNT(*) AS total_patients
FROM patients
GROUP BY insurance_type)
SELECT *
FROM insurance_summary
ORDER BY total_patients DESC;

-- Q4. Which cities have the highest number of registered patients?
SELECT city , COUNT(*) AS total_patients
FROM patients
GROUP BY city 
Order BY total_patients DESC
LIMIT 10;
 
SELECT *
FROM (SELECT city, COUNT(*) AS total_patients
FROM patients
GROUP BY city) AS city_summary
ORDER BY total_patients DESC
LIMIT 10;

DELIMITER //
CREATE PROCEDURE TopPatientCities()
BEGIN
SELECT city, COUNT(*) AS total_patients
FROM patients
GROUP BY city
ORDER BY total_patients DESC
LIMIT 10;
END //
DELIMITER ;
CALL TopPatientCities();

-- Q5. Which patients have visited the hospital more than five times?
SELECT p.patient_id, CONCAT(p.first_name , " ", p.last_name) AS patient_name, COUNT(e.encounter_id) AS total_visits
FROM patients AS p
JOIN encounters AS e
ON p.patient_id = e.patient_id
GROUP BY p.patient_id,p.first_name,p.last_name
HAVING COUNT(e.encounter_id) > 5
ORDER BY total_visits DESC;

CREATE VIEW FrequentVisitors AS
SELECT p.patient_id,
CONCAT(p.first_name, " ", p.last_name) AS patient_name,
COUNT(e.encounter_id) AS total_visits
FROM patients AS p
JOIN encounters AS e
ON p.patient_id = e.patient_id
GROUP BY p.patient_id, p.first_name, p.last_name
HAVING COUNT(e.encounter_id) > 5;
SELECT *
FROM FrequentVisitors
ORDER BY total_visits DESC;

-- Q6. How many encounters fall under each encounter type?
SELECT encounter_type, COUNT(*) AS total_encounters
FROM encounters
GROUP BY encounter_type
ORDER BY total_encounters DESC;

CREATE OR REPLACE VIEW encounter_type_summary AS
SELECT encounter_type, COUNT(*) AS total_encounters
FROM encounters
GROUP BY encounter_type;
SELECT *
FROM encounter_type_summary
ORDER BY total_encounters DESC;

WITH encounter_summary AS 
(SELECT encounter_type, COUNT(*) AS total_encounters
FROM encounters
GROUP BY encounter_type)
SELECT encounter_type, total_encounters
FROM encounter_summary
ORDER BY total_encounters DESC;

-- Q7. What is the average length of stay for each encounter type?
SELECT encounter_type, ROUND(AVG(length_of_stay),2) AS avg_length_of_stay
FROM encounters
GROUP BY encounter_type
ORDER BY avg_length_of_stay DESC;

DELIMITER //
CREATE PROCEDURE avg_stay()
BEGIN
SELECT encounter_type, ROUND(AVG(length_of_stay),2) AS avg_length_of_stay
FROM encounters
GROUP BY encounter_type
ORDER BY avg_length_of_stay DESC;
END //
DELIMITER ;
CALL avg_stay();

-- Q8. Which departments handle the highest number of encounters?
SELECT pr.department, COUNT(e.encounter_id) AS total_encounters
FROM providers as pr
JOIN encounters as e
ON pr.provider_id= e.provider_id
GROUP BY pr.department
ORDER BY total_encounters DESC;

CREATE OR REPLACE VIEW department_wise_encounters as 
SELECT pr.department, COUNT(e.encounter_id) AS total_encounters
FROM providers as pr
JOIN encounters as e
ON pr.provider_id = e.provider_id
GROUP BY pr.department;
SELECT *
FROM department_wise_encounters
ORDER BY total_encounters DESC;

WITH department_summary AS 
(SELECT pr.department, COUNT(e.encounter_id) AS total_encounters
FROM providers as pr
JOIN encounters as e
ON pr.provider_id = e.provider_id
GROUP BY pr.department)
SELECT department, total_encounters
FROM department_summary
ORDER BY total_encounters DESC;

-- Q9. Who are the top 10 providers based on the number of encounters?
SELECT pr.provider_id, pr.full_name, pr.specialty, pr.department,COUNT(e.encounter_id) AS total_encounters
FROM providers as pr
JOIN encounters as e
ON pr.provider_id = e.provider_id
GROUP BY pr.provider_id, pr.full_name, pr.specialty, pr.department
ORDER BY total_encounters DESC
LIMIT 10;

CREATE VIEW provider_encounters AS
SELECT pr.provider_id, pr.full_name, pr.specialty, pr.department, COUNT(e.encounter_id) AS total_encounters
FROM providers AS pr
JOIN encounters AS e
ON pr.provider_id = e.provider_id
GROUP BY pr.provider_id, pr.full_name, pr.specialty, pr.department;
SELECT *
FROM provider_encounters
ORDER BY total_encounters DESC
LIMIT 10;

WITH provider_summary AS 
(SELECT pr.provider_id,pr.full_name,pr.specialty,pr.department,COUNT(e.encounter_id) AS total_encounters
FROM providers AS pr
JOIN encounters AS e
ON pr.provider_id = e.provider_id
GROUP BY pr.provider_id,pr.full_name,pr.specialty,pr.department)
SELECT *
FROM provider_summary
ORDER BY total_encounters DESC
LIMIT 10;

-- Q10. What are the top 10 most frequently recorded diagnoses in the hospital?
SELECT diagnosis, COUNT(*) AS diagnosis_count
FROM encounters
GROUP BY diagnosis
ORDER BY diagnosis_count DESC
LIMIT 10;

CREATE VIEW Top_Diagnoses AS
SELECT diagnosis,COUNT(*) AS diagnosis_count
FROM encounters
GROUP BY diagnosis;
SELECT *
FROM Top_Diagnoses
ORDER BY diagnosis_count DESC
LIMIT 10;

DELIMITER //
CREATE PROCEDURE TopDiagnoses()
BEGIN
SELECT diagnosis,COUNT(*) AS diagnosis_count
FROM encounters
GROUP BY diagnosis
ORDER BY diagnosis_count DESC
LIMIT 10;
END // 
DELIMITER ;
CALL TopDiagnoses();

-- Q11. Which encounter types generate the highest total hospital charges?
SELECT encounter_type, SUM(total_charge) AS hospital_charges
FROM encounters
GROUP BY encounter_type
ORDER BY hospital_charges DESC;

CREATE VIEW encounter_revenue AS
SELECT encounter_type, SUM(total_charge) AS total_revenue
FROM encounters
GROUP BY encounter_type;
SELECT *
FROM encounter_revenue
ORDER BY total_revenue DESC;

WITH revenue_summary AS 
(SELECT encounter_type, SUM(total_charge) AS total_revenue
FROM encounters
GROUP BY encounter_type)
SELECT *
FROM revenue_summary
ORDER BY total_revenue DESC;

-- Q12. What is the distribution of claims by status?
SELECT status, COUNT(*) AS total_claims
FROM claims
GROUP BY status
ORDER BY total_claims DESC;

CREATE VIEW claim_status AS
SELECT status,COUNT(*) AS total_claims
FROM claims
GROUP BY status;
SELECT *
FROM claim_status
ORDER BY total_claims DESC;

WITH claim_summary AS
(SELECT status, COUNT(*) AS total_claims
FROM claims
GROUP BY status)
SELECT *
FROM claim_summary
ORDER BY total_claims DESC;

-- Q13. What are the total billed amounts, total paid amounts, and billing-to-payment gaps for each insurance payer?
SELECT  c.payer,
SUM(c.billed_amount) AS total_bill,
SUM(c.paid_amount) AS total_amt_paid,
SUM(c.billed_amount - c.paid_amount) AS billing_payment_gap
FROM claims AS c
GROUP BY c.payer
ORDER BY billing_payment_gap DESC; 

SELECT payer, total_bill, total_amt_paid, (total_bill - total_amt_paid) AS billing_payment_gap
FROM (SELECT c.payer,
SUM(c.billed_amount) AS total_bill,
SUM(c.paid_amount) AS total_amt_paid
FROM claims AS c
GROUP BY c.payer) AS payer_summary
ORDER BY billing_payment_gap DESC;

WITH payer_summary AS 
(SELECT c.payer, SUM(c.billed_amount) AS total_billed, SUM(c.paid_amount) AS total_paid
FROM claims AS c
GROUP BY c.payer)
SELECT payer, total_billed, total_paid,(total_billed - total_paid) AS billing_payment_gap
FROM payer_summary
ORDER BY billing_payment_gap DESC;

-- Q14. Which pending claims have been waiting the longest for a decision?
SELECT c.claim_id, c.payer, c.billed_amount, c.submitted_on, DATEDIFF(CURDATE(), c.submitted_on) AS pending_days
FROM claims AS c
WHERE c.status = 'pending'
ORDER BY pending_days DESC;

CREATE VIEW pending_claims AS
SELECT c.claim_id, c.payer, c.billed_amount, c.submitted_on, DATEDIFF(CURDATE(), c.submitted_on) AS pending_days
FROM claims AS c
WHERE c.status = 'pending';
SELECT * 
FROM pending_claims
ORDER BY pending_days DESC;

DELIMITER //
CREATE PROCEDURE Pending_Claims()
BEGIN
SELECT c.claim_id, c.payer, c.billed_amount, c.submitted_on, DATEDIFF(CURDATE(), c.submitted_on) AS pending_days
FROM claims AS c
WHERE c.status = 'pending'
ORDER BY pending_days DESC;
END //
DELIMITER ;
CALL Pending_Claims();

-- Q15. Which insurance payers take the longest time to process claims, based on their average claim processing time?
SELECT c.payer, COUNT(*) AS total_decided_claims, ROUND(AVG(DATEDIFF(c.decided_on, c.submitted_on)),2)  AS avg_processing_days
FROM claims AS c
GROUP BY c.payer
ORDER BY avg_processing_days DESC;

WITH claim_processing AS
(SELECT c.payer, DATEDIFF(c.decided_on, c.submitted_on) AS processing_days
FROM claims AS c )
SELECT payer, COUNT(*) AS total_decided_claims,ROUND(AVG(processing_days), 2) AS avg_processing_days
FROM claim_processing
GROUP BY payer
ORDER BY avg_processing_days DESC;

-- Q16. Which medicines are prescribed most frequently?
SELECT drug_name, COUNT(*) AS prescription_count
FROM prescriptions
GROUP BY drug_name
ORDER BY prescription_count DESC
LIMIT 10;

CREATE VIEW medicine_frequency AS
SELECT drug_name, COUNT(*) AS prescription_count
FROM prescriptions
GROUP BY drug_name;
SELECT *
FROM medicine_frequency
ORDER BY prescription_count DESC
LIMIT 10;

WITH medicine_summary AS 
(SELECT drug_name,COUNT(*) AS prescription_count
FROM prescriptions
GROUP BY drug_name)
SELECT *
FROM medicine_summary
ORDER BY prescription_count DESC
LIMIT 10;

-- Q17. Which encounter types have the highest number of prescriptions?
SELECT e.encounter_type, COUNT(p.prescription_id) AS total_prescriptions
FROM encounters AS e
JOIN prescriptions AS p
ON e.encounter_id = p.encounter_id
GROUP BY e.encounter_type
ORDER BY total_prescriptions DESC;

DELIMITER //
CREATE PROCEDURE PrescriptionsByEncounter()
BEGIN
SELECT e.encounter_type, COUNT(p.prescription_id) AS total_prescriptions
FROM encounters AS e
JOIN prescriptions AS p
ON e.encounter_id = p.encounter_id
GROUP BY e.encounter_type
ORDER BY total_prescriptions DESC;
END //
DELIMITER ;
call PrescriptionsByEncounter();

-- Q18. Which providers prescribe the highest number of medications?
SELECT pr.provider_id,pr.full_name,pr.department,COUNT(p.prescription_id) AS total_prescriptions
FROM providers AS pr
JOIN encounters AS e
ON pr.provider_id = e.provider_id
JOIN prescriptions AS p
ON e.encounter_id = p.encounter_id
GROUP BY pr.provider_id,pr.full_name,pr.department
ORDER BY total_prescriptions DESC;

-- Q19. Which hospital encounters have unusually high recorded temperatures?
SELECT e.encounter_id,e.encounter_type,e.diagnosis,ROUND(AVG(v.temperature_c), 2) AS avg_temperature
FROM encounters AS e
JOIN vitals AS v
ON e.encounter_id = v.encounter_id
GROUP BY e.encounter_id, e.encounter_type, e.diagnosis
HAVING AVG(v.temperature_c) > 38
ORDER BY avg_temperature DESC;

CREATE VIEW high_temperature_encounters AS
SELECT e.encounter_id,e.encounter_type,e.diagnosis,ROUND(AVG(v.temperature_c), 2) AS avg_temperature
FROM encounters AS e
JOIN vitals AS v
ON e.encounter_id = v.encounter_id
GROUP BY e.encounter_id, e.encounter_type, e.diagnosis
HAVING AVG(v.temperature_c) > 38;
SELECT *
FROM high_temperature_encounters
ORDER BY avg_temperature DESC;

DELIMITER //
CREATE PROCEDURE HighTemperatureEncounters()
BEGIN
SELECT e.encounter_id,e.encounter_type,e.diagnosis,ROUND(AVG(v.temperature_c), 2) AS avg_temperature
FROM encounters AS e
JOIN vitals AS v
ON e.encounter_id = v.encounter_id
GROUP BY e.encounter_id, e.encounter_type, e.diagnosis
HAVING AVG(v.temperature_c) > 38
ORDER BY avg_temperature DESC;
END //
DELIMITER ;
CALL HighTemperatureEncounters();

-- Q20. What is the distribution of patients across different blood groups?
SELECT blood_type , COUNT(*) AS total_patients
FROM patients
GROUP BY blood_type
ORDER BY total_patients DESC;

SELECT *
FROM (SELECT blood_type , COUNT(*) AS total_patients
FROM patients
GROUP BY blood_type) AS blood_summary
ORDER BY total_patients DESC;

WITH blood_summary AS 
(SELECT blood_type , COUNT(*) AS total_patients
FROM patients
GROUP BY blood_type)
SELECT *
FROM blood_summary
ORDER BY total_patients DESC;

-- Q21. Which medical specialties handle the highest number of encounters?
SELECT pr.specialty, COUNT(e.encounter_id) AS total_encounters
FROM providers AS pr
JOIN encounters AS e
ON pr.provider_id = e.provider_id
GROUP BY pr.specialty
ORDER BY total_encounters DESC;

CREATE  VIEW specialty_encounters AS
SELECT pr.specialty, COUNT(e.encounter_id) AS total_encounters
FROM providers AS pr
JOIN encounters AS e
ON pr.provider_id = e.provider_id
GROUP BY pr.specialty;
SELECT *
FROM specialty_encounters
ORDER BY total_encounters DESC;

DELIMITER //

CREATE PROCEDURE SpecialtyEncounters()
BEGIN
SELECT pr.specialty,COUNT(e.encounter_id) AS total_encounters
FROM providers AS pr
JOIN encounters AS e
ON pr.provider_id = e.provider_id
GROUP BY pr.specialty
ORDER BY total_encounters DESC;
END //
DELIMITER ;
CALL SpecialtyEncounters();

-- Q22. How do hospital encounters trend month-wise?
SELECT DATE_FORMAT(admit_date, '%Y-%m') AS encounter_month,COUNT(*) AS total_encounters
FROM encounters
GROUP BY DATE_FORMAT(admit_date, '%Y-%m')
ORDER BY encounter_month;

SELECT *
FROM
(SELECT DATE_FORMAT(admit_date, '%Y-%m') AS encounter_month,COUNT(*) AS total_encounters
FROM encounters
GROUP BY DATE_FORMAT(admit_date, '%Y-%m')) AS monthly_summary
ORDER BY encounter_month;

WITH monthly_summary AS
(SELECT DATE_FORMAT(admit_date, '%Y-%m') AS encounter_month,COUNT(*) AS total_encounters
FROM encounters
GROUP BY DATE_FORMAT(admit_date, '%Y-%m'))
SELECT *
FROM monthly_summary
ORDER BY encounter_month;

-- Q23. Which departments generate the highest average hospital charges?
SELECT pr.department,ROUND(AVG(e.total_charge), 2) AS avg_charge,SUM(e.total_charge) AS total_charges
FROM providers AS pr
JOIN encounters AS e
ON pr.provider_id = e.provider_id
GROUP BY pr.department
ORDER BY avg_charge DESC;

CREATE VIEW department_charges AS
SELECT pr.department,ROUND(AVG(e.total_charge), 2) AS avg_charge,SUM(e.total_charge) AS total_charges
FROM providers AS pr
JOIN encounters AS e
ON pr.provider_id = e.provider_id
GROUP BY pr.department;
SELECT *
FROM department_charges
ORDER BY avg_charge DESC;

DELIMITER //

CREATE PROCEDURE DepartmentCharges()
BEGIN
SELECT pr.department,ROUND(AVG(e.total_charge), 2) AS avg_charge,SUM(e.total_charge) AS total_charges
FROM providers AS pr
JOIN encounters AS e
ON pr.provider_id = e.provider_id
GROUP BY pr.department
ORDER BY avg_charge DESC;
END //
DELIMITER ;
CALL DepartmentCharges();

-- Q24. Which insurance payers have the highest claim denial percentage?
SELECT payer, COUNT(*) AS total_claims,
SUM(CASE WHEN status = 'denied' THEN 1 ELSE 0 END) AS denied_claims,
ROUND(SUM(CASE WHEN status = 'denied' THEN 1 ELSE 0 END)* 100.0 / COUNT(*), 2) AS denial_percentage
FROM claims
GROUP BY payer
ORDER BY denial_percentage DESC;

SELECT *,ROUND(denied_claims * 100.0 / total_claims, 2) AS denial_percentage
FROM
(SELECT payer,COUNT(*) AS total_claims,
SUM(CASE WHEN status = 'denied' THEN 1 ELSE 0 END)AS denied_claims
FROM claims
GROUP BY payer) AS claim_summary
ORDER BY denial_percentage DESC;

DELIMITER //
CREATE PROCEDURE PayerDenialPercentage()
BEGIN
SELECT payer,COUNT(*) AS total_claims,
SUM(CASE WHEN status = 'denied' THEN 1 ELSE 0 END) AS denied_claims,
ROUND(SUM(CASE WHEN status = 'denied' THEN 1 ELSE 0 END)* 100.0 / COUNT(*), 2) AS denial_percentage
FROM claims
GROUP BY payer
ORDER BY denial_percentage DESC;
END //
DELIMITER ;
CALL PayerDenialPercentage();

-- Q25. What is the outstanding claim amount for each claim status?
SELECT status, SUM(billed_amount) AS total_billed, SUM(paid_amount) AS total_paid, SUM(billed_amount - paid_amount) AS outstanding_amount
FROM claims
GROUP BY status
ORDER BY outstanding_amount DESC;

CREATE VIEW claim_outstanding AS
SELECT status,SUM(billed_amount) AS total_billed, SUM(paid_amount) AS total_paid, SUM(billed_amount - paid_amount) AS outstanding_amount
FROM claims
GROUP BY status;
SELECT *
FROM claim_outstanding
ORDER BY outstanding_amount DESC;

WITH claim_summary AS
( SELECT status, SUM(billed_amount) AS total_billed,  SUM(paid_amount) AS total_paid
FROM claims
GROUP BY status)
SELECT status,total_billed,total_paid,(total_billed - total_paid) AS outstanding_amount
FROM claim_summary
ORDER BY outstanding_amount DESC;

-- Q26. What is the diagnosis-wise distribution across different encounter types?
SELECT encounter_type,diagnosis,COUNT(*) AS diagnosis_count
FROM encounters
GROUP BY encounter_type, diagnosis
ORDER BY encounter_type, diagnosis_count DESC;

DELIMITER //

CREATE PROCEDURE DiagnosisDistribution()
BEGIN
SELECT encounter_type,diagnosis,COUNT(*) AS diagnosis_count
FROM encounters
GROUP BY encounter_type, diagnosis
ORDER BY encounter_type, diagnosis_count DESC;
END //
DELIMITER ;
CALL DiagnosisDistribution();

-- Q27. What are the average vital measurements across different encounter types?
SELECT e.encounter_type,
ROUND(AVG(v.heart_rate), 2) AS avg_heart_rate,
ROUND(AVG(v.systolic_bp), 2) AS avg_systolic_bp,
ROUND(AVG(v.diastolic_bp), 2) AS avg_diastolic_bp,
ROUND(AVG(v.temperature_c), 2) AS avg_temperature,
ROUND(AVG(v.spo2), 2) AS avg_spo2,
ROUND(AVG(v.respiratory_rate), 2) AS avg_respiratory_rate
FROM encounters AS e
JOIN vitals AS v
ON e.encounter_id = v.encounter_id
GROUP BY e.encounter_type;

-- Q28. Which diagnoses contribute the highest total hospital charges?
SELECT diagnosis,SUM(total_charge) AS total_revenue
FROM encounters
GROUP BY diagnosis
ORDER BY total_revenue DESC
LIMIT 10;

SELECT *
FROM
( SELECT diagnosis,SUM(total_charge) AS total_charges
FROM encounters
GROUP BY diagnosis) AS diagnosis_charges
ORDER BY total_charges DESC
LIMIT 10;

-- 29. Which encounter types have the lowest average hospital charges?
SELECT encounter_type, ROUND(AVG(total_charge), 2) AS avg_charge
FROM encounters
GROUP BY encounter_type
ORDER BY avg_charge;

CREATE VIEW EncounterAvgCharges AS
SELECT encounter_type,ROUND(AVG(total_charge), 2) AS avg_charge
FROM encounters
GROUP BY encounter_type;
SELECT *
FROM EncounterAvgCharges
ORDER BY avg_charge;

DELIMITER //

CREATE PROCEDURE LowestAvgCharges()
BEGIN
SELECT encounter_type,ROUND(AVG(total_charge), 2) AS avg_charge
FROM encounters
 GROUP BY encounter_type
ORDER BY avg_charge;
END //
DELIMITER ;
CALL LowestAvgCharges();

-- Q30. Which encounters have recorded oxygen saturation below 90%?
SELECT e.encounter_id, e.patient_id,e.encounter_type,v.recorded_on,v.spo2
FROM encounters AS e
JOIN vitals AS v
ON e.encounter_id = v.encounter_id
WHERE v.spo2 < 90
ORDER BY v.spo2 ASC;

CREATE VIEW LowOxygenSaturation AS
SELECT e.encounter_id, e.patient_id,e.encounter_type,v.recorded_on,v.spo2
FROM encounters AS e
JOIN vitals AS v
ON e.encounter_id = v.encounter_id
WHERE v.spo2 < 90
ORDER BY v.spo2 ASC;
SELECT *
FROM LowOxygenSaturation
ORDER BY spo2 ASC;

WITH LowOxygen AS (SELECT encounter_id, recorded_on, spo2
FROM vitals
WHERE spo2 < 90)
SELECT e.encounter_id, e.patient_id,e.encounter_type,v.recorded_on,v.spo2
FROM encounters AS e
JOIN vitals AS v
ON e.encounter_id = v.encounter_id
WHERE v.spo2 < 90
ORDER BY v.spo2 ASC;
 
 
 select count(*) from patients;
 select * 
 from patients 
 limit 1,9;