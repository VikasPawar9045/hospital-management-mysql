-- =====================================================
-- Hospital Management System - Triggers
-- =====================================================
-- These triggers automate room occupancy management and
-- maintain an audit trail of important record changes.
-- =====================================================

USE hospital_management;

DELIMITER $$

-- ---------------------------------------------------------------
-- 1. Prevent admitting a patient into a room that is already full
-- ---------------------------------------------------------------
CREATE TRIGGER trg_before_admission_insert
BEFORE INSERT ON admissions
FOR EACH ROW
BEGIN
    DECLARE current_occupied INT;
    DECLARE capacity INT;

    SELECT occupied_beds, bed_capacity
      INTO current_occupied, capacity
      FROM rooms
     WHERE room_id = NEW.room_id;

    IF current_occupied >= capacity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Room is at full capacity. Cannot admit patient.';
    END IF;
END$$

-- ---------------------------------------------------------------
-- 2. When a patient is admitted, increment room occupancy
-- ---------------------------------------------------------------
CREATE TRIGGER trg_after_admission_insert
AFTER INSERT ON admissions
FOR EACH ROW
BEGIN
    UPDATE rooms
       SET occupied_beds = occupied_beds + 1,
           status = CASE WHEN (occupied_beds + 1) >= bed_capacity
                         THEN 'Occupied' ELSE status END
     WHERE room_id = NEW.room_id;

    INSERT INTO audit_log(table_name, operation, record_id, description)
    VALUES ('admissions', 'INSERT', NEW.admission_id,
            CONCAT('Patient #', NEW.patient_id, ' admitted to room #', NEW.room_id));
END$$

-- ---------------------------------------------------------------
-- 3. When a patient is discharged, free up the room
-- ---------------------------------------------------------------
CREATE TRIGGER trg_after_admission_discharge
AFTER UPDATE ON admissions
FOR EACH ROW
BEGIN
    IF OLD.status = 'Admitted' AND NEW.status = 'Discharged' THEN
        UPDATE rooms
           SET occupied_beds = GREATEST(occupied_beds - 1, 0),
               status = 'Available'
         WHERE room_id = NEW.room_id;

        INSERT INTO audit_log(table_name, operation, record_id, description)
        VALUES ('admissions', 'UPDATE', NEW.admission_id,
                CONCAT('Patient #', NEW.patient_id, ' discharged from room #', NEW.room_id));
    END IF;
END$$

-- ---------------------------------------------------------------
-- 4. Audit trail: new patient registration
-- ---------------------------------------------------------------
CREATE TRIGGER trg_after_patient_insert
AFTER INSERT ON patients
FOR EACH ROW
BEGIN
    INSERT INTO audit_log(table_name, operation, record_id, description)
    VALUES ('patients', 'INSERT', NEW.patient_id,
            CONCAT('New patient registered: ', NEW.first_name, ' ', NEW.last_name));
END$$

-- ---------------------------------------------------------------
-- 5. Audit trail: patient record updates
-- ---------------------------------------------------------------
CREATE TRIGGER trg_after_patient_update
AFTER UPDATE ON patients
FOR EACH ROW
BEGIN
    INSERT INTO audit_log(table_name, operation, record_id, description)
    VALUES ('patients', 'UPDATE', NEW.patient_id,
            CONCAT('Patient record updated: ', NEW.first_name, ' ', NEW.last_name));
END$$

-- ---------------------------------------------------------------
-- 6. Audit trail: billing record created
-- ---------------------------------------------------------------
CREATE TRIGGER trg_after_billing_insert
AFTER INSERT ON billing
FOR EACH ROW
BEGIN
    INSERT INTO audit_log(table_name, operation, record_id, description)
    VALUES ('billing', 'INSERT', NEW.bill_id,
            CONCAT('Bill #', NEW.bill_id, ' generated for patient #', NEW.patient_id));
END$$

DELIMITER ;
