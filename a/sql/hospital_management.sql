-- JM Hospital Management System
-- Import this file in MySQL Workbench or phpMyAdmin, or run:
--   mysql -u root -p < a/sql/hospital_management.sql
-- Re-importing rebuilds the database and replaces the sample rows.

DROP DATABASE IF EXISTS jm_hospital;
CREATE DATABASE jm_hospital;
USE jm_hospital;

-- ---------------------------------------------------------------------------
-- Departments and doctors
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS departments (
    department_id   INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    floor_no        VARCHAR(20),
    head_doctor     VARCHAR(120)
);

CREATE TABLE IF NOT EXISTS doctors (
    doctor_id        INT AUTO_INCREMENT PRIMARY KEY,
    full_name        VARCHAR(120) NOT NULL,
    specialization   VARCHAR(100) NOT NULL,
    department_id    INT,
    phone            VARCHAR(20),
    email            VARCHAR(120) UNIQUE,
    consultation_fee DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    available_days   VARCHAR(80) DEFAULT 'Mon-Sat',
    CONSTRAINT fk_doctor_department
        FOREIGN KEY (department_id) REFERENCES departments (department_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- ---------------------------------------------------------------------------
-- Patients and the registration form (register.php)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS patients (
    patient_id    INT AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(120) NOT NULL,
    email         VARCHAR(120),
    phone         VARCHAR(20),
    address       VARCHAR(255),
    city          VARCHAR(80),
    state         VARCHAR(80),
    date_of_birth DATE,
    gender        ENUM('Male', 'Female', 'Other') DEFAULT 'Other',
    registered_on TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS registrations_info (
    registration_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(120) NOT NULL,
    email           VARCHAR(120) NOT NULL,
    phone_number    VARCHAR(20) NOT NULL,
    address         VARCHAR(255) NOT NULL,
    city            VARCHAR(80) NOT NULL,
    state           VARCHAR(80) NOT NULL,
    registered_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------------
-- Appointments, medicines, prescriptions
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS appointments (
    appointment_id   INT AUTO_INCREMENT PRIMARY KEY,
    patient_id       INT NOT NULL,
    doctor_id        INT NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status           ENUM('Scheduled', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Scheduled',
    reason           VARCHAR(255),
    CONSTRAINT fk_appointment_patient
        FOREIGN KEY (patient_id) REFERENCES patients (patient_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_appointment_doctor
        FOREIGN KEY (doctor_id) REFERENCES doctors (doctor_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS medicines (
    medicine_id   INT AUTO_INCREMENT PRIMARY KEY,
    medicine_name VARCHAR(120) NOT NULL,
    category      VARCHAR(80),
    unit_price    DECIMAL(10, 2) NOT NULL,
    stock_qty     INT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT NOT NULL,
    medicine_id     INT NOT NULL,
    dosage          VARCHAR(80) NOT NULL,
    duration_days   INT NOT NULL,
    CONSTRAINT fk_prescription_appointment
        FOREIGN KEY (appointment_id) REFERENCES appointments (appointment_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_prescription_medicine
        FOREIGN KEY (medicine_id) REFERENCES medicines (medicine_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------------
-- Insurance forms (submit_form.php and insurance_form_submit.php)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS insurance_applications (
    application_id INT AUTO_INCREMENT PRIMARY KEY,
    fullName       VARCHAR(120) NOT NULL,
    email          VARCHAR(120) NOT NULL,
    phone          VARCHAR(20) NOT NULL,
    address        VARCHAR(255) NOT NULL,
    dob            DATE,
    insuranceType  VARCHAR(100) NOT NULL,
    medicalHistory TEXT,
    status         ENUM('Pending', 'Approved', 'Rejected') NOT NULL DEFAULT 'Pending',
    submitted_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS patientinfodetails (
    detail_id      INT AUTO_INCREMENT PRIMARY KEY,
    fullName       VARCHAR(120) NOT NULL,
    email          VARCHAR(120) NOT NULL,
    phone          VARCHAR(20) NOT NULL,
    address        VARCHAR(255) NOT NULL,
    dob            DATE,
    insuranceType  VARCHAR(100) NOT NULL,
    medicalHistory TEXT,
    submitted_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS insurance_claims (
    claim_id       INT AUTO_INCREMENT PRIMARY KEY,
    application_id INT,
    claim_amount   DECIMAL(10, 2) NOT NULL,
    claim_date     DATE NOT NULL,
    diagnosis      VARCHAR(255),
    claim_status   ENUM('Submitted', 'Under Review', 'Paid', 'Denied') NOT NULL DEFAULT 'Submitted',
    CONSTRAINT fk_claim_application
        FOREIGN KEY (application_id) REFERENCES insurance_applications (application_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- ---------------------------------------------------------------------------
-- Indexes used by search and reports
-- ---------------------------------------------------------------------------
CREATE INDEX idx_patients_name ON patients (full_name);
CREATE INDEX idx_appointments_date ON appointments (appointment_date, status);
CREATE INDEX idx_registrations_email ON registrations_info (email);
CREATE INDEX idx_claims_status ON insurance_claims (claim_status);

-- ---------------------------------------------------------------------------
-- Views
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW doctor_schedule AS
SELECT
    d.full_name AS doctor_name,
    dep.department_name,
    p.full_name AS patient_name,
    a.appointment_date,
    a.appointment_time,
    a.status,
    a.reason
FROM appointments a
JOIN doctors d ON d.doctor_id = a.doctor_id
LEFT JOIN departments dep ON dep.department_id = d.department_id
JOIN patients p ON p.patient_id = a.patient_id;

CREATE OR REPLACE VIEW department_revenue AS
SELECT
    dep.department_name,
    COUNT(a.appointment_id) AS total_appointments,
    SUM(CASE WHEN a.status = 'Completed' THEN d.consultation_fee ELSE 0 END) AS completed_fee_total
FROM departments dep
JOIN doctors d ON d.department_id = dep.department_id
LEFT JOIN appointments a ON a.doctor_id = d.doctor_id
GROUP BY dep.department_id, dep.department_name;

-- ---------------------------------------------------------------------------
-- Sample data
-- ---------------------------------------------------------------------------
INSERT INTO departments (department_name, floor_no, head_doctor) VALUES
    ('Cardiology', '2', 'Dr. Meera Krishnan'),
    ('Orthopedics', '3', 'Dr. Arjun Patel'),
    ('Pediatrics', '1', 'Dr. Ananya Rao'),
    ('General Medicine', '1', 'Dr. Sanjay Kumar'),
    ('Emergency', 'G', 'Dr. Priya Nair');

INSERT INTO doctors (full_name, specialization, department_id, phone, email, consultation_fee, available_days) VALUES
    ('Dr. Meera Krishnan', 'Cardiologist', 1, '9840011111', 'meera.krishnan@jmhospital.local', 800.00, 'Mon-Fri'),
    ('Dr. Arjun Patel', 'Orthopedic Surgeon', 2, '9840022222', 'arjun.patel@jmhospital.local', 700.00, 'Tue-Sat'),
    ('Dr. Ananya Rao', 'Pediatrician', 3, '9840033333', 'ananya.rao@jmhospital.local', 500.00, 'Mon-Sat'),
    ('Dr. Sanjay Kumar', 'General Physician', 4, '9840044444', 'sanjay.kumar@jmhospital.local', 400.00, 'Mon-Sat'),
    ('Dr. Priya Nair', 'Emergency Physician', 5, '9840055555', 'priya.nair@jmhospital.local', 600.00, 'All days');

INSERT INTO patients (full_name, email, phone, address, city, state, date_of_birth, gender) VALUES
    ('Ravi Shankar', 'ravi.shankar@email.com', '9876500001', '12 Anna Nagar', 'Chennai', 'Tamil Nadu', '1988-04-12', 'Male'),
    ('Lakshmi Devi', 'lakshmi.devi@email.com', '9876500002', '45 MG Road', 'Bengaluru', 'Karnataka', '1992-11-03', 'Female'),
    ('Karthik Iyer', 'karthik.iyer@email.com', '9876500003', '8 Boat Club Road', 'Kochi', 'Kerala', '2016-07-21', 'Male');

INSERT INTO registrations_info (full_name, email, phone_number, address, city, state) VALUES
    ('Ravi Shankar', 'ravi.shankar@email.com', '9876500001', '12 Anna Nagar', 'Chennai', 'Tamil Nadu'),
    ('Lakshmi Devi', 'lakshmi.devi@email.com', '9876500002', '45 MG Road', 'Bengaluru', 'Karnataka');

INSERT INTO appointments (patient_id, doctor_id, appointment_date, appointment_time, status, reason) VALUES
    (1, 1, '2026-01-20', '10:30:00', 'Completed', 'Chest pain follow-up'),
    (2, 4, '2026-01-22', '11:00:00', 'Scheduled', 'Fever and fatigue'),
    (3, 3, '2026-01-23', '09:15:00', 'Scheduled', 'Vaccination');

INSERT INTO medicines (medicine_name, category, unit_price, stock_qty) VALUES
    ('Paracetamol 500mg', 'Analgesic', 12.50, 500),
    ('Amoxicillin 250mg', 'Antibiotic', 45.00, 200),
    ('Atorvastatin 10mg', 'Cardiac', 80.00, 150),
    ('Ibuprofen 400mg', 'Analgesic', 18.00, 320),
    ('ORS Sachet', 'Electrolyte', 8.00, 400);

INSERT INTO prescriptions (appointment_id, medicine_id, dosage, duration_days) VALUES
    (1, 3, '1 tablet at night', 30),
    (1, 4, '1 tablet after food', 5);

INSERT INTO insurance_applications (fullName, email, phone, address, dob, insuranceType, medicalHistory, status) VALUES
    ('Ravi Shankar', 'ravi.shankar@email.com', '9876500001', '12 Anna Nagar, Chennai', '1988-04-12', 'Individual Health Insurance', 'Mild hypertension', 'Approved'),
    ('Lakshmi Devi', 'lakshmi.devi@email.com', '9876500002', '45 MG Road, Bengaluru', '1992-11-03', 'Family Floater Plan', 'None', 'Pending');

INSERT INTO patientinfodetails (fullName, email, phone, address, dob, insuranceType, medicalHistory) VALUES
    ('Ravi Shankar', 'ravi.shankar@email.com', '9876500001', '12 Anna Nagar, Chennai', '1988-04-12', 'Individual Health Insurance', 'Mild hypertension');

INSERT INTO insurance_claims (application_id, claim_amount, claim_date, diagnosis, claim_status) VALUES
    (1, 12500.00, '2026-01-21', 'Cardiology consultation and tests', 'Paid');

-- ---------------------------------------------------------------------------
-- Stored procedures, functions, and triggers
-- ---------------------------------------------------------------------------
DELIMITER $$

CREATE PROCEDURE register_patient (
    IN p_full_name VARCHAR(120),
    IN p_email VARCHAR(120),
    IN p_phone VARCHAR(20),
    IN p_address VARCHAR(255),
    IN p_city VARCHAR(80),
    IN p_state VARCHAR(80)
)
BEGIN
    INSERT INTO registrations_info (full_name, email, phone_number, address, city, state)
    VALUES (p_full_name, p_email, p_phone, p_address, p_city, p_state);

    INSERT INTO patients (full_name, email, phone, address, city, state)
    VALUES (p_full_name, p_email, p_phone, p_address, p_city, p_state);
END$$

CREATE PROCEDURE book_appointment (
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_date DATE,
    IN p_time TIME,
    IN p_reason VARCHAR(255)
)
BEGIN
    IF EXISTS (
        SELECT 1
        FROM appointments
        WHERE doctor_id = p_doctor_id
          AND appointment_date = p_date
          AND appointment_time = p_time
          AND status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'That doctor already has an appointment at this time';
    END IF;

    INSERT INTO appointments (patient_id, doctor_id, appointment_date, appointment_time, status, reason)
    VALUES (p_patient_id, p_doctor_id, p_date, p_time, 'Scheduled', p_reason);
END$$

CREATE PROCEDURE submit_insurance_application (
    IN p_full_name VARCHAR(120),
    IN p_email VARCHAR(120),
    IN p_phone VARCHAR(20),
    IN p_address VARCHAR(255),
    IN p_dob DATE,
    IN p_insurance_type VARCHAR(100),
    IN p_medical_history TEXT
)
BEGIN
    INSERT INTO insurance_applications
        (fullName, email, phone, address, dob, insuranceType, medicalHistory, status)
    VALUES
        (p_full_name, p_email, p_phone, p_address, p_dob, p_insurance_type, p_medical_history, 'Pending');

    INSERT INTO patientinfodetails
        (fullName, email, phone, address, dob, insuranceType, medicalHistory)
    VALUES
        (p_full_name, p_email, p_phone, p_address, p_dob, p_insurance_type, p_medical_history);
END$$

CREATE PROCEDURE submit_claim (
    IN p_application_id INT,
    IN p_amount DECIMAL(10, 2),
    IN p_claim_date DATE,
    IN p_diagnosis VARCHAR(255)
)
BEGIN
    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Claim amount must be greater than zero';
    END IF;

    INSERT INTO insurance_claims (application_id, claim_amount, claim_date, diagnosis, claim_status)
    VALUES (p_application_id, p_amount, p_claim_date, p_diagnosis, 'Submitted');
END$$

CREATE PROCEDURE search_doctors (IN p_keyword VARCHAR(100))
BEGIN
    SELECT
        d.doctor_id,
        d.full_name,
        d.specialization,
        dep.department_name,
        d.consultation_fee,
        d.available_days
    FROM doctors d
    LEFT JOIN departments dep ON dep.department_id = d.department_id
    WHERE d.full_name LIKE CONCAT('%', p_keyword, '%')
       OR d.specialization LIKE CONCAT('%', p_keyword, '%')
       OR dep.department_name LIKE CONCAT('%', p_keyword, '%')
    ORDER BY d.full_name;
END$$

CREATE FUNCTION doctor_appointment_count (p_doctor_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_count INT;
    SELECT COUNT(*) INTO v_count
    FROM appointments
    WHERE doctor_id = p_doctor_id
      AND status <> 'Cancelled';
    RETURN v_count;
END$$

CREATE TRIGGER prescriptions_reduce_stock
AFTER INSERT ON prescriptions
FOR EACH ROW
BEGIN
    UPDATE medicines
    SET stock_qty = stock_qty - 1
    WHERE medicine_id = NEW.medicine_id
      AND stock_qty > 0;
END$$

CREATE TRIGGER claims_require_application
BEFORE INSERT ON insurance_claims
FOR EACH ROW
BEGIN
    IF NEW.application_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM insurance_applications WHERE application_id = NEW.application_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insurance application does not exist';
    END IF;
END$$

DELIMITER ;
