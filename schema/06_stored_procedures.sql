-- =====================================================
-- Hospital Management System - Stored Procedures & Functions
-- =====================================================

USE hospital_management;

DELIMITER $$

-- ---------------------------------------------------------------
-- Admit a patient
-- ---------------------------------------------------------------
CREATE PROCEDURE sp_admit_patient(
    IN p_patient_id  INT,
    IN p_doctor_id   INT,
    IN p_room_id     INT,
    IN p_diagnosis   VARCHAR(255)
)
BEGIN
    INSERT INTO admissions(patient_id, doctor_id, room_id, diagnosis)
    VALUES (p_patient_id, p_doctor_id, p_room_id, p_diagnosis);

    SELECT LAST_INSERT_ID() AS new_admission_id;
END$$

-- ---------------------------------------------------------------
-- Discharge a patient (frees the room via trigger)
-- ---------------------------------------------------------------
CREATE PROCEDURE sp_discharge_patient(
    IN p_admission_id INT
)
BEGIN
    UPDATE admissions
       SET discharge_date = NOW(),
           status = 'Discharged'
     WHERE admission_id = p_admission_id;
END$$

-- ---------------------------------------------------------------
-- Generate a bill for a given admission
-- ---------------------------------------------------------------
CREATE PROCEDURE sp_generate_bill(
    IN p_admission_id      INT,
    IN p_room_charges      DECIMAL(10,2),
    IN p_doctor_fees       DECIMAL(10,2),
    IN p_lab_charges       DECIMAL(10,2),
    IN p_medicine_charges  DECIMAL(10,2)
)
BEGIN
    DECLARE v_patient_id INT;

    SELECT patient_id INTO v_patient_id
      FROM admissions
     WHERE admission_id = p_admission_id;

    INSERT INTO billing(patient_id, admission_id, room_charges, doctor_fees, lab_charges, medicine_charges)
    VALUES (v_patient_id, p_admission_id, p_room_charges, p_doctor_fees, p_lab_charges, p_medicine_charges);

    SELECT LAST_INSERT_ID() AS new_bill_id;
END$$

-- ---------------------------------------------------------------
-- Get a patient's complete history in one call
-- ---------------------------------------------------------------
CREATE PROCEDURE sp_get_patient_history(
    IN p_patient_id INT
)
BEGIN
    SELECT * FROM vw_patient_full_history WHERE patient_id = p_patient_id;
END$$

-- ---------------------------------------------------------------
-- Book an appointment, rejecting clashing doctor slots cleanly
-- ---------------------------------------------------------------
CREATE PROCEDURE sp_book_appointment(
    IN p_patient_id INT,
    IN p_doctor_id  INT,
    IN p_date       DATE,
    IN p_time       TIME,
    IN p_reason     VARCHAR(255)
)
BEGIN
    DECLARE v_existing INT;

    SELECT COUNT(*) INTO v_existing
      FROM appointments
     WHERE doctor_id = p_doctor_id
       AND appointment_date = p_date
       AND appointment_time = p_time
       AND status = 'Scheduled';

    IF v_existing > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Doctor already has an appointment at this date/time.';
    ELSE
        INSERT INTO appointments(patient_id, doctor_id, appointment_date, appointment_time, reason)
        VALUES (p_patient_id, p_doctor_id, p_date, p_time, p_reason);
    END IF;
END$$

-- ---------------------------------------------------------------
-- Function: calculate a patient's current age from date of birth
-- ---------------------------------------------------------------
CREATE FUNCTION fn_calculate_age(p_dob DATE)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(YEAR, p_dob, CURDATE());
END$$

-- ---------------------------------------------------------------
-- Function: total revenue collected for a department
-- ---------------------------------------------------------------
CREATE FUNCTION fn_department_revenue(p_department_id INT)
RETURNS DECIMAL(12,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2);

    SELECT COALESCE(SUM(b.total_amount), 0) INTO v_total
      FROM billing b
      JOIN admissions a ON b.admission_id = a.admission_id
      JOIN doctors doc  ON a.doctor_id    = doc.doctor_id
     WHERE doc.department_id = p_department_id;

    RETURN v_total;
END$$

DELIMITER ;
