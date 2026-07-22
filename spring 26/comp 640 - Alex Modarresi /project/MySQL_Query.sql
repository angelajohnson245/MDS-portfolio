

CREATE DATABASE IF NOT EXISTS ClinicDB;
USE ClinicDB;

-- Use utf8mb4 so VARCHAR handles all languages (like NVARCHAR did)
ALTER DATABASE ClinicDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;



CREATE TABLE Patient (
    patient_id      INT             AUTO_INCREMENT PRIMARY KEY,
    first_name      VARCHAR(100)    NOT NULL,
    last_name       VARCHAR(100)    NOT NULL,
    date_of_birth   DATE            NOT NULL,
    gender          VARCHAR(20)     NULL,
    email           VARCHAR(200)    NULL,
    phone           VARCHAR(20)     NULL,
    address         VARCHAR(300)    NULL,
    insurance_id    VARCHAR(50)     NULL,            -- their insurance member ID
    created_at      DATETIME        NOT NULL DEFAULT (UTC_TIMESTAMP())
) ENGINE=InnoDB;



CREATE TABLE Doctor (
    doctor_id       INT             AUTO_INCREMENT PRIMARY KEY,
    first_name      VARCHAR(100)    NOT NULL,
    last_name       VARCHAR(100)    NOT NULL,
    specialty       VARCHAR(100)    NOT NULL,
    email           VARCHAR(200)    NULL,
    phone           VARCHAR(20)     NULL,
    license_number  VARCHAR(50)     NOT NULL,
    is_active       TINYINT(1)      NOT NULL DEFAULT 1,
    created_at      DATETIME        NOT NULL DEFAULT (UTC_TIMESTAMP())
) ENGINE=InnoDB;


CREATE TABLE ClinicLocation (
    location_id     INT             AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(150)    NOT NULL,
    address         VARCHAR(300)    NOT NULL,
    city            VARCHAR(100)    NOT NULL,
    state           VARCHAR(50)     NOT NULL,
    zip_code        VARCHAR(20)     NOT NULL,
    phone           VARCHAR(20)     NULL,
    is_active       TINYINT(1)      NOT NULL DEFAULT 1,
    deceased_date   DATETIME		NULL,
    created_at      DATETIME        NOT NULL DEFAULT (UTC_TIMESTAMP())
) ENGINE=InnoDB;



CREATE TABLE Room (
    room_id         INT             AUTO_INCREMENT PRIMARY KEY,
    location_id     INT             NOT NULL,
    room_number     VARCHAR(20)     NOT NULL,
    room_type       VARCHAR(50)     NOT NULL,       -- 'EXAM', 'LAB', 'IMAGING', etc.
    is_active       TINYINT(1)      NOT NULL DEFAULT 1,

    CONSTRAINT FK_Room_Location
        FOREIGN KEY (location_id) REFERENCES ClinicLocation(location_id),

    -- No duplicate room numbers inside the same building
    CONSTRAINT UQ_Room_Location_Number
        UNIQUE (location_id, room_number)
) ENGINE=InnoDB;


CREATE TABLE DoctorAvailability (
    availability_id INT             AUTO_INCREMENT PRIMARY KEY,
    doctor_id       INT             NOT NULL,
    location_id     INT             NOT NULL,
    day_of_week     TINYINT         NOT NULL,       -- 0=Sun … 6=Sat
    start_time      TIME            NOT NULL,
    end_time        TIME            NOT NULL,

    CONSTRAINT FK_Avail_Doctor
        FOREIGN KEY (doctor_id) REFERENCES Doctor(doctor_id),
    CONSTRAINT FK_Avail_Location
        FOREIGN KEY (location_id) REFERENCES ClinicLocation(location_id),

    -- start must be before end
    CONSTRAINT CK_Avail_Times CHECK (start_time < end_time),
    -- valid day range
    CONSTRAINT CK_Avail_Day   CHECK (day_of_week BETWEEN 0 AND 6)
) ENGINE=InnoDB;



CREATE TABLE Service (
    service_id      INT             AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(150)    NOT NULL,        -- e.g. 'General Consultation'
    description     VARCHAR(500)    NULL,
    base_price      DECIMAL(10,2)   NOT NULL,        -- price before any discount
    is_active       TINYINT(1)      NOT NULL DEFAULT 1,

    CONSTRAINT CK_Service_Price CHECK (base_price >= 0)
) ENGINE=InnoDB;



CREATE TABLE Appointment (
    appointment_id  INT             AUTO_INCREMENT PRIMARY KEY,
    patient_id      INT             NOT NULL,
    doctor_id       INT             NOT NULL,
    location_id     INT             NOT NULL,
    room_id         INT             NULL,            -- NULL when telehealth
    mode            VARCHAR(20)     NOT NULL,        -- 'IN_PERSON' or 'TELEHEALTH'
    status          VARCHAR(20)     NOT NULL DEFAULT 'SCHEDULED',
                                                     -- SCHEDULED / COMPLETED / CANCELLED / NO_SHOW
    appointment_date DATE           NOT NULL,
    start_time      TIME            NOT NULL,
    end_time        TIME            NOT NULL,
    notes           VARCHAR(1000)   NULL,
    created_at      DATETIME        NOT NULL DEFAULT (UTC_TIMESTAMP()),

    CONSTRAINT FK_Appt_Patient
        FOREIGN KEY (patient_id)  REFERENCES Patient(patient_id),
    CONSTRAINT FK_Appt_Doctor
        FOREIGN KEY (doctor_id)   REFERENCES Doctor(doctor_id),
    CONSTRAINT FK_Appt_Location
        FOREIGN KEY (location_id) REFERENCES ClinicLocation(location_id),
    CONSTRAINT FK_Appt_Room
        FOREIGN KEY (room_id)     REFERENCES Room(room_id),

    CONSTRAINT CK_Appt_Mode
        CHECK (mode IN ('IN_PERSON', 'TELEHEALTH')),
    CONSTRAINT CK_Appt_Status
        CHECK (status IN ('SCHEDULED','COMPLETED','CANCELLED','NO_SHOW')),
    CONSTRAINT CK_Appt_Times
        CHECK (start_time < end_time),

    -- *** BUSINESS RULE 1 ***
    -- Telehealth = no room.  In-person = must have room.
    CONSTRAINT CK_Telehealth_No_Room
        CHECK (
            (mode = 'TELEHEALTH'  AND room_id IS NULL)
            OR
            (mode = 'IN_PERSON'   AND room_id IS NOT NULL)
        )
) ENGINE=InnoDB;



