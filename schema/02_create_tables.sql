-- =====================================================
-- Hospital Management System - Table Definitions
-- =====================================================

USE hospital_management;

-- -----------------------------------------------------
-- DEPARTMENTS
-- -----------------------------------------------------
CREATE TABLE departments (
    department_id   INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    location        VARCHAR(100),
    head_doctor_id  INT NULL,
    budget          DECIMAL(12,2) DEFAULT 0,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------
-- DOCTORS
-- -----------------------------------------------------
CREATE TABLE doctors (
    doctor_id       INT AUTO_INCREMENT PRIMARY KEY,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    specialization  VARCHAR(100) NOT NULL,
    department_id   INT,
    phone           VARCHAR(15),
    email           VARCHAR(100) UNIQUE,
    hire_date       DATE NOT NULL,
    salary          DECIMAL(10,2),
    status          ENUM('Active','On Leave','Resigned') DEFAULT 'Active',
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL
);

-- Link department -> head doctor (added after doctors table exists)
ALTER TABLE departments
    ADD CONSTRAINT fk_head_doctor
    FOREIGN KEY (head_doctor_id) REFERENCES doctors(doctor_id) ON DELETE SET NULL;

-- -----------------------------------------------------
-- PATIENTS
-- -----------------------------------------------------
CREATE TABLE patients (
    patient_id          INT AUTO_INCREMENT PRIMARY KEY,
    first_name          VARCHAR(50) NOT NULL,
    last_name           VARCHAR(50) NOT NULL,
    date_of_birth       DATE NOT NULL,
    gender              ENUM('Male','Female','Other') NOT NULL,
    blood_group         VARCHAR(5),
    phone               VARCHAR(15),
    email               VARCHAR(100),
    address             VARCHAR(255),
    emergency_contact   VARCHAR(15),
    registration_date   DATE DEFAULT (CURRENT_DATE)
);

-- -----------------------------------------------------
-- STAFF (non-doctor staff: nurses, receptionists, etc.)
-- -----------------------------------------------------
CREATE TABLE staff (
    staff_id        INT AUTO_INCREMENT PRIMARY KEY,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    role            VARCHAR(50) NOT NULL,
    department_id   INT,
    phone           VARCHAR(15),
    hire_date       DATE NOT NULL,
    salary          DECIMAL(10,2),
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL
);

-- -----------------------------------------------------
-- ROOMS
-- -----------------------------------------------------
CREATE TABLE rooms (
    room_id         INT AUTO_INCREMENT PRIMARY KEY,
    room_number     VARCHAR(10) NOT NULL UNIQUE,
    room_type       ENUM('General','Private','ICU','Emergency') NOT NULL,
    department_id   INT,
    bed_capacity    INT NOT NULL DEFAULT 1,
    occupied_beds   INT NOT NULL DEFAULT 0,
    status          ENUM('Available','Occupied','Maintenance') DEFAULT 'Available',
    daily_rate      DECIMAL(8,2) NOT NULL,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL,
    CHECK (occupied_beds <= bed_capacity)
);

-- -----------------------------------------------------
-- ADMISSIONS
-- -----------------------------------------------------
CREATE TABLE admissions (
    admission_id    INT AUTO_INCREMENT PRIMARY KEY,
    patient_id      INT NOT NULL,
    doctor_id       INT NOT NULL,
    room_id         INT NOT NULL,
    admission_date  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    discharge_date  DATETIME NULL,
    diagnosis       VARCHAR(255),
    status          ENUM('Admitted','Discharged') DEFAULT 'Admitted',
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

-- -----------------------------------------------------
-- APPOINTMENTS
-- -----------------------------------------------------
CREATE TABLE appointments (
    appointment_id      INT AUTO_INCREMENT PRIMARY KEY,
    patient_id          INT NOT NULL,
    doctor_id           INT NOT NULL,
    appointment_date    DATE NOT NULL,
    appointment_time    TIME NOT NULL,
    reason              VARCHAR(255),
    status               ENUM('Scheduled','Completed','Cancelled','No-Show') DEFAULT 'Scheduled',
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    UNIQUE KEY uq_doctor_slot (doctor_id, appointment_date, appointment_time)
);

-- -----------------------------------------------------
-- PRESCRIPTIONS
-- -----------------------------------------------------
CREATE TABLE prescriptions (
    prescription_id     INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id      INT,
    patient_id          INT NOT NULL,
    doctor_id           INT NOT NULL,
    medicine_name       VARCHAR(100) NOT NULL,
    dosage              VARCHAR(50),
    duration_days       INT,
    prescribed_date     DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE SET NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

-- -----------------------------------------------------
-- LAB TESTS
-- -----------------------------------------------------
CREATE TABLE lab_tests (
    test_id         INT AUTO_INCREMENT PRIMARY KEY,
    patient_id      INT NOT NULL,
    doctor_id       INT NOT NULL,
    test_name       VARCHAR(100) NOT NULL,
    test_date       DATE DEFAULT (CURRENT_DATE),
    result          TEXT,
    cost            DECIMAL(8,2),
    status          ENUM('Pending','Completed') DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

-- -----------------------------------------------------
-- INSURANCE
-- -----------------------------------------------------
CREATE TABLE insurance (
    insurance_id     INT AUTO_INCREMENT PRIMARY KEY,
    patient_id       INT NOT NULL,
    provider_name    VARCHAR(100) NOT NULL,
    policy_number    VARCHAR(50) UNIQUE NOT NULL,
    coverage_amount  DECIMAL(10,2),
    expiry_date      DATE,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- BILLING
-- -----------------------------------------------------
CREATE TABLE billing (
    bill_id            INT AUTO_INCREMENT PRIMARY KEY,
    patient_id         INT NOT NULL,
    admission_id       INT,
    bill_date          DATE DEFAULT (CURRENT_DATE),
    room_charges       DECIMAL(10,2) DEFAULT 0,
    doctor_fees        DECIMAL(10,2) DEFAULT 0,
    lab_charges        DECIMAL(10,2) DEFAULT 0,
    medicine_charges   DECIMAL(10,2) DEFAULT 0,
    total_amount       DECIMAL(10,2) GENERATED ALWAYS AS
                        (room_charges + doctor_fees + lab_charges + medicine_charges) STORED,
    payment_status     ENUM('Pending','Paid','Partial') DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (admission_id) REFERENCES admissions(admission_id) ON DELETE SET NULL
);

-- -----------------------------------------------------
-- AUDIT LOG (populated automatically via triggers)
-- -----------------------------------------------------
CREATE TABLE audit_log (
    log_id       INT AUTO_INCREMENT PRIMARY KEY,
    table_name   VARCHAR(50) NOT NULL,
    operation    VARCHAR(20) NOT NULL,
    record_id    INT,
    description  VARCHAR(255),
    changed_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
