-- =====================================================
-- Hospital Management System - Views
-- =====================================================

USE hospital_management;

-- Currently admitted patients with doctor and room info
CREATE VIEW vw_active_admissions AS
SELECT
    a.admission_id,
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    r.room_number,
    r.room_type,
    a.admission_date,
    a.diagnosis
FROM admissions a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d  ON a.doctor_id  = d.doctor_id
JOIN rooms r    ON a.room_id    = r.room_id
WHERE a.status = 'Admitted';

-- Aggregate bookings and stays separately to avoid multiplying them on joins.
CREATE VIEW vw_doctor_workload AS
SELECT d.doctor_id, CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
       d.specialization, COALESCE(ap.n, 0) AS total_appointments,
       COALESCE(ad.n, 0) AS total_admissions
FROM doctors d
LEFT JOIN (SELECT doctor_id, COUNT(*) AS n FROM appointments GROUP BY doctor_id) ap
       ON ap.doctor_id = d.doctor_id
LEFT JOIN (SELECT doctor_id, COUNT(*) AS n FROM admissions GROUP BY doctor_id) ad
       ON ad.doctor_id = d.doctor_id;

-- Keep teams with no bills. Only fully paid invoices enter total_revenue.
CREATE VIEW vw_department_revenue AS
SELECT dep.department_id, dep.department_name, COUNT(b.bill_id) AS bill_count,
       COALESCE(SUM(b.total_amount), 0) AS billed_inr,
       SUM(CASE WHEN b.payment_status = 'Paid' THEN b.total_amount ELSE 0 END) AS total_revenue
FROM departments dep
LEFT JOIN doctors doc ON doc.department_id = dep.department_id
LEFT JOIN admissions a ON a.doctor_id = doc.doctor_id
LEFT JOIN billing b ON b.admission_id = a.admission_id
GROUP BY dep.department_id, dep.department_name;

-- Full medical history for a patient (admissions + attending doctor + room)
CREATE VIEW vw_patient_full_history AS
SELECT
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    a.admission_id,
    a.admission_date,
    a.discharge_date,
    a.diagnosis,
    r.room_number,
    CONCAT(doc.first_name, ' ', doc.last_name) AS attending_doctor
FROM patients p
LEFT JOIN admissions a ON p.patient_id = a.patient_id
LEFT JOIN rooms r      ON a.room_id    = r.room_id
LEFT JOIN doctors doc  ON a.doctor_id  = doc.doctor_id;

-- Current bed occupancy rate per room type
CREATE VIEW vw_bed_occupancy AS
SELECT
    room_type,
    SUM(bed_capacity) AS total_beds,
    SUM(occupied_beds) AS occupied_beds,
    ROUND(SUM(occupied_beds) / NULLIF(SUM(bed_capacity), 0) * 100, 2) AS occupancy_rate_pct
FROM rooms
GROUP BY room_type;
