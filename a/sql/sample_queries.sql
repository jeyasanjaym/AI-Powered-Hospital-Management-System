-- Example queries for the JM Hospital database.
-- Run these after importing hospital_management.sql.

USE jm_hospital;

-- Patients booked with a cardiologist
SELECT
    p.full_name AS patient_name,
    d.full_name AS doctor_name,
    a.appointment_date,
    a.status
FROM appointments a
INNER JOIN patients p ON p.patient_id = a.patient_id
INNER JOIN doctors d ON d.doctor_id = a.doctor_id
INNER JOIN departments dep ON dep.department_id = d.department_id
WHERE dep.department_name = 'Cardiology'
ORDER BY a.appointment_date;

-- How many appointments each doctor has
SELECT
    d.full_name,
    COUNT(a.appointment_id) AS appointment_count
FROM doctors d
LEFT JOIN appointments a ON a.doctor_id = d.doctor_id
GROUP BY d.doctor_id, d.full_name
ORDER BY appointment_count DESC;

-- Medicines that are running low
SELECT medicine_name, category, stock_qty, unit_price
FROM medicines
WHERE stock_qty < 200
ORDER BY stock_qty ASC;

-- Insurance claims that have already been paid
SELECT
    ia.fullName,
    ia.insuranceType,
    ic.claim_amount,
    ic.claim_date,
    ic.claim_status
FROM insurance_claims ic
INNER JOIN insurance_applications ia ON ia.application_id = ic.application_id
WHERE ic.claim_status = 'Paid';

-- Registration search by city
SELECT full_name, email, phone_number, city, state
FROM registrations_info
WHERE city = 'Chennai';

-- Update stock after a medicine is issued
UPDATE medicines
SET stock_qty = stock_qty - 1
WHERE medicine_name = 'Paracetamol 500mg' AND stock_qty > 0;

-- Mark a finished visit as completed
UPDATE appointments
SET status = 'Completed'
WHERE appointment_id = 2 AND status = 'Scheduled';
