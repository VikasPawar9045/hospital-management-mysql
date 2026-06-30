-- =====================================================
-- Hospital Management System - Analytics & Reporting Queries
-- These showcase CTEs, window functions, and advanced
-- aggregations useful for a Data Analyst portfolio.
-- =====================================================

USE hospital_management;

-- ---------------------------------------------------------------
-- 1. Monthly revenue trend with running total (window function)
-- ---------------------------------------------------------------
SELECT
    DATE_FORMAT(bill_date, '%Y-%m') AS month,
    SUM(total_amount) AS monthly_revenue,
    SUM(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(bill_date, '%Y-%m')) AS running_total
FROM billing
GROUP BY month
ORDER BY month;

-- ---------------------------------------------------------------
-- 2. Rank doctors by number of patients treated, within each department
-- ---------------------------------------------------------------
SELECT
    department_name,
    doctor_name,
    total_admissions,
    RANK() OVER (PARTITION BY department_name ORDER BY total_admissions DESC) AS dept_rank
FROM (
    SELECT
        dep.department_name,
        CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
        COUNT(a.admission_id) AS total_admissions
    FROM doctors d
    JOIN departments dep ON d.department_id = dep.department_id
    LEFT JOIN admissions a ON d.doctor_id = a.doctor_id
    GROUP BY dep.department_name, doctor_name
) AS doctor_stats
ORDER BY department_name, dept_rank;

-- ---------------------------------------------------------------
-- 3. Average length of stay (in days) per department
-- ---------------------------------------------------------------
SELECT
    dep.department_name,
    ROUND(AVG(TIMESTAMPDIFF(HOUR, a.admission_date,
            COALESCE(a.discharge_date, NOW())) / 24), 1) AS avg_stay_days
FROM admissions a
JOIN doctors d      ON a.doctor_id = d.doctor_id
JOIN departments dep ON d.department_id = dep.department_id
GROUP BY dep.department_name
ORDER BY avg_stay_days DESC;

-- ---------------------------------------------------------------
-- 4. Bed occupancy rate by room type
-- ---------------------------------------------------------------
SELECT
    room_type,
    SUM(bed_capacity)  AS total_beds,
    SUM(occupied_beds) AS occupied_beds,
    ROUND(SUM(occupied_beds) / SUM(bed_capacity) * 100, 2) AS occupancy_rate_pct
FROM rooms
GROUP BY room_type
ORDER BY occupancy_rate_pct DESC;

-- ---------------------------------------------------------------
-- 5. Patients with more than one admission (potential readmissions)
-- ---------------------------------------------------------------
WITH admission_counts AS (
    SELECT patient_id, COUNT(*) AS num_admissions
    FROM admissions
    GROUP BY patient_id
)
SELECT
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    ac.num_admissions
FROM admission_counts ac
JOIN patients p ON ac.patient_id = p.patient_id
WHERE ac.num_admissions > 1
ORDER BY ac.num_admissions DESC;

-- ---------------------------------------------------------------
-- 6. Department revenue share (% of total hospital revenue) using CTE + window function
-- ---------------------------------------------------------------
WITH dept_revenue AS (
    SELECT
        dep.department_name,
        SUM(b.total_amount) AS revenue
    FROM departments dep
    JOIN doctors doc  ON dep.department_id = doc.department_id
    JOIN admissions a ON doc.doctor_id     = a.doctor_id
    JOIN billing b    ON a.admission_id    = b.admission_id
    GROUP BY dep.department_name
)
SELECT
    department_name,
    revenue,
    ROUND(revenue / SUM(revenue) OVER () * 100, 2) AS pct_of_total_revenue
FROM dept_revenue
ORDER BY revenue DESC;

-- ---------------------------------------------------------------
-- 7. Doctor's patient age distribution (uses fn_calculate_age function)
-- ---------------------------------------------------------------
SELECT
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    fn_calculate_age(p.date_of_birth) AS patient_age
FROM admissions a
JOIN doctors d   ON a.doctor_id  = d.doctor_id
JOIN patients p  ON a.patient_id = p.patient_id
ORDER BY doctor_name, patient_age;

-- ---------------------------------------------------------------
-- 8. Outstanding (unpaid/partial) bills with days since billing
-- ---------------------------------------------------------------
SELECT
    b.bill_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    b.total_amount,
    b.payment_status,
    DATEDIFF(CURDATE(), b.bill_date) AS days_outstanding
FROM billing b
JOIN patients p ON b.patient_id = p.patient_id
WHERE b.payment_status IN ('Pending', 'Partial')
ORDER BY days_outstanding DESC;

-- ---------------------------------------------------------------
-- 9. Top 3 most-prescribed medicines
-- ---------------------------------------------------------------
SELECT
    medicine_name,
    COUNT(*) AS times_prescribed
FROM prescriptions
GROUP BY medicine_name
ORDER BY times_prescribed DESC
LIMIT 3;

-- ---------------------------------------------------------------
-- 10. Appointment no-show / cancellation rate per doctor
-- ---------------------------------------------------------------
SELECT
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    COUNT(*) AS total_appointments,
    SUM(CASE WHEN ap.status IN ('Cancelled', 'No-Show') THEN 1 ELSE 0 END) AS missed,
    ROUND(SUM(CASE WHEN ap.status IN ('Cancelled', 'No-Show') THEN 1 ELSE 0 END)
          / COUNT(*) * 100, 2) AS missed_rate_pct
FROM appointments ap
JOIN doctors d ON ap.doctor_id = d.doctor_id
GROUP BY doctor_name
ORDER BY missed_rate_pct DESC;
