-- =========================================================
-- DATABASE INITIALIZATION
-- =========================================================
CREATE DATABASE hospital_management;
USE hospital_management;


-- =========================================================
-- PART 2: DATA EXPLORATION & UNDERSTANDING
-- =========================================================

-- 2.1 EXPLORING THE PATIENT TABLE

-- Business Question:
-- How many patients are registered in the system?
SELECT COUNT(*) AS total_patients
FROM patients;

-- Preview sample patient records to understand data structure
SELECT *
FROM patients
LIMIT 10;

-- Business Question:
-- Who are the most recently registered patients
-- (last 30 days based on latest available registration date)?
SELECT *
FROM patients
WHERE registration_date >= (
    SELECT MAX(registration_date) - INTERVAL 30 DAY
    FROM patients
)
ORDER BY registration_date DESC;


-- =========================================================
-- 2.2 EXPLORING THE DOCTOR TABLE
-- =========================================================

-- Business Question:
-- How many doctors are available in the hospital?
SELECT COUNT(*) AS total_doctors
FROM doctors;

-- Business Question:
-- What medical specializations are offered?
SELECT DISTINCT specialization
FROM doctors;

-- Business Question:
-- Which doctors are most experienced?
SELECT 
  CONCAT(first_name, ' ', last_name) AS doctor_name,
  specialization,
  years_experience
FROM doctors
ORDER BY years_experience DESC;


-- =========================================================
-- 2.3 EXPLORING THE APPOINTMENTS TABLE
-- =========================================================

-- Business Question:
-- What is the total number of appointments?
SELECT COUNT(*) AS total_appointments
FROM appointments;

-- Business Question:
-- What is the distribution of appointment statuses?
SELECT status, COUNT(*) AS appointment_count
FROM appointments
GROUP BY status;

-- Business Question:
-- What appointments occurred in the most recent 7-day window
-- based on latest available appointment date?
SELECT *
FROM appointments
WHERE appointment_date >= (
    SELECT MAX(appointment_date) - INTERVAL 7 DAY
    FROM appointments
)
ORDER BY appointment_date DESC;


-- =========================================================
-- 2.4 EXPLORING THE TREATMENTS TABLE
-- =========================================================

-- Business Question:
-- How many treatments have been recorded?
SELECT COUNT(*) AS total_treatments
FROM treatments;

-- Business Question:
-- What are the most common treatment types?
SELECT treatment_type, COUNT(*) AS treatment_count
FROM treatments
GROUP BY treatment_type
ORDER BY treatment_count DESC;

-- Business Question:
-- What is the cost range and average cost of treatments?
SELECT
  MIN(cost) AS min_cost,
  MAX(cost) AS max_cost,
  AVG(cost) AS avg_cost
FROM treatments;


-- =========================================================
-- 2.5 EXPLORING THE BILLING TABLE
-- =========================================================

-- Business Question:
-- How many billing records exist?
SELECT COUNT(*) AS total_bills
FROM billing;

-- Business Question:
-- What is the distribution of billing payment statuses?
SELECT payment_status, COUNT(*) AS bill_count
FROM billing
GROUP BY payment_status;

-- Business Question:
-- What is the billing amount distribution?
SELECT
  MIN(amount) AS min_bill,
  MAX(amount) AS max_bill,
  AVG(amount) AS avg_bill
FROM billing;

-- Business Question:
-- How many registered patients have never booked an appointment?
SELECT COUNT(*) AS patients_without_appointments
FROM patients p
LEFT JOIN appointments a ON p.patient_id = a.patient_id
WHERE a.appointment_id IS NULL;


-- =========================================================
-- PART 3: PATIENT & DOCTOR SEGMENTATION ANALYSIS
-- =========================================================

-- Business Question:
-- Are there addresses with repeat patient registrations?
SELECT 
  address,
  COUNT(*) AS patient_count
FROM patients
GROUP BY address
HAVING COUNT(*) > 1
ORDER BY patient_count DESC;

