-- Vikas Pawar | Hospital operations | MySQL 8 | INR
USE hospital_management;
SET @as_of = DATE('2026-07-02');

-- 1. Monthly bill value and paid invoice value by issue month.
-- The sample contains no payment dates or instalment amounts.
WITH monthly AS (
    SELECT DATE_FORMAT(bill_date, '%Y-%m') AS bill_month, COUNT(*) AS bills,
           SUM(total_amount) AS billed_inr,
           SUM(CASE WHEN payment_status = 'Paid' THEN total_amount ELSE 0 END) AS fully_paid_inr
    FROM billing GROUP BY bill_month
)
SELECT bill_month, bills, billed_inr, fully_paid_inr,
       SUM(billed_inr) OVER (ORDER BY bill_month ROWS UNBOUNDED PRECEDING) AS running_billed_inr
FROM monthly ORDER BY bill_month;

-- 2. Rank doctors by admissions within each department, including zeroes.
SELECT dep.department_name, d.doctor_id, w.doctor_name, w.total_admissions,
       RANK() OVER (PARTITION BY dep.department_id ORDER BY w.total_admissions DESC) AS dept_rank
FROM doctors d JOIN departments dep ON dep.department_id = d.department_id
JOIN vw_doctor_workload w ON w.doctor_id = d.doctor_id
ORDER BY dep.department_name, dept_rank, d.doctor_id;

-- 3. Calculate average stay only for completed admissions.
SELECT dep.department_name, COUNT(*) AS completed_stays,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, a.admission_date, a.discharge_date)) / 1440, 2) AS avg_stay_days
FROM admissions a JOIN doctors d ON d.doctor_id = a.doctor_id
JOIN departments dep ON dep.department_id = d.department_id
WHERE a.status = 'Discharged' AND a.discharge_date >= a.admission_date
GROUP BY dep.department_id, dep.department_name
ORDER BY avg_stay_days DESC, dep.department_name;

-- 4. Physical capacity and occupied beds by room type.
SELECT room_type, total_beds, occupied_beds, occupancy_rate_pct
FROM vw_bed_occupancy ORDER BY occupancy_rate_pct DESC, room_type;

-- 5. Consecutive stays starting within 30 days of the preceding discharge.
WITH stays AS (
    SELECT patient_id, admission_id, admission_date,
           LAG(discharge_date) OVER (PARTITION BY patient_id ORDER BY admission_date, admission_id) AS previous_discharge
    FROM admissions
)
SELECT patient_id, admission_id, admission_date, previous_discharge,
       TIMESTAMPDIFF(HOUR, previous_discharge, admission_date) AS hours_since_discharge
FROM stays
WHERE admission_date BETWEEN previous_discharge AND DATE_ADD(previous_discharge, INTERVAL 30 DAY)
ORDER BY patient_id, admission_date, admission_id;

-- 6. Department share of fully paid bills. Keep departments with no bills.
SELECT department_name, bill_count, billed_inr, total_revenue AS fully_paid_inr,
       ROUND(100 * total_revenue / NULLIF(SUM(total_revenue) OVER (), 0), 2) AS paid_share_pct
FROM vw_department_revenue ORDER BY fully_paid_inr DESC, department_id;

-- 7. Age in full years on the admission date.
SELECT d.doctor_id, CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
       a.admission_id, p.patient_id,
       TIMESTAMPDIFF(YEAR, p.date_of_birth, DATE(a.admission_date)) AS age_at_admission
FROM admissions a JOIN doctors d ON d.doctor_id = a.doctor_id
JOIN patients p ON p.patient_id = a.patient_id
ORDER BY d.doctor_id, age_at_admission, a.admission_id;

-- 8. Age of pending and partial bills. Invoice value can exceed the amount due.
SELECT bill_id, patient_id, total_amount AS invoice_value_inr, payment_status,
       DATEDIFF(@as_of, bill_date) AS days_since_billing
FROM billing WHERE payment_status IN ('Pending', 'Partial') AND bill_date <= @as_of
ORDER BY days_since_billing DESC, bill_id;

-- 9. Most frequent prescription items, with a consistent tie-break.
SELECT medicine_name, COUNT(*) AS times_prescribed
FROM prescriptions GROUP BY medicine_name
ORDER BY times_prescribed DESC, medicine_name LIMIT 3;

-- 10. Exclude still-scheduled visits from the denominator.
WITH outcomes AS (
    SELECT doctor_id,
           COUNT(CASE WHEN status IN ('Completed','No-Show','Cancelled') THEN 1 END) AS closed_bookings,
           COUNT(CASE WHEN status = 'No-Show' THEN 1 END) AS no_shows,
           COUNT(CASE WHEN status = 'Cancelled' THEN 1 END) AS cancellations
    FROM appointments GROUP BY doctor_id
)
SELECT d.doctor_id, CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
       COALESCE(o.closed_bookings, 0) AS closed_bookings,
       COALESCE(o.no_shows, 0) AS no_shows, COALESCE(o.cancellations, 0) AS cancellations,
       ROUND(100 * (o.no_shows + o.cancellations) / NULLIF(o.closed_bookings, 0), 2) AS missed_pct
FROM doctors d LEFT JOIN outcomes o ON o.doctor_id = d.doctor_id
ORDER BY missed_pct DESC, d.doctor_id;

-- 11. Compare bed counters with current stays. An empty result means they agree.
WITH active AS (
    SELECT room_id, COUNT(*) AS beds_in_use
    FROM admissions WHERE status = 'Admitted' GROUP BY room_id
)
SELECT r.room_number, r.bed_capacity, r.occupied_beds, r.status,
       COALESCE(a.beds_in_use, 0) AS active_stays
FROM rooms r LEFT JOIN active a ON a.room_id = r.room_id
WHERE r.occupied_beds <> COALESCE(a.beds_in_use, 0)
   OR r.occupied_beds NOT BETWEEN 0 AND r.bed_capacity
   OR (r.status = 'Occupied' AND r.occupied_beds < r.bed_capacity)
   OR (r.status = 'Available' AND r.occupied_beds >= r.bed_capacity)
ORDER BY r.room_number;