CREATE TABLE AppointmentService (
    appointment_id  INT             NOT NULL,
    service_id      INT             NOT NULL,
    quantity        INT             NOT NULL DEFAULT 1,
    unit_price      DECIMAL(10,2)   NOT NULL,        -- price at time of visit

    PRIMARY KEY (appointment_id, service_id),

    CONSTRAINT FK_AS_Appointment
        FOREIGN KEY (appointment_id) REFERENCES Appointment(appointment_id),
    CONSTRAINT FK_AS_Service
        FOREIGN KEY (service_id)     REFERENCES Service(service_id),

    CONSTRAINT CK_AS_Qty   CHECK (quantity >= 1),
    CONSTRAINT CK_AS_Price CHECK (unit_price >= 0)
) ENGINE=InnoDB;



CREATE TABLE Invoice (
    invoice_id      INT             AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT             NOT NULL,
    patient_id      INT             NOT NULL,
    subtotal        DECIMAL(10,2)   NOT NULL DEFAULT 0,
    discount        DECIMAL(10,2)   NOT NULL DEFAULT 0,
    tax_rate        DECIMAL(5,4)    NOT NULL DEFAULT 0,     -- e.g. 0.0750 = 7.5%
    tax_amount      DECIMAL(10,2)   NOT NULL DEFAULT 0,
    total           DECIMAL(10,2)   NOT NULL DEFAULT 0,
    status          VARCHAR(20)     NOT NULL DEFAULT 'PENDING',
    created_at      DATETIME        NOT NULL DEFAULT (UTC_TIMESTAMP()),

    CONSTRAINT FK_Inv_Appointment
        FOREIGN KEY (appointment_id) REFERENCES Appointment(appointment_id),
    CONSTRAINT FK_Inv_Patient
        FOREIGN KEY (patient_id)     REFERENCES Patient(patient_id),

    -- One invoice per appointment
    CONSTRAINT UQ_Inv_Appointment UNIQUE (appointment_id),

    CONSTRAINT CK_Inv_Subtotal CHECK (subtotal >= 0),
    CONSTRAINT CK_Inv_Discount CHECK (discount >= 0),
    CONSTRAINT CK_Inv_Tax      CHECK (tax_amount >= 0),
    CONSTRAINT CK_Inv_Total    CHECK (total >= 0),
    CONSTRAINT CK_Inv_Status   CHECK (status IN ('PENDING','PAID','PARTIAL','CANCELLED'))
) ENGINE=InnoDB;



CREATE TABLE Payment (
    payment_id      INT             AUTO_INCREMENT PRIMARY KEY,
    invoice_id      INT             NOT NULL,
    amount          DECIMAL(10,2)   NOT NULL,
    payment_method  VARCHAR(30)     NOT NULL,
    payment_date    DATETIME        NOT NULL DEFAULT (UTC_TIMESTAMP()),
    reference_no    VARCHAR(100)    NULL,

    CONSTRAINT FK_Pay_Invoice
        FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),

    CONSTRAINT CK_Pay_Amount CHECK (amount > 0),
    CONSTRAINT CK_Pay_Method CHECK (payment_method IN ('CASH','CARD','INSURANCE','ONLINE'))
) ENGINE=InnoDB;



CREATE TABLE InsuranceClaim (
    claim_id        INT             AUTO_INCREMENT PRIMARY KEY,
    invoice_id      INT             NOT NULL,
    patient_id      INT             NOT NULL,
    insurance_provider VARCHAR(150) NOT NULL,
    policy_number   VARCHAR(50)     NOT NULL,
    amount_claimed  DECIMAL(10,2)   NOT NULL,
    amount_approved DECIMAL(10,2)   NULL,
    status          VARCHAR(20)     NOT NULL DEFAULT 'SUBMITTED',
    submitted_at    DATETIME        NOT NULL DEFAULT (UTC_TIMESTAMP()),
    resolved_at     DATETIME        NULL,

    CONSTRAINT FK_Claim_Invoice
        FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
    CONSTRAINT FK_Claim_Patient
        FOREIGN KEY (patient_id) REFERENCES Patient(patient_id),

    CONSTRAINT CK_Claim_Amount CHECK (amount_claimed > 0),
    CONSTRAINT CK_Claim_Status CHECK (status IN ('SUBMITTED','APPROVED','DENIED','PARTIAL'))
) ENGINE=InnoDB;



CREATE TABLE Prescription (
    prescription_id INT             AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT             NOT NULL,
    patient_id      INT             NOT NULL,
    doctor_id       INT             NOT NULL,
    medication_name VARCHAR(200)    NOT NULL,
    dosage          VARCHAR(100)    NOT NULL,
    duration_days   INT             NULL,
    notes           VARCHAR(500)    NULL,
    prescribed_at   DATETIME        NOT NULL DEFAULT (UTC_TIMESTAMP()),

    CONSTRAINT FK_Rx_Appointment
        FOREIGN KEY (appointment_id) REFERENCES Appointment(appointment_id),
    CONSTRAINT FK_Rx_Patient
        FOREIGN KEY (patient_id) REFERENCES Patient(patient_id),
    CONSTRAINT FK_Rx_Doctor
        FOREIGN KEY (doctor_id)  REFERENCES Doctor(doctor_id)
) ENGINE=InnoDB;



CREATE TABLE LabOrder (
    lab_order_id    INT             AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT             NOT NULL,
    patient_id      INT             NOT NULL,
    doctor_id       INT             NOT NULL,
    test_name       VARCHAR(200)    NOT NULL,
    status          VARCHAR(20)     NOT NULL DEFAULT 'ORDERED',
    result_summary  VARCHAR(1000)   NULL,
    ordered_at      DATETIME        NOT NULL DEFAULT (UTC_TIMESTAMP()),
    completed_at    DATETIME        NULL,

    CONSTRAINT FK_Lab_Appointment
        FOREIGN KEY (appointment_id) REFERENCES Appointment(appointment_id),
    CONSTRAINT FK_Lab_Patient
        FOREIGN KEY (patient_id) REFERENCES Patient(patient_id),
    CONSTRAINT FK_Lab_Doctor
        FOREIGN KEY (doctor_id)  REFERENCES Doctor(doctor_id),

    CONSTRAINT CK_Lab_Status CHECK (status IN ('ORDERED','IN_PROGRESS','COMPLETED'))
) ENGINE=InnoDB;