-- Business Question:
-- What is the age of each patient?
SELECT
  patient_id,
  CONCAT(first_name, ' ', last_name) AS patient_name,
  gender,
  TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) AS age
FROM patients;

-- Business Question:
-- How are patients distributed across age groups?
SELECT
  CASE
    WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) < 18 THEN 'Under 18'
    WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 18 AND 35 THEN '18-35'
    WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 36 AND 55 THEN '36-55'
    ELSE '56+'
  END AS age_group,
  COUNT(*) AS patient_count
FROM patients
GROUP BY age_group
ORDER BY patient_count DESC;

-- Business Question:
-- What email domains are most common among patients?
SELECT 
  SUBSTRING_INDEX(email, '@', -1) AS email_domain,
  COUNT(*) AS patient_count
FROM patients
GROUP BY email_domain
ORDER BY patient_count DESC;

-- Business Question:
-- How many patients registered each month?
SELECT
  YEAR(registration_date) AS year,
  MONTH(registration_date) AS month,
  COUNT(*) AS patient_count
FROM patients
GROUP BY year, month
ORDER BY year, month;

-- Most recently registered patients
SELECT
  patient_id,
  CONCAT(first_name, ' ', last_name) AS patient_name,
  registration_date
FROM patients
ORDER BY registration_date DESC
LIMIT 5;

-- Earliest registered patients
SELECT
  patient_id,
  CONCAT(first_name, ' ', last_name) AS patient_name,
  registration_date
FROM patients
ORDER BY registration_date ASC
LIMIT 5;

-- Business Question:
-- Which specializations handle the most appointments?
SELECT
  d.specialization,
  COUNT(a.appointment_id) AS total_appointments
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
GROUP BY d.specialization
ORDER BY total_appointments DESC;

-- Business Question:
-- How is doctor experience distributed by specialization?
SELECT
  specialization,
  COUNT(*) AS total_doctors,
  SUM(CASE WHEN years_experience >= 15 THEN 1 ELSE 0 END) AS senior_doctors,
  SUM(CASE WHEN years_experience <= 5 THEN 1 ELSE 0 END) AS junior_doctors
FROM doctors
GROUP BY specialization;

-- Business Question:
-- Are there specializations with limited doctor coverage?
SELECT
  specialization,
  COUNT(*) AS total_doctors
FROM doctors
GROUP BY specialization
HAVING COUNT(*) <= 2;


-- =========================================================
-- PART 4: CROSS-TABLE OPERATIONAL ANALYSIS
-- =========================================================

-- Business Question:
-- View appointment details with patient and doctor information
SELECT
  a.appointment_id,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
  d.specialization,
  a.appointment_date,
  a.appointment_time,
  a.reason_for_visit,
  a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
ORDER BY a.appointment_date DESC
LIMIT 5;

-- Business Question:
-- What is the workload distribution among doctors?
SELECT
  CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
  d.specialization,
  COUNT(a.appointment_id) AS total_appointments
FROM doctors d
LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, doctor_name, d.specialization
ORDER BY total_appointments DESC;

-- Business Question:
-- Are there treatments without corresponding billing (revenue leakage)?
SELECT
  t.treatment_id,
  t.appointment_id,
  t.treatment_type,
  t.cost,
  t.treatment_date
FROM treatments t
LEFT JOIN billing b ON t.treatment_id = b.treatment_id
WHERE b.bill_id IS NULL;

-- Business Question:
-- Track the complete patient journey from appointment to billing
SELECT
  p.patient_id,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  a.appointment_id,
  a.appointment_date,
  a.status AS appointment_status,
  t.treatment_id,
  t.treatment_type,
  t.cost AS treatment_cost,
  b.bill_id,
  b.amount AS billed_amount,
  b.payment_status
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
LEFT JOIN treatments t ON a.appointment_id = t.appointment_id
LEFT JOIN billing b ON t.treatment_id = b.treatment_id
ORDER BY p.patient_id, a.appointment_date;


