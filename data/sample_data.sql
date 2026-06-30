-- =====================================================
-- Hospital Management System - Sample Data
-- =====================================================

USE hospital_management;

-- -----------------------------------------------------
-- DEPARTMENTS
-- -----------------------------------------------------
INSERT INTO departments (department_name, location, budget) VALUES
('Cardiology',    'Block A - 2nd Floor', 500000.00),
('Orthopedics',   'Block B - 1st Floor', 350000.00),
('Pediatrics',    'Block C - Ground Floor', 250000.00),
('Neurology',     'Block A - 3rd Floor', 600000.00),
('General Medicine', 'Block D - Ground Floor', 300000.00),
('Emergency',     'Block E - Ground Floor', 450000.00);

-- -----------------------------------------------------
-- DOCTORS
-- -----------------------------------------------------
INSERT INTO doctors (first_name, last_name, specialization, department_id, phone, email, hire_date, salary) VALUES
('Anita',  'Sharma',   'Cardiologist',        1, '9810011111', 'anita.sharma@hospital.com',   '2018-03-12', 145000.00),
('Rohit',  'Verma',    'Cardiac Surgeon',     1, '9810011112', 'rohit.verma@hospital.com',    '2016-07-01', 165000.00),
('Sneha',  'Kapoor',   'Orthopedic Surgeon',  2, '9810011113', 'sneha.kapoor@hospital.com',   '2019-01-15', 130000.00),
('Vikram', 'Singh',    'Orthopedist',         2, '9810011114', 'vikram.singh@hospital.com',   '2020-05-20', 110000.00),
('Priya',  'Mehta',    'Pediatrician',        3, '9810011115', 'priya.mehta@hospital.com',    '2017-09-10', 105000.00),
('Karan',  'Malhotra', 'Pediatric Surgeon',   3, '9810011116', 'karan.malhotra@hospital.com', '2021-02-18', 100000.00),
('Neha',   'Joshi',    'Neurologist',         4, '9810011117', 'neha.joshi@hospital.com',     '2015-11-05', 175000.00),
('Arjun',  'Nair',     'Neurosurgeon',        4, '9810011118', 'arjun.nair@hospital.com',     '2014-04-22', 185000.00),
('Pooja',  'Reddy',    'General Physician',   5, '9810011119', 'pooja.reddy@hospital.com',    '2019-08-30', 95000.00),
('Aman',   'Gupta',    'Emergency Medicine',  6, '9810011120', 'aman.gupta@hospital.com',     '2020-10-12', 120000.00);

-- Assign department heads
UPDATE departments SET head_doctor_id = 1 WHERE department_id = 1;
UPDATE departments SET head_doctor_id = 3 WHERE department_id = 2;
UPDATE departments SET head_doctor_id = 5 WHERE department_id = 3;
UPDATE departments SET head_doctor_id = 7 WHERE department_id = 4;
UPDATE departments SET head_doctor_id = 9 WHERE department_id = 5;
UPDATE departments SET head_doctor_id = 10 WHERE department_id = 6;

-- -----------------------------------------------------
-- STAFF
-- -----------------------------------------------------
INSERT INTO staff (first_name, last_name, role, department_id, phone, hire_date, salary) VALUES
('Ritu',   'Saxena', 'Head Nurse',    1, '9820011111', '2018-06-01', 55000.00),
('Manoj',  'Yadav',  'Nurse',         2, '9820011112', '2019-09-15', 42000.00),
('Kavita', 'Bose',   'Receptionist',  NULL, '9820011113', '2021-01-10', 28000.00),
('Suresh', 'Pillai', 'Lab Technician',5, '9820011114', '2020-03-25', 38000.00),
('Deepa',  'Iyer',   'Nurse',         6, '9820011115', '2022-02-14', 40000.00);

