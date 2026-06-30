-- =====================================================
-- Hospital Management System - Indexes (Performance/Optimization)
-- =====================================================

USE hospital_management;

-- Speed up patient lookups by name and contact
CREATE INDEX idx_patient_name   ON patients(last_name, first_name);
CREATE INDEX idx_patient_phone  ON patients(phone);

-- Speed up doctor search/filter by specialization and department
CREATE INDEX idx_doctor_specialization ON doctors(specialization);
CREATE INDEX idx_doctor_department     ON doctors(department_id);
CREATE INDEX idx_doctor_status         ON doctors(status);

-- Appointments are queried heavily by date and by patient/doctor
CREATE INDEX idx_appointment_date    ON appointments(appointment_date);
CREATE INDEX idx_appointment_patient ON appointments(patient_id);
CREATE INDEX idx_appointment_doctor  ON appointments(doctor_id);
CREATE INDEX idx_appointment_status  ON appointments(status);

-- Admissions: dashboards filter by patient and current status often
CREATE INDEX idx_admission_patient ON admissions(patient_id);
CREATE INDEX idx_admission_doctor  ON admissions(doctor_id);
CREATE INDEX idx_admission_status  ON admissions(status);
CREATE INDEX idx_admission_dates   ON admissions(admission_date, discharge_date);

-- Billing: revenue reports filter by patient and payment status
CREATE INDEX idx_billing_patient ON billing(patient_id);
CREATE INDEX idx_billing_status  ON billing(payment_status);
CREATE INDEX idx_billing_date    ON billing(bill_date);

-- Rooms: availability checks
CREATE INDEX idx_room_status ON rooms(status);
CREATE INDEX idx_room_type   ON rooms(room_type);

-- Lab tests: searching by status and a full-text index on results
CREATE INDEX idx_labtest_status ON lab_tests(status);
CREATE FULLTEXT INDEX idx_labtest_result ON lab_tests(result);

-- Prescriptions
CREATE INDEX idx_prescription_patient ON prescriptions(patient_id);
CREATE INDEX idx_prescription_doctor  ON prescriptions(doctor_id);