-- =========================================================
-- PART 5: FINANCIAL PERFORMANCE ANALYSIS
-- =========================================================

-- Business Question:
-- What is the total realized revenue?
SELECT
  SUM(amount) AS total_revenue
FROM billing
WHERE payment_status = 'Paid';

-- Business Question:
-- What is the billing risk due to payment status?
SELECT
  payment_status,
  COUNT(*) AS bill_count,
  SUM(amount) AS total_amount
FROM billing
GROUP BY payment_status;

-- Business Question:
-- Who are the highest revenue-generating patients?
SELECT
  p.patient_id,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  SUM(b.amount) AS total_spent
FROM patients p
JOIN billing b ON p.patient_id = b.patient_id
WHERE b.payment_status = 'Paid'
GROUP BY p.patient_id, patient_name
ORDER BY total_spent DESC;

-- Business Question:
-- Which treatment types generate the most revenue?
SELECT
  t.treatment_type,
  SUM(b.amount) AS total_revenue
FROM treatments t
JOIN billing b ON t.treatment_id = b.treatment_id
WHERE b.payment_status = 'Paid'
GROUP BY t.treatment_type
ORDER BY total_revenue DESC;

-- Business Question:
-- How effectively do appointments convert into revenue?
SELECT
  COUNT(DISTINCT a.appointment_id) AS total_appointments,
  COUNT(DISTINCT b.bill_id) AS total_bills,
  SUM(b.amount) AS total_revenue
FROM appointments a
LEFT JOIN treatments t ON a.appointment_id = t.appointment_id
LEFT JOIN billing b ON t.treatment_id = b.treatment_id
WHERE b.payment_status = 'Paid';


-- =========================================================
-- PART 6: RISK & ANOMALY DETECTION
-- =========================================================

-- Appointment drop-off analysis
SELECT
  status,
  COUNT(*) AS appointment_count
FROM appointments
GROUP BY status
ORDER BY appointment_count DESC;

-- Failed payment risk analysis
SELECT
  COUNT(*) AS failed_bill_count,
  SUM(amount) AS failed_amount
FROM billing
WHERE payment_status = 'Failed';

-- High-cost treatment outlier detection
SELECT
  treatment_id,
  treatment_type,
  cost
FROM treatments
WHERE cost > (
  SELECT AVG(cost) + 2 * STDDEV(cost)
  FROM treatments
);

-- Patients with only one appointment (retention risk)
SELECT
  p.patient_id,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  COUNT(a.appointment_id) AS appointment_count
FROM patients p
LEFT JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, patient_name
HAVING appointment_count = 1;


-- =========================================================
-- PART 7: TIME-SERIES & RANKING ANALYSIS
-- =========================================================

-- Top doctors by appointment volume
SELECT
  CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
  d.specialization,
  COUNT(a.appointment_id) AS total_appointments
FROM doctors d
JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, doctor_name, d.specialization
ORDER BY total_appointments DESC
LIMIT 5;

-- VIP patient ranking by spending
SELECT
  p.patient_id,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  SUM(b.amount) AS total_spent,
  RANK() OVER (ORDER BY SUM(b.amount) DESC) AS spending_rank
FROM patients p
JOIN billing b ON p.patient_id = b.patient_id
WHERE b.payment_status = 'Paid'
GROUP BY p.patient_id, patient_name;

-- Treatment frequency ranking
SELECT
  treatment_type,
  COUNT(*) AS treatment_count,
  RANK() OVER (ORDER BY COUNT(*) DESC) AS frequency_rank
FROM treatments
GROUP BY treatment_type;

-- Monthly appointment trends
SELECT
  YEAR(appointment_date) AS year,
  MONTH(appointment_date) AS month,
  COUNT(*) AS appointment_count
FROM appointments
GROUP BY year, month
ORDER BY year, month;