-- -----------------------------------------------------
-- ROOMS
-- -----------------------------------------------------
INSERT INTO rooms (room_number, room_type, department_id, bed_capacity, daily_rate) VALUES
('A-101', 'ICU',     1, 2, 8000.00),
('A-102', 'Private', 1, 1, 5000.00),
('B-201', 'General', 2, 4, 1500.00),
('B-202', 'Private', 2, 1, 4500.00),
('C-301', 'General', 3, 4, 1200.00),
('D-401', 'ICU',     4, 2, 9000.00),
('D-402', 'Private', 4, 1, 5500.00),
('E-501', 'Emergency',6, 6, 2000.00),
('E-502', 'General', 5, 4, 1300.00),
('E-503', 'Private', 5, 1, 4000.00);

-- -----------------------------------------------------
-- PATIENTS
-- -----------------------------------------------------
INSERT INTO patients (first_name, last_name, date_of_birth, gender, blood_group, phone, email, address, emergency_contact, registration_date) VALUES
('Ramesh',  'Kumar',   '1985-04-12', 'Male',   'B+',  '9000000001', 'ramesh.kumar@mail.com',   'Meerut, UP',     '9000000011', '2025-01-10'),
('Sunita',  'Devi',    '1990-08-25', 'Female', 'O+',  '9000000002', 'sunita.devi@mail.com',    'Ghaziabad, UP',  '9000000012', '2025-01-15'),
('Aarav',   'Mehta',   '2015-02-19', 'Male',   'A+',  '9000000003', 'aarav.parent@mail.com',   'Noida, UP',      '9000000013', '2025-02-01'),
('Kiran',   'Rao',     '1978-11-02', 'Female', 'AB+', '9000000004', 'kiran.rao@mail.com',      'Delhi',          '9000000014', '2025-02-05'),
('Mohit',   'Agarwal', '1995-06-30', 'Male',   'O-',  '9000000005', 'mohit.agarwal@mail.com',  'Meerut, UP',     '9000000015', '2025-02-10'),
('Pallavi', 'Singh',   '2001-09-14', 'Female', 'B-',  '9000000006', 'pallavi.singh@mail.com',  'Ghaziabad, UP',  '9000000016', '2025-03-01'),
('Devansh', 'Tiwari',  '1965-01-22', 'Male',   'A-',  '9000000007', 'devansh.tiwari@mail.com', 'Noida, UP',      '9000000017', '2025-03-05'),
('Anjali',  'Bhatt',   '1988-12-05', 'Female', 'O+',  '9000000008', 'anjali.bhatt@mail.com',   'Meerut, UP',     '9000000018', '2025-03-12'),
('Sameer',  'Khan',    '2010-07-18', 'Male',   'B+',  '9000000009', 'sameer.parent@mail.com',  'Delhi',          '9000000019', '2025-04-01'),
('Tanvi',   'Joshi',   '1999-03-09', 'Female', 'AB-', '9000000010','tanvi.joshi@mail.com',    'Noida, UP',      '9000000020', '2025-04-10');

-- -----------------------------------------------------
-- ADMISSIONS  (a few discharged, a few still active)
-- -----------------------------------------------------
-- All admissions are first inserted as 'Admitted' (this fires
-- trg_before_admission_insert + trg_after_admission_insert, which
-- occupies the bed). The ones meant to be historical/discharged are
-- then updated below via UPDATE statements -- this correctly fires
-- trg_after_admission_discharge, freeing up the bed again. This
-- mirrors how a real hospital system would actually use these tables.
INSERT INTO admissions (patient_id, doctor_id, room_id, admission_date, diagnosis, status) VALUES
(1, 1, 1,  '2026-05-01 09:00:00', 'Acute Myocardial Infarction', 'Admitted'),
(2, 9, 9,  '2026-05-10 14:00:00', 'Severe Dengue Fever',         'Admitted'),
(3, 5, 5,  '2026-06-01 08:30:00', 'Pediatric Pneumonia',         'Admitted'),
(4, 7, 6,  '2026-06-05 16:00:00', 'Suspected Stroke',            'Admitted'),
(5, 10,8,  '2026-06-10 22:15:00', 'Road Accident Trauma',        'Admitted'),
(7, 3, 3,  '2026-06-15 10:00:00', 'Hip Fracture',                'Admitted'),
(8, 1, 2,  '2026-06-20 07:45:00', 'Cardiac Arrhythmia',          'Admitted');