CREATE TABLE Feedback (
    feedback_id     INT             AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT             NOT NULL,
    patient_id      INT             NOT NULL,
    rating          TINYINT         NOT NULL,        -- 1 to 5 stars
    comments        VARCHAR(2000)   NULL,
    submitted_at    DATETIME        NOT NULL DEFAULT (UTC_TIMESTAMP()),

    CONSTRAINT FK_Fb_Appointment
        FOREIGN KEY (appointment_id) REFERENCES Appointment(appointment_id),
    CONSTRAINT FK_Fb_Patient
        FOREIGN KEY (patient_id) REFERENCES Patient(patient_id),

    CONSTRAINT CK_Fb_Rating CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;



-- *** BUSINESS RULE 2 ***
-- Stored Procedure: Calculate invoice total correctly.
-- MySQL uses DELIMITER trick instead of GO.

DELIMITER //

CREATE PROCEDURE sp_CalculateInvoiceTotal(IN p_invoice_id INT)
BEGIN
    DECLARE v_subtotal  DECIMAL(10,2);
    DECLARE v_discount  DECIMAL(10,2);
    DECLARE v_tax_rate  DECIMAL(5,4);
    DECLARE v_tax_amount DECIMAL(10,2);
    DECLARE v_total     DECIMAL(10,2);
    DECLARE v_appt_id   INT;

    -- Get the appointment linked to this invoice
    SELECT appointment_id, discount, tax_rate
    INTO   v_appt_id, v_discount, v_tax_rate
    FROM   Invoice
    WHERE  invoice_id = p_invoice_id;

    -- Sum up the services
    SELECT IFNULL(SUM(quantity * unit_price), 0)
    INTO   v_subtotal
    FROM   AppointmentService
    WHERE  appointment_id = v_appt_id;

    -- Calculate tax on (subtotal - discount)
    SET v_tax_amount = ROUND((v_subtotal - v_discount) * v_tax_rate, 2);
    IF v_tax_amount < 0 THEN
        SET v_tax_amount = 0;
    END IF;

    -- Final total
    SET v_total = v_subtotal - v_discount + v_tax_amount;
    IF v_total < 0 THEN
        SET v_total = 0;
    END IF;

    UPDATE Invoice
    SET    subtotal   = v_subtotal,
           tax_amount = v_tax_amount,
           total      = v_total
    WHERE  invoice_id = p_invoice_id;
END //

DELIMITER ;



-- *** BUSINESS RULE 3 ***
-- Trigger: Block a payment if it would exceed the remaining
-- balance on the invoice.  (No accidental overpayment.)


DELIMITER //

CREATE TRIGGER trg_Payment_NoOverpay
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_invoice_total   DECIMAL(10,2);
    DECLARE v_total_paid      DECIMAL(10,2);
    DECLARE v_balance         DECIMAL(10,2);

    -- Get the invoice total
    SELECT total
    INTO   v_invoice_total
    FROM   Invoice
    WHERE  invoice_id = NEW.invoice_id;

    -- Get how much has already been paid
    SELECT IFNULL(SUM(amount), 0)
    INTO   v_total_paid
    FROM   Payment
    WHERE  invoice_id = NEW.invoice_id;

    -- Remaining balance
    SET v_balance = v_invoice_total - v_total_paid;

    -- Block if payment exceeds balance
    IF NEW.amount > v_balance THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment rejected: amount exceeds remaining balance on invoice.';
    END IF;
END //

DELIMITER ;



-- Auto-update invoice status AFTER a payment is inserted


DELIMITER //

CREATE TRIGGER trg_Payment_UpdateStatus
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_total      DECIMAL(10,2);
    DECLARE v_total_paid DECIMAL(10,2);

    SELECT total INTO v_total
    FROM   Invoice WHERE invoice_id = NEW.invoice_id;

    SELECT IFNULL(SUM(amount), 0) INTO v_total_paid
    FROM   Payment WHERE invoice_id = NEW.invoice_id;

    IF v_total_paid >= v_total THEN
        UPDATE Invoice SET status = 'PAID'    WHERE invoice_id = NEW.invoice_id;
    ELSE
        UPDATE Invoice SET status = 'PARTIAL' WHERE invoice_id = NEW.invoice_id;
    END IF;
END //

DELIMITER ;



-- HELPFUL INDEXES  (Speed up common queries)

CREATE INDEX IX_Appt_Patient    ON Appointment(patient_id);
CREATE INDEX IX_Appt_Doctor     ON Appointment(doctor_id);
CREATE INDEX IX_Appt_Date       ON Appointment(appointment_date);
CREATE INDEX IX_Appt_Location   ON Appointment(location_id);
CREATE INDEX IX_Invoice_Patient  ON Invoice(patient_id);
CREATE INDEX IX_Payment_Invoice  ON Payment(invoice_id);
CREATE INDEX IX_Rx_Patient       ON Prescription(patient_id);
CREATE INDEX IX_Lab_Patient      ON LabOrder(patient_id);
CREATE INDEX IX_Feedback_Appt    ON Feedback(appointment_id);
CREATE INDEX IX_Claim_Invoice    ON InsuranceClaim(invoice_id);


--  SEEDING DATA 
USE ClinicDB;


-- 1. LOCATIONS  (3 physical + 1 virtual)

INSERT INTO ClinicLocation (name, address, city, state, zip_code, phone) VALUES
('Hollywood Clinic',       '100 Sunset Blvd',    'Los Angeles',  'CA', '90028', '323-555-0101'),
('Beverly Hills Clinic',   '200 Rodeo Drive',     'Beverly Hills','CA', '90210', '310-555-0202'),
('Santa Monica Clinic',    '300 Ocean Avenue',    'Santa Monica', 'CA', '90401', '310-555-0303'),
('Online Virtual Clinic',  'NA',  'NA',  'NA', '00000', '800-555-0000');

-- location_id: 1=Hollywood, 2=Beverly Hills, 3=Santa Monica, 4=Virtual


-- 2. ROOMS  (physical locations only — virtual has none)


-- Hollywood Clinic (location_id = 1)
INSERT INTO Room (location_id, room_number, room_type) VALUES
(1, '101',   'EXAM'),
(1, '102',   'EXAM'),
(1, '103',   'EXAM'),
(1, 'LAB-A', 'LAB'),
(1, 'IMG-A', 'IMAGING');

-- Beverly Hills Clinic (location_id = 2)
INSERT INTO Room (location_id, room_number, room_type) VALUES
(2, '201',   'EXAM'),
(2, '202',   'EXAM'),
(2, '203',   'EXAM'),
(2, 'LAB-B', 'LAB'),
(2, 'IMG-B', 'IMAGING');

-- Santa Monica Clinic (location_id = 3)
INSERT INTO Room (location_id, room_number, room_type) VALUES
(3, '301',   'EXAM'),
(3, '302',   'EXAM'),
(3, '303',   'EXAM'),
(3, 'LAB-C', 'LAB'),
(3, 'IMG-C', 'IMAGING');

-- room_id reference:
-- Hollywood:     101=1, 102=2, 103=3, LAB-A=4, IMG-A=5
-- Beverly Hills: 201=6, 202=7, 203=8, LAB-B=9, IMG-B=10
-- Santa Monica:  301=11,302=12,303=13,LAB-C=14,IMG-C=15


-- 3. DOCTORS  (5 famous public figures as fictional doctors)

INSERT INTO Doctor (first_name, last_name, specialty, email, phone, license_number) VALUES
('Snow',     'White',    'Neurology',          'Snow.White@clinic.com',     '310-900-0001', 'MD-EM001'),
('Oprah',    'Winfrey', 'Psychiatry',          'oprah.w@clinic.com',       '310-900-0002', 'MD-OW002'),
('Neil',     'Tyson',   'Internal Medicine',   'neil.tyson@clinic.com',    '310-900-0003', 'MD-NT003'),
('Michelle', 'Obama',   'Family Medicine',     'michelle.o@clinic.com',    '310-900-0004', 'MD-MO004'),
('Bill',     'Gates',   'Infectious Disease',  'bill.gates@clinic.com',    '310-900-0005', 'MD-BG005');

-- doctor_id: 1=Snow, 2=Oprah, 3=Neil, 4=Michelle, 5=Bill


-- 4. DOCTOR AVAILABILITY
--    Each doctor covers all 4 locations including virtual

INSERT INTO DoctorAvailability (doctor_id, location_id, day_of_week, start_time, end_time) VALUES
-- Snow White (Neurology)
(1, 1, 1, '08:00', '16:00'),   -- Hollywood,      Monday
(1, 2, 3, '08:00', '16:00'),   -- Beverly Hills,  Wednesday
(1, 3, 5, '08:00', '14:00'),   -- Santa Monica,   Friday
(1, 4, 2, '06:00', '22:00'),   -- Virtual,        Tuesday

-- Oprah Winfrey (Psychiatry)
(2, 2, 1, '09:00', '17:00'),   -- Beverly Hills,  Monday
(2, 1, 3, '09:00', '17:00'),   -- Hollywood,      Wednesday
(2, 3, 5, '09:00', '15:00'),   -- Santa Monica,   Friday
(2, 4, 4, '06:00', '22:00'),   -- Virtual,        Thursday

-- Neil Tyson (Internal Medicine)
(3, 3, 2, '08:00', '15:00'),   -- Santa Monica,   Tuesday
(3, 1, 4, '08:00', '15:00'),   -- Hollywood,      Thursday
(3, 2, 5, '09:00', '14:00'),   -- Beverly Hills,  Friday
(3, 4, 1, '06:00', '22:00'),   -- Virtual,        Monday

-- Michelle Obama (Family Medicine)
(4, 2, 2, '10:00', '18:00'),   -- Beverly Hills,  Tuesday
(4, 3, 3, '10:00', '18:00'),   -- Santa Monica,   Wednesday
(4, 1, 5, '10:00', '16:00'),   -- Hollywood,      Friday
(4, 4, 3, '06:00', '22:00'),   -- Virtual,        Wednesday

-- Bill Gates (Infectious Disease)
(5, 1, 2, '07:00', '14:00'),   -- Hollywood,      Tuesday
(5, 3, 4, '07:00', '14:00'),   -- Santa Monica,   Thursday
(5, 2, 1, '07:00', '13:00'),   -- Beverly Hills,  Monday
(5, 4, 5, '06:00', '22:00');   -- Virtual,        Friday


-- 5. SERVICES

INSERT INTO Service (name, base_price) VALUES
('General Consultation',        75.00),   -- 1
('Neurology Consultation',     200.00),   -- 2
('Psychiatry Session',         180.00),   -- 3
('Internal Medicine Consult',  160.00),   -- 4
('Family Medicine Consult',    100.00),   -- 5
('Infectious Disease Consult', 190.00),   -- 6
('Blood Test - CBC',            45.00),   -- 7
('Lipid Panel',                 55.00),   -- 8
('X-Ray',                      120.00),   -- 9
('MRI Scan',                   450.00),   -- 10
('ECG / Heart Tracing',        100.00),   -- 11
('Urine Test',                  35.00),   -- 12
('Allergy Skin Test',           95.00),   -- 13
('Vaccination',                 60.00),   -- 14
('Dermatology Exam',            90.00);   -- 15


-- 6. PATIENTS  (15 famous actors & actresses)

INSERT INTO Patient (first_name, last_name, date_of_birth, gender, email, phone, insurance_id) VALUES
('Tom',      'Hanks',      '1956-07-09', 'Male',   'tom.hanks@email.com',      '310-101-0001', 'INS-001'),  -- 1
('Meryl',    'Streep',     '1949-06-22', 'Female', 'meryl.streep@email.com',   '310-101-0002', 'INS-002'),  -- 2
('Denzel',   'Washington', '1954-12-28', 'Male',   'denzel.w@email.com',       '310-101-0003', 'INS-003'),  -- 3
('Jennifer', 'Lawrence',   '1990-08-15', 'Female', 'jen.lawrence@email.com',   '310-101-0004', 'INS-004'),  -- 4
('Brad',     'Pitt',       '1963-12-18', 'Male',   'brad.pitt@email.com',      '310-101-0005', NULL),       -- 5
('Scarlett', 'Johansson',  '1984-11-22', 'Female', 'scarlett.j@email.com',     '310-101-0006', 'INS-006'),  -- 6
('Leonardo', 'DiCaprio',   '1974-11-11', 'Male',   'leo.dicaprio@email.com',   '310-101-0007', 'INS-007'),  -- 7
('Cate',     'Blanchett',  '1969-05-14', 'Female', 'cate.blanchett@email.com', '310-101-0008', 'INS-008'),  -- 8
('Will',     'Smith',      '1968-09-25', 'Male',   'will.smith@email.com',     '310-101-0009', NULL),       -- 9
('Angelina', 'Jolie',      '1975-06-04', 'Female', 'angelina.jolie@email.com', '310-101-0010', 'INS-010'),  -- 10
('Robert',   'Downey',     '1965-04-04', 'Male',   'rdj@email.com',            '310-101-0011', 'INS-011'),  -- 11
('Natalie',  'Portman',    '1981-06-09', 'Female', 'natalie.p@email.com',      '310-101-0012', 'INS-012'),  -- 12
('Chris',    'Evans',      '1981-06-13', 'Male',   'chris.evans@email.com',    '310-101-0013', 'INS-013'),  -- 13
('Viola',    'Davis',      '1965-08-11', 'Female', 'viola.davis@email.com',    '310-101-0014', 'INS-014'),  -- 14
('Ryan',     'Reynolds',   '1976-10-23', 'Male',   'ryan.r@email.com',         '310-101-0015', NULL);       -- 15


-- 7. APPOINTMENTS
--    Spread across all 4 locations
--    Mix: COMPLETED, SCHEDULED, NO_SHOW, CANCELLED
--         IN_PERSON and TELEHEALTH

INSERT INTO Appointment (patient_id, doctor_id, location_id, room_id, mode, status, appointment_date, start_time, end_time, notes) VALUES

-- ── HOLLYWOOD CLINIC (location 1) ───────────────────────────
(1,  1, 1, 1,    'IN_PERSON',  'COMPLETED', '2026-03-02', '08:00', '08:30', 'Chronic headache evaluation'),          -- 1  Tom      → Snow
(3,  3, 1, 2,    'IN_PERSON',  'COMPLETED', '2026-03-06', '08:00', '08:30', 'Annual physical'),                      -- 2  Denzel   → Neil
(5,  5, 1, 3,    'IN_PERSON',  'COMPLETED', '2026-03-11', '07:00', '07:30', 'Travel vaccine consultation'),          -- 3  Brad     → Bill
(9,  4, 1, 1,    'IN_PERSON',  'COMPLETED', '2026-03-12', '10:00', '10:30', 'Routine wellness check'),               -- 4  Will     → Michelle
(11, 1, 1, 2,    'IN_PERSON',  'COMPLETED', '2026-03-14', '08:00', '08:45', 'Neurological screening'),               -- 5  RDJ      → Snow
(13, 2, 1, 3,    'IN_PERSON',  'COMPLETED', '2026-03-18', '09:00', '09:45', 'Stress and burnout assessment'),        -- 6  Chris    → Oprah
(15, 5, 1, 1,    'IN_PERSON',  'COMPLETED', '2026-03-20', '07:00', '07:30', 'Flu vaccine and checkup'),              -- 7  Ryan     → Bill
(7,  1, 1, 2,    'IN_PERSON',  'COMPLETED', '2026-03-24', '08:30', '09:00', 'Migraine follow-up + MRI review'),      -- 8  Leo      → Snow
(5,  3, 1, 3,    'IN_PERSON',  'NO_SHOW',   '2026-03-27', '08:00', '08:30', NULL),                                   -- 9  Brad     no-show
(9,  1, 1, 1,    'IN_PERSON',  'NO_SHOW',   '2026-03-28', '09:00', '09:30', NULL),                                   -- 10 Will     no-show
(1,  3, 1, 2,    'IN_PERSON',  'SCHEDULED', '2026-05-05', '08:00', '08:30', 'Follow-up blood work review'),          -- 11 Tom      upcoming
(11, 4, 1, 3,    'IN_PERSON',  'SCHEDULED', '2026-05-09', '10:00', '10:30', 'Post-treatment wellness visit'),        -- 12 RDJ      upcoming

-- ── BEVERLY HILLS CLINIC (location 2) ───────────────────────
(2,  2, 2, 6,    'IN_PERSON',  'COMPLETED', '2026-03-03', '09:00', '09:45', 'Anxiety and mood review'),              -- 13 Meryl    → Oprah
(4,  4, 2, 7,    'IN_PERSON',  'COMPLETED', '2026-03-05', '10:00', '10:30', 'Flu symptoms treatment'),               -- 14 Jennifer → Michelle
(6,  2, 2, 6,    'IN_PERSON',  'COMPLETED', '2026-03-10', '09:00', '09:30', 'Depression screening'),                 -- 15 Scarlett → Oprah
(10, 5, 2, 7,    'IN_PERSON',  'COMPLETED', '2026-03-13', '07:30', '08:00', 'Vaccination booster'),                  -- 16 Angelina → Bill
(14, 2, 2, 8,    'IN_PERSON',  'COMPLETED', '2026-03-17', '09:00', '09:50', 'Therapy intake session'),               -- 17 Viola    → Oprah
(12, 3, 2, 6,    'IN_PERSON',  'COMPLETED', '2026-03-19', '09:00', '09:30', 'Blood panel review'),                   -- 18 Natalie  → Neil
(6,  4, 2, NULL, 'TELEHEALTH', 'CANCELLED', '2026-03-25', '10:00', '10:20', 'Patient cancelled last minute'),        -- 19 Scarlett cancelled
(2,  1, 2, 7,    'IN_PERSON',  'SCHEDULED', '2026-05-06', '08:00', '08:20', 'Neuro consult follow-up'),              -- 20 Meryl    upcoming
(4,  2, 2, 6,    'IN_PERSON',  'SCHEDULED', '2026-05-12', '10:00', '10:30', 'Monthly wellness visit'),               -- 21 Jennifer upcoming

-- ── SANTA MONICA CLINIC (location 3) ────────────────────────
(8,  3, 3, 11,   'IN_PERSON',  'COMPLETED', '2026-03-04', '09:00', '09:30', 'Thyroid and general health check'),     -- 22 Cate     → Neil
(7,  1, 3, 12,   'IN_PERSON',  'COMPLETED', '2026-03-09', '08:30', '09:15', 'MRI follow-up evaluation'),             -- 23 Leo      → Snow
(10, 4, 3, 11,   'IN_PERSON',  'COMPLETED', '2026-03-16', '10:30', '11:00', 'Family medicine consult'),              -- 24 Angelina → Michelle
(12, 3, 3, 12,   'IN_PERSON',  'COMPLETED', '2026-03-21', '09:00', '09:30', 'CBC blood test follow-up'),             -- 25 Natalie  → Neil
(15, 4, 3, 11,   'IN_PERSON',  'NO_SHOW',   '2026-03-26', '10:00', '10:30', NULL),                                   -- 26 Ryan     no-show
(8,  2, 3, 12,   'IN_PERSON',  'SCHEDULED', '2026-05-07', '09:30', '10:00', 'Ongoing therapy sessions'),             -- 27 Cate     upcoming
(13, 5, 3, 13,   'IN_PERSON',  'SCHEDULED', '2026-05-08', '07:00', '07:30', 'Infectious disease follow-up'),         -- 28 Chris    upcoming

-- ── ONLINE VIRTUAL CLINIC (location 4) ──────────────────────
(2,  1, 4, NULL, 'TELEHEALTH', 'COMPLETED', '2026-04-01', '08:00', '08:20', 'Neuro follow-up via telehealth'),       -- 29 Meryl    → Snow
(5,  3, 4, NULL, 'TELEHEALTH', 'COMPLETED', '2026-04-07', '09:00', '09:20', 'Post-travel checkup online'),           -- 30 Brad     → Neil
(8,  2, 4, NULL, 'TELEHEALTH', 'COMPLETED', '2026-04-07', '10:00', '10:30', 'Online therapy session'),               -- 31 Cate     → Oprah
(11, 4, 4, NULL, 'TELEHEALTH', 'COMPLETED', '2026-04-10', '11:00', '11:20', 'Family medicine online consult'),       -- 32 RDJ      → Michelle
(13, 5, 4, NULL, 'TELEHEALTH', 'COMPLETED', '2026-04-11', '07:00', '07:20', 'Infectious disease online follow-up'),  -- 33 Chris    → Bill
(3,  2, 4, NULL, 'TELEHEALTH', 'COMPLETED', '2026-04-14', '09:00', '09:30', 'Mental wellness online check'),         -- 34 Denzel   → Oprah
(7,  3, 4, NULL, 'TELEHEALTH', 'COMPLETED', '2026-04-15', '08:00', '08:20', 'Lab results review online'),            -- 35 Leo      → Neil
(1,  4, 4, NULL, 'TELEHEALTH', 'COMPLETED', '2026-04-16', '10:00', '10:20', 'Quick family medicine check'),          -- 36 Tom      → Michelle
(14, 5, 4, NULL, 'TELEHEALTH', 'COMPLETED', '2026-04-17', '07:00', '07:20', 'Vaccination advice online'),            -- 37 Viola    → Bill
(6,  1, 4, NULL, 'TELEHEALTH', 'SCHEDULED', '2026-05-13', '08:00', '08:20', 'Online neuro screening'),               -- 38 Scarlett upcoming
(4,  3, 4, NULL, 'TELEHEALTH', 'SCHEDULED', '2026-05-14', '09:00', '09:20', 'Online lab results review'),            -- 39 Jennifer upcoming
(14, 3, 4, NULL, 'TELEHEALTH', 'CANCELLED', '2026-04-18', '10:00', '10:20', 'Patient cancelled'),                    -- 40 Viola    cancelled
(15, 2, 4, NULL, 'TELEHEALTH', 'NO_SHOW',   '2026-04-19', '11:00', '11:20', NULL);                                   -- 41 Ryan     no-show


-- 8. APPOINTMENT SERVICES  (completed visits only)

INSERT INTO AppointmentService (appointment_id, service_id, quantity, unit_price) VALUES
-- Hollywood
(1,  2,  1, 200.00), (1,  7,  1,  45.00),   -- Tom:     Neuro + CBC
(2,  4,  1, 160.00), (2,  8,  1,  55.00),   -- Denzel:  Internal med + Lipid
(3,  6,  1, 190.00), (3,  14, 2,  60.00),   -- Brad:    Infect. disease + 2x vaccine
(4,  5,  1, 100.00), (4,  11, 1, 100.00),   -- Will:    Family med + ECG
(5,  2,  1, 200.00), (5,  9,  1, 120.00),   -- RDJ:     Neuro + X-Ray
(6,  3,  1, 180.00), (6,  13, 1,  95.00),   -- Chris:   Psychiatry + Allergy test
(7,  6,  1, 190.00), (7,  14, 1,  60.00),   -- Ryan:    Infect. disease + Vaccine
(8,  2,  1, 200.00), (8,  10, 1, 450.00),   -- Leo:     Neuro + MRI
-- Beverly Hills
(13, 3,  1, 180.00),                         -- Meryl:   Psychiatry
(14, 5,  1, 100.00), (14, 12, 1,  35.00),   -- Jennifer:Family med + Urine test
(15, 3,  1, 180.00),                         -- Scarlett:Psychiatry
(16, 6,  1, 190.00), (16, 14, 1,  60.00),   -- Angelina:Infect. disease + Vaccine
(17, 3,  1, 180.00), (17, 13, 1,  95.00),   -- Viola:   Psychiatry + Allergy
(18, 4,  1, 160.00), (18, 7,  1,  45.00),   -- Natalie: Internal med + CBC
-- Santa Monica
(22, 4,  1, 160.00), (22, 7,  1,  45.00),   -- Cate:    Internal med + CBC
(23, 2,  1, 200.00), (23, 10, 1, 450.00),   -- Leo:     Neuro + MRI (2nd visit)
(24, 5,  1, 100.00),                         -- Angelina:Family med
(25, 4,  1, 160.00), (25, 8,  1,  55.00),   -- Natalie: Internal med + Lipid
-- Virtual
(29, 2,  1, 200.00),                         -- Meryl:   Neuro online
(30, 4,  1, 160.00),                         -- Brad:    Internal med online
(31, 3,  1, 180.00),                         -- Cate:    Psychiatry online
(32, 5,  1, 100.00),                         -- RDJ:     Family med online
(33, 6,  1, 190.00),                         -- Chris:   Infect. disease online
(34, 3,  1, 180.00),                         -- Denzel:  Psychiatry online
(35, 4,  1, 160.00),                         -- Leo:     Internal med online
(36, 5,  1, 100.00),                         -- Tom:     Family med online
(37, 6,  1, 190.00), (37, 14, 1,  60.00);   -- Viola:   Infect. disease + Vaccine


-- 9. INVOICES

INSERT INTO Invoice (appointment_id, patient_id, subtotal, discount, tax_rate, tax_amount, total, status) VALUES
-- Hollywood
(1,  1,  245.00,  0.00, 0.0000,  0.00,  245.00, 'PENDING'),
(2,  3,  215.00,  0.00, 0.0750, 16.13,  231.13, 'PENDING'),
(3,  5,  310.00,  0.00, 0.0000,  0.00,  310.00, 'PENDING'),
(4,  9,  200.00,  0.00, 0.0750, 15.00,  215.00, 'PENDING'),
(5,  11, 320.00, 30.00, 0.0750, 21.75,  311.75, 'PENDING'),
(6,  13, 275.00,  0.00, 0.0750, 20.63,  295.63, 'PENDING'),
(7,  15, 250.00,  0.00, 0.0000,  0.00,  250.00, 'PENDING'),
(8,  7,  650.00, 50.00, 0.0750, 45.00,  645.00, 'PENDING'),
-- Beverly Hills
(13, 2,  180.00, 20.00, 0.0750, 12.00,  172.00, 'PENDING'),
(14, 4,  135.00, 10.00, 0.0000,  0.00,  125.00, 'PENDING'),
(15, 6,  180.00,  0.00, 0.0000,  0.00,  180.00, 'PENDING'),
(16, 10, 250.00,  0.00, 0.0000,  0.00,  250.00, 'PENDING'),
(17, 14, 275.00, 25.00, 0.0750, 18.75,  268.75, 'PENDING'),
(18, 12, 205.00,  0.00, 0.0750, 15.38,  220.38, 'PENDING'),
-- Santa Monica
(22, 8,  205.00,  0.00, 0.0750, 15.38,  220.38, 'PENDING'),
(23, 7,  650.00, 50.00, 0.0750, 45.00,  645.00, 'PENDING'),
(24, 10, 100.00,  0.00, 0.0000,  0.00,  100.00, 'PENDING'),
(25, 12, 215.00,  0.00, 0.0750, 16.13,  231.13, 'PENDING'),
-- Virtual
(29, 2,  200.00,  0.00, 0.0000,  0.00,  200.00, 'PENDING'),
(30, 5,  160.00,  0.00, 0.0000,  0.00,  160.00, 'PENDING'),
(31, 8,  180.00,  0.00, 0.0000,  0.00,  180.00, 'PENDING'),
(32, 11, 100.00,  0.00, 0.0000,  0.00,  100.00, 'PENDING'),
(33, 13, 190.00,  0.00, 0.0000,  0.00,  190.00, 'PENDING'),
(34, 3,  180.00,  0.00, 0.0000,  0.00,  180.00, 'PENDING'),
(35, 7,  160.00,  0.00, 0.0000,  0.00,  160.00, 'PENDING'),
(36, 1,  100.00,  0.00, 0.0000,  0.00,  100.00, 'PENDING'),
(37, 14, 250.00,  0.00, 0.0000,  0.00,  250.00, 'PENDING');


-- 10. PAYMENTS  (full, partial, multiple methods)

INSERT INTO Payment (invoice_id, amount, payment_method, reference_no) VALUES
-- Hollywood invoices
(1,  245.00, 'CARD',      'TXN-H001'),   -- Tom:     full card
(2,  100.00, 'INSURANCE', 'CLM-H002'),   -- Denzel:  partial insurance
(2,  131.13, 'CARD',      'TXN-H002B'),  -- Denzel:  remainder card
(3,  310.00, 'CARD',      'TXN-H003'),   -- Brad:    full card
(4,  215.00, 'INSURANCE', 'CLM-H004'),   -- Will:    full insurance
(5,  150.00, 'INSURANCE', 'CLM-H005'),   -- RDJ:     partial insurance
(5,  161.75, 'CARD',      'TXN-H005B'),  -- RDJ:     remainder card
(6,  100.00, 'CASH',      NULL),         -- Chris:   partial cash
(7,  250.00, 'CARD',      'TXN-H007'),   -- Ryan:    full card
(8,  300.00, 'INSURANCE', 'CLM-H008'),   -- Leo:     large partial insurance
-- Beverly Hills invoices
(9,  172.00, 'INSURANCE', 'CLM-B001'),   -- Meryl:   full insurance
(10,  60.00, 'CASH',      NULL),         -- Jennifer:partial cash
(11, 180.00, 'CARD',      'TXN-B003'),   -- Scarlett:full card
(12, 125.00, 'INSURANCE', 'CLM-B004'),   -- Angelina:partial insurance
(12, 125.00, 'CARD',      'TXN-B004B'),  -- Angelina:remainder card
(13, 268.75, 'INSURANCE', 'CLM-B005'),   -- Viola:   full insurance
(14, 100.00, 'INSURANCE', 'CLM-B006'),   -- Natalie: partial insurance
(14, 120.38, 'CARD',      'TXN-B006B'),  -- Natalie: remainder card
-- Santa Monica invoices
(15, 220.38, 'CARD',      'TXN-S001'),   -- Cate:    full card
(16, 300.00, 'INSURANCE', 'CLM-S002'),   -- Leo:     partial insurance
(17, 100.00, 'ONLINE',    'TXN-S003'),   -- Angelina:full online
(18, 231.13, 'CARD',      'TXN-S004'),   -- Natalie: full card
-- Virtual invoices
(19, 200.00, 'ONLINE',    'TXN-V001'),   -- Meryl:   full online
(20, 160.00, 'ONLINE',    'TXN-V002'),   -- Brad:    full online
(21, 180.00, 'CARD',      'TXN-V003'),   -- Cate:    full card
(22, 100.00, 'ONLINE',    'TXN-V004'),   -- RDJ:     full online
(23, 190.00, 'ONLINE',    'TXN-V005'),   -- Chris:   full online
(24, 180.00, 'ONLINE',    'TXN-V006'),   -- Denzel:  full online
(25,  80.00, 'ONLINE',    'TXN-V007'),   -- Leo:     partial online
(26, 100.00, 'ONLINE',    'TXN-V008'),   -- Tom:     full online
(27, 250.00, 'INSURANCE', 'CLM-V009');   -- Viola:   full insurance


-- 11. INSURANCE CLAIMS

INSERT INTO InsuranceClaim (invoice_id, patient_id, insurance_provider, policy_number, amount_claimed, amount_approved, status) VALUES
(2,  3,  'Aetna',     'AE-100003', 215.00, 100.00, 'PARTIAL'),
(4,  9,  'BlueCross', 'BC-100009', 200.00, 215.00, 'APPROVED'),
(5,  11, 'Cigna',     'CG-100011', 320.00, 150.00, 'PARTIAL'),
(8,  7,  'United',    'UH-100007', 650.00, 300.00, 'PARTIAL'),
(9,  2,  'BlueCross', 'BC-100002', 180.00, 172.00, 'APPROVED'),
(12, 10, 'Aetna',     'AE-100010', 250.00, 125.00, 'PARTIAL'),
(13, 14, 'United',    'UH-100014', 275.00, 268.75, 'APPROVED'),
(14, 12, 'Cigna',     'CG-100012', 205.00, 100.00, 'PARTIAL'),
(16, 7,  'United',    'UH-100007', 650.00, 300.00, 'PARTIAL'),
(19, 2,  'BlueCross', 'BC-100002', 200.00,   NULL,  'SUBMITTED'),
(27, 14, 'United',    'UH-100014', 250.00, 250.00, 'APPROVED');


-- 12. PRESCRIPTIONS

INSERT INTO Prescription (appointment_id, patient_id, doctor_id, medication_name, dosage, duration_days, notes) VALUES
(1,  1,  1, 'Sumatriptan',   '50mg as needed',           30,  'For acute migraines only'),
(2,  3,  3, 'Atorvastatin',  '20mg once daily',          180, 'Take at bedtime'),
(3,  5,  5, 'Azithromycin',  '250mg once daily',         5,   'Travel prophylaxis'),
(4,  9,  4, 'Lisinopril',    '10mg once daily',          180, 'Monitor blood pressure weekly'),
(5,  11, 1, 'Gabapentin',    '300mg three times daily',  30,  'Nerve pain management'),
(6,  13, 2, 'Sertraline',    '50mg once daily',          90,  'Monitor for first 2 weeks'),
(7,  15, 5, 'Oseltamivir',   '75mg twice daily',         5,   'Flu antiviral course'),
(8,  7,  1, 'Topiramate',    '25mg twice daily',         90,  'Migraine prevention'),
(13, 2,  2, 'Escitalopram',  '10mg once daily',          60,  'Anxiety management'),
(14, 4,  4, 'Amoxicillin',   '500mg three times daily',  7,   'Complete full course'),
(15, 6,  2, 'Bupropion',     '150mg once daily',         90,  'Closely monitor mood'),
(16, 10, 5, 'Hepatitis A',   '1 dose administered',      1,   'Vaccine given today'),
(17, 14, 2, 'Fluoxetine',    '20mg once daily',          90,  'Start low and monitor'),
(18, 12, 3, 'Metformin',     '500mg twice daily',        90,  'Take with meals'),
(22, 8,  3, 'Levothyroxine', '50mcg once daily',         180, 'Thyroid support, take on empty stomach'),
(24, 10, 4, 'Vitamin D',     '2000 IU once daily',       90,  'Take with breakfast'),
(32, 11, 4, 'Ibuprofen',     '400mg twice daily',        7,   'Take with food for pain'),
(34, 3,  2, 'Clonazepam',    '0.5mg as needed',          30,  'Anxiety — use sparingly'),
(37, 14, 5, 'Influenza Vax', '1 dose administered',      1,   'Annual flu vaccine given');


-- 13. LAB ORDERS

INSERT INTO LabOrder (appointment_id, patient_id, doctor_id, test_name, status, result_summary, completed_at) VALUES
-- Completed with results
(1,  1,  1, 'Complete Blood Count',       'COMPLETED', 'Normal, slight low iron noted',              '2026-03-02 12:00:00'),
(2,  3,  3, 'Lipid Panel',                'COMPLETED', 'LDL elevated at 148 mg/dL',                  '2026-03-06 11:00:00'),
(4,  9,  4, 'ECG Tracing',                'COMPLETED', 'Normal sinus rhythm throughout',             '2026-03-12 11:30:00'),
(5,  11, 1, 'Nerve Conduction Study',     'COMPLETED', 'Mild peripheral neuropathy detected',        '2026-03-14 13:00:00'),
(6,  13, 2, 'Allergy Panel',              'COMPLETED', 'Positive: dust mites, tree pollen',          '2026-03-18 15:00:00'),
(8,  7,  1, 'Brain MRI',                  'COMPLETED', 'No lesions; mild tension pattern',           '2026-03-24 14:00:00'),
(13, 2,  2, 'Thyroid Function Test',      'COMPLETED', 'TSH slightly elevated at 4.8',               '2026-03-03 10:30:00'),
(15, 6,  2, 'Hormone Panel',              'COMPLETED', 'All values within normal range',             '2026-03-10 12:00:00'),
(17, 14, 2, 'Complete Blood Count',       'COMPLETED', 'Normal; low Vitamin D flagged',              '2026-03-17 14:00:00'),
(18, 12, 3, 'Blood Glucose (Fasting)',    'COMPLETED', 'Borderline high at 108 mg/dL',               '2026-03-19 10:00:00'),
(22, 8,  3, 'Thyroid Function Test',      'COMPLETED', 'Hypothyroidism confirmed',                   '2026-03-04 11:30:00'),
(23, 7,  1, 'Brain MRI - Santa Monica',   'COMPLETED', 'Consistent with previous scan, no change',  '2026-03-09 15:00:00'),
(25, 12, 3, 'Complete Blood Count',       'COMPLETED', 'All values within normal range',             '2026-03-21 10:30:00'),
-- Still in progress
(3,  5,  5, 'Infectious Disease Screen',  'IN_PROGRESS', NULL, NULL),
(14, 4,  4, 'Urinalysis',                 'IN_PROGRESS', NULL, NULL),
(16, 10, 5, 'HIV / Infection Screen',     'IN_PROGRESS', NULL, NULL),
(24, 10, 4, 'Vitamin D Level',            'IN_PROGRESS', NULL, NULL),
-- Ordered (not started)
(30, 5,  3, 'Post-Travel Blood Panel',    'ORDERED', NULL, NULL),
(35, 7,  3, 'Cholesterol Follow-up',      'ORDERED', NULL, NULL);


-- 14. FEEDBACK

INSERT INTO Feedback (appointment_id, patient_id, rating, comments) VALUES
-- Hollywood
(1,  1,  5, 'Dr. White was incredibly sharp. Caught things others missed!'),
(2,  3,  4, 'Dr. Tyson was thorough but slightly rushed. Still great.'),
(3,  5,  3, 'Dr. Gates was fine, felt a bit clinical and detached.'),
(4,  9,  5, 'Dr. Obama is the most caring doctor I have ever met.'),
(5,  11, 5, 'Dr. White is exceptional. Extremely detail-oriented.'),
(6,  13, 4, 'Dr. Winfrey made me feel comfortable right away.'),
(7,  15, 4, 'Dr. Gates was quick, efficient, and very knowledgeable.'),
(8,  7,  5, 'Dr. White spotted the root cause. Worth every penny of the MRI!'),
-- Beverly Hills
(13, 2,  5, 'Dr. Winfrey is a phenomenal listener. I felt truly heard.'),
(14, 4,  5, 'Dr. Obama was warm and extremely professional.'),
(15, 6,  4, 'Very comfortable session with Dr. Winfrey.'),
(16, 10, 4, 'Dr. Gates was straightforward and reassuring.'),
(17, 14, 5, 'Dr. Winfrey changed my life. An incredible session.'),
(18, 12, 4, 'Dr. Tyson explained my results with such clarity.'),
-- Santa Monica
(22, 8,  5, 'Dr. Tyson was outstanding. Diagnosed my thyroid immediately.'),
(23, 7,  5, 'Second visit to Santa Monica — just as great as the first!'),
(24, 10, 4, 'Dr. Obama gave thoughtful and practical advice.'),
(25, 12, 5, 'Dr. Tyson is thorough and incredibly patient.'),
-- Virtual
(29, 2,  5, 'Online visit with Dr. White was seamless — no travel needed!'),
(30, 5,  4, 'Dr. Tyson online was great. Crystal clear connection.'),
(31, 8,  5, 'Dr. Winfrey online felt just as personal as in-person.'),
(32, 11, 4, 'Quick and easy online consult with Dr. Obama.'),
(33, 13, 5, 'Dr. Gates online was fast, efficient, and very informative.'),
(34, 3,  4, 'Telehealth with Dr. Winfrey really helped my anxiety.'),
(35, 7,  5, 'Dr. Tyson reviewed my labs perfectly from a remote session.'),
(36, 1,  5, 'Dr. Obama online was just as warm as an in-person visit.'),
(37, 14, 4, 'Dr. Gates gave solid vaccine guidance via telehealth.');


-- QUICK DEMO: Try to overpay — this will FAIL (business rule 3)

-- Invoice #2 total = 268.75, already paid 100.00, balance = 168.75
-- Uncomment the line below to test — it should raise an error:
-- INSERT INTO Payment (invoice_id, amount, payment_method) VALUES (2, 200.00, 'CARD');




-- View 1: Appointment summary (who, where, when)
CREATE OR REPLACE VIEW vw_AppointmentSummary AS
SELECT
    a.appointment_id,
    CONCAT(p.first_name, ' ', p.last_name)  AS patient_name,
    CONCAT(d.first_name, ' ', d.last_name)  AS doctor_name,
    cl.name                                  AS clinic,
    r.room_number,
    a.mode,
    a.status,
    a.appointment_date,
    a.start_time,
    a.end_time
FROM Appointment a
JOIN Patient p         ON p.patient_id  = a.patient_id
JOIN Doctor d          ON d.doctor_id   = a.doctor_id
JOIN ClinicLocation cl ON cl.location_id = a.location_id
LEFT JOIN Room r       ON r.room_id     = a.room_id;


-- View 2: Invoice balance (how much is still owed)
CREATE OR REPLACE VIEW vw_InvoiceBalance AS
SELECT
    inv.invoice_id,
    inv.appointment_id,
    CONCAT(p.first_name, ' ', p.last_name)          AS patient_name,
    inv.total,
    IFNULL(paid.total_paid, 0)                       AS total_paid,
    inv.total - IFNULL(paid.total_paid, 0)           AS balance_remaining,
    inv.status
FROM Invoice inv
JOIN Patient p ON p.patient_id = inv.patient_id
LEFT JOIN (
    SELECT invoice_id, SUM(amount) AS total_paid
    FROM   Payment
    GROUP  BY invoice_id
) paid ON paid.invoice_id = inv.invoice_id;