-- Appointment distribution by weekday
SELECT
  DAYNAME(appointment_date) AS day_of_week,
  COUNT(*) AS appointment_count
FROM appointments
GROUP BY day_of_week;

-- Monthly revenue trend
SELECT
  YEAR(bill_date) AS year,
  MONTH(bill_date) AS month,
  SUM(amount) AS total_revenue
FROM billing
WHERE payment_status = 'Paid'
GROUP BY year, month
ORDER BY year, month;

-- Appointment sequence per patient
SELECT
  patient_id,
  appointment_id,
  appointment_date,
  ROW_NUMBER() OVER (PARTITION BY patient_id ORDER BY appointment_date) AS visit_number
FROM appointments;

-- Gap between patient visits
SELECT
  patient_id,
  appointment_date,
  DATEDIFF(
    appointment_date,
    LAG(appointment_date) OVER (PARTITION BY patient_id ORDER BY appointment_date)
  ) AS days_between_visits
FROM appointments;


-- =========================================================
-- PART 8: REUSABLE ANALYTICS (CTEs & VIEWS)
-- =========================================================

-- Patient Lifetime Value CTE
WITH patient_ltv AS (
  SELECT
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    COUNT(DISTINCT a.appointment_id) AS total_visits,
    SUM(b.amount) AS total_spent,
    AVG(b.amount) AS avg_spend
  FROM patients p
  LEFT JOIN appointments a ON p.patient_id = a.patient_id
  LEFT JOIN billing b ON p.patient_id = b.patient_id AND b.payment_status = 'Paid'
  GROUP BY p.patient_id, patient_name
)
SELECT * FROM patient_ltv;

-- Doctor Performance CTE
WITH doctor_perf AS (
  SELECT
    d.doctor_id,
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    d.specialization,
    COUNT(a.appointment_id) AS total_appointments,
    SUM(b.amount) AS total_revenue
  FROM doctors d
  LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
  LEFT JOIN treatments t ON a.appointment_id = t.appointment_id
  LEFT JOIN billing b ON t.treatment_id = b.treatment_id AND b.payment_status = 'Paid'
  GROUP BY d.doctor_id, doctor_name, d.specialization
)
SELECT * FROM doctor_perf;

-- Patient Risk Segmentation CTE
WITH patient_risk AS (
  SELECT
    p.patient_id,
    MAX(a.appointment_date) AS last_visit,
    SUM(CASE WHEN a.status IN ('Cancelled','No-show') THEN 1 ELSE 0 END) AS dropoffs,
    SUM(CASE WHEN b.payment_status = 'Pending' THEN 1 ELSE 0 END) AS pending_payments
  FROM patients p
  LEFT JOIN appointments a ON p.patient_id = a.patient_id
  LEFT JOIN billing b ON p.patient_id = b.patient_id
  GROUP BY p.patient_id
)
SELECT *
FROM patient_risk
WHERE
  DATEDIFF(CURDATE(), last_visit) > 180
  OR dropoffs >= 2
  OR pending_payments >= 1;

-- Patient 360 View
CREATE VIEW patient_360 AS
SELECT
  p.patient_id,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  COUNT(DISTINCT a.appointment_id) AS total_appointments,
  SUM(b.amount) AS total_spent,
  MAX(a.appointment_date) AS last_visit
FROM patients p
LEFT JOIN appointments a ON p.patient_id = a.patient_id
LEFT JOIN billing b ON p.patient_id = b.patient_id AND b.payment_status = 'Paid'
GROUP BY p.patient_id, patient_name;

SELECT * FROM patient_360;

-- Monthly Revenue View
CREATE VIEW monthly_revenue AS
SELECT
  YEAR(bill_date) AS year,
  MONTH(bill_date) AS month,
  SUM(amount) AS total_revenue
FROM billing
WHERE payment_status = 'Paid'
GROUP BY year, month;

SELECT * FROM monthly_revenue;