-- Discharge the patients whose stay has already ended
-- (this exercises trg_after_admission_discharge and frees their beds)
UPDATE admissions SET discharge_date = '2026-05-06 11:00:00', status = 'Discharged' WHERE admission_id = 1;
UPDATE admissions SET discharge_date = '2026-05-13 10:00:00', status = 'Discharged' WHERE admission_id = 2;
UPDATE admissions SET discharge_date = '2026-06-12 09:00:00', status = 'Discharged' WHERE admission_id = 5;

-- -----------------------------------------------------
-- APPOINTMENTS
-- -----------------------------------------------------
INSERT INTO appointments (patient_id, doctor_id, appointment_date, appointment_time, reason, status) VALUES
(1, 1, '2026-06-25', '10:00:00', 'Post-discharge cardiac follow-up', 'Scheduled'),
(2, 9, '2026-06-22', '11:30:00', 'Fever follow-up',                  'Completed'),
(3, 5, '2026-06-28', '09:00:00', 'Routine pediatric checkup',        'Scheduled'),
(6, 4, '2026-06-24', '15:00:00', 'Knee pain consultation',           'Completed'),
(9, 5, '2026-06-26', '12:00:00', 'Vaccination',                      'Scheduled'),
(10,9, '2026-06-23', '16:30:00', 'General health checkup',           'Completed'),
(4, 8, '2026-07-01', '10:30:00', 'Neurology consultation',           'Scheduled'),
(8, 2, '2026-07-02', '13:00:00', 'Cardiac surgery consult',          'Scheduled');

-- -----------------------------------------------------
-- PRESCRIPTIONS
-- -----------------------------------------------------
INSERT INTO prescriptions (appointment_id, patient_id, doctor_id, medicine_name, dosage, duration_days) VALUES
(2,  2, 9, 'Paracetamol 500mg', '1 tablet twice daily', 5),
(4,  6, 4, 'Ibuprofen 400mg',   '1 tablet after meals',  7),
(6, 10, 9, 'Multivitamin',      '1 tablet daily',       30);

-- -----------------------------------------------------
-- LAB TESTS
-- -----------------------------------------------------
INSERT INTO lab_tests (patient_id, doctor_id, test_name, test_date, result, cost, status) VALUES
(1, 1, 'ECG',             '2026-05-01', 'ST-elevation observed, consistent with MI', 1200.00, 'Completed'),
(2, 9, 'Dengue NS1',       '2026-05-10', 'Positive',                                  900.00,  'Completed'),
(3, 5, 'Chest X-Ray',      '2026-06-01', 'Mild consolidation in lower lobe',          1500.00, 'Completed'),
(4, 7, 'MRI Brain',        '2026-06-06', 'Pending radiologist review',                7500.00, 'Pending'),
(7, 3, 'X-Ray Hip',        '2026-06-15', 'Fracture confirmed in femoral neck',        1800.00, 'Completed');

-- -----------------------------------------------------
-- INSURANCE
-- -----------------------------------------------------
INSERT INTO insurance (patient_id, provider_name, policy_number, coverage_amount, expiry_date) VALUES
(1, 'Star Health',    'SH-2025-00123', 500000.00, '2027-01-10'),
(2, 'ICICI Lombard',  'IL-2025-00456', 300000.00, '2026-12-31'),
(4, 'HDFC Ergo',      'HE-2025-00789', 750000.00, '2027-06-05'),
(7, 'Star Health',    'SH-2025-00321', 400000.00, '2027-03-05');

-- -----------------------------------------------------
-- BILLING  (only for completed admissions for realism;
--           generated columns calculate total_amount automatically)
-- -----------------------------------------------------
INSERT INTO billing (patient_id, admission_id, room_charges, doctor_fees, lab_charges, medicine_charges, payment_status) VALUES
(1, 1, 40000.00, 15000.00, 1200.00, 800.00,  'Paid'),
(2, 2, 3900.00,  6000.00,  900.00,  500.00,  'Paid'),
(5, 5, 4000.00,  8000.00,  0.00,    300.00,  'Partial'),
(3, 3, 4800.00,  5000.00,  1500.00, 600.00,  'Pending'),
(7, 6, 7500.00,  9000.00,  1800.00, 400.00,  'Pending');
