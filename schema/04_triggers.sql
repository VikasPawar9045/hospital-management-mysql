-- =====================================================
-- Hospital Management System - Triggers
-- =====================================================
-- These triggers automate room occupancy management and
-- maintain an audit trail of important record changes.
-- =====================================================

USE hospital_management;

DELIMITER $$

-- ---------------------------------------------------------------
-- Lock the room until the admission is committed.
CREATE TRIGGER trg_before_admission_insert
BEFORE INSERT ON admissions FOR EACH ROW
BEGIN
    DECLARE beds_used INT;
    DECLARE capacity INT;
    DECLARE room_state VARCHAR(20);
    IF NEW.status IS NULL OR NEW.status <> 'Admitted' OR NEW.discharge_date IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Start each stay as Admitted.';
    END IF;
    SELECT occupied_beds, bed_capacity, status INTO beds_used, capacity, room_state
    FROM rooms WHERE room_id = NEW.room_id FOR UPDATE;
    IF capacity IS NULL OR room_state IS NULL OR room_state = 'Maintenance'
       OR beds_used >= capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is unavailable or full.';
    END IF;
END$$

-- Evaluate the status first so the new bed is counted exactly once.
CREATE TRIGGER trg_after_admission_insert
AFTER INSERT ON admissions FOR EACH ROW
BEGIN
    UPDATE rooms
    SET status = CASE WHEN occupied_beds + 1 >= bed_capacity THEN 'Occupied'
                      ELSE 'Available' END,
        occupied_beds = occupied_beds + 1
    WHERE room_id = NEW.room_id;
    INSERT INTO audit_log(table_name, operation, record_id, description)
    VALUES ('admissions', 'INSERT', NEW.admission_id,
            CONCAT('Patient #', NEW.patient_id, ' admitted to room #', NEW.room_id));
END$$

-- A transfer requires discharge and a new admission in this sample.
CREATE TRIGGER trg_check_admission_update
BEFORE UPDATE ON admissions FOR EACH ROW
BEGIN
    IF NEW.room_id <> OLD.room_id OR NEW.status IS NULL
       OR (OLD.status = 'Discharged' AND NEW.status <> 'Discharged')
       OR (NEW.status = 'Admitted' AND NEW.discharge_date IS NOT NULL)
       OR (NEW.status = 'Discharged' AND
           (NEW.discharge_date IS NULL OR NEW.discharge_date < NEW.admission_date)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid room, status or discharge time.';
    END IF;
END$$

CREATE TRIGGER trg_after_admission_discharge
AFTER UPDATE ON admissions FOR EACH ROW
BEGIN
    IF OLD.status = 'Admitted' AND NEW.status = 'Discharged' THEN
        UPDATE rooms
        SET occupied_beds = occupied_beds - 1,
            status = IF(status = 'Maintenance', 'Maintenance', 'Available')
        WHERE room_id = OLD.room_id;
        INSERT INTO audit_log(table_name, operation, record_id, description)
        VALUES ('admissions', 'UPDATE', NEW.admission_id,
                CONCAT('Patient #', NEW.patient_id, ' discharged from room #', OLD.room_id));
    END IF;
END$$

-- Audit trail for new patient registration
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
-- Audit trail for patient record updates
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
-- Audit trail for billing record created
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
