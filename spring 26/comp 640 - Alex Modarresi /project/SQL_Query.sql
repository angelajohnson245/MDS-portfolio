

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


-- ============================================================
-- *** BUSINESS RULE 2 ***
-- Stored Procedure: Calculate invoice total correctly.
-- MySQL uses DELIMITER trick instead of GO.
-- ============================================================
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


-- ============================================================
-- *** BUSINESS RULE 3 ***
-- Trigger: Block a payment if it would exceed the remaining
-- balance on the invoice.  (No accidental overpayment.)

-- ============================================================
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


-- ============================================================
-- Auto-update invoice status AFTER a payment is inserted

-- ============================================================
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


-- ============================================================
-- HELPFUL INDEXES  (Speed up common queries)
-- ============================================================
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



-- SAMPLE DATA  (So you can test immediately)


-- Locations
INSERT INTO ClinicLocation (name, address, city, state, zip_code, phone) VALUES
('Downtown Clinic',  '100 Main St',   'Los Angeles', 'CA', '90001', '310-555-0101'),
('Westside Clinic',  '200 Ocean Ave', 'Santa Monica','CA', '90401', '310-555-0202');

-- Rooms
INSERT INTO Room (location_id, room_number, room_type) VALUES
(1, '101', 'EXAM'), (1, '102', 'EXAM'), (1, 'LAB-A', 'LAB'),
(2, '201', 'EXAM'), (2, '202', 'IMAGING');

-- Doctors
INSERT INTO Doctor (first_name, last_name, specialty, license_number) VALUES
('Alice', 'Chen',   'Family Medicine', 'MD-12345'),
('Bob',   'Patel',  'Cardiology',      'MD-67890'),
('Carol', 'Rivera', 'Dermatology',     'MD-11111');

-- Doctor Availability
INSERT INTO DoctorAvailability (doctor_id, location_id, day_of_week, start_time, end_time) VALUES
(1, 1, 1, '08:00', '17:00'),   -- Dr. Chen at Downtown, Monday
(1, 1, 3, '08:00', '17:00'),   -- Dr. Chen at Downtown, Wednesday
(2, 2, 2, '09:00', '16:00'),   -- Dr. Patel at Westside, Tuesday
(3, 1, 4, '10:00', '15:00');   -- Dr. Rivera at Downtown, Thursday

-- Services
INSERT INTO Service (name, base_price) VALUES
('General Consultation',   75.00),
('Cardiology Consultation',150.00),
('Blood Test - CBC',       45.00),
('X-Ray',                 120.00),
('Dermatology Exam',       90.00);

-- Patients
INSERT INTO Patient (first_name, last_name, date_of_birth, gender, email, phone, insurance_id) VALUES
('John',  'Smith',   '1985-03-15', 'Male',   'john@email.com',  '310-111-2222', 'INS-A001'),
('Maria', 'Garcia',  '1992-07-22', 'Female', 'maria@email.com', '310-333-4444', 'INS-B002'),
('David', 'Lee',     '1978-11-01', 'Male',   'david@email.com', '310-555-6666', NULL);

-- Appointments (in-person and telehealth)
INSERT INTO Appointment (patient_id, doctor_id, location_id, room_id, mode, status, appointment_date, start_time, end_time) VALUES
(1, 1, 1, 1,    'IN_PERSON',  'COMPLETED', '2026-04-10', '09:00', '09:30'),
(2, 2, 2, 4,    'IN_PERSON',  'COMPLETED', '2026-04-10', '10:00', '10:45'),
(3, 1, 1, NULL,  'TELEHEALTH', 'COMPLETED', '2026-04-11', '14:00', '14:20'),
(1, 3, 1, 2,    'IN_PERSON',  'SCHEDULED', '2026-04-15', '11:00', '11:30');

-- Link services to appointments
INSERT INTO AppointmentService (appointment_id, service_id, quantity, unit_price) VALUES
(1, 1, 1, 75.00),    -- John: general consult
(1, 3, 1, 45.00),    -- John: blood test
(2, 2, 1, 150.00),   -- Maria: cardio consult
(2, 4, 1, 120.00),   -- Maria: x-ray
(3, 1, 1, 75.00);    -- David: telehealth consult

-- Invoices
INSERT INTO Invoice (appointment_id, patient_id, subtotal, discount, tax_rate, tax_amount, total, status) VALUES
(1, 1, 120.00,  0.00, 0.0000, 0.00, 120.00, 'PENDING'),
(2, 2, 270.00, 20.00, 0.0750, 18.75, 268.75, 'PENDING'),
(3, 3,  75.00,  0.00, 0.0000,  0.00,  75.00, 'PENDING');

-- Payments (this fires the BEFORE INSERT trigger to check balance,
--           then the AFTER INSERT trigger to update invoice status)
INSERT INTO Payment (invoice_id, amount, payment_method, reference_no) VALUES
(1, 120.00, 'CARD',      'TXN-0001');

INSERT INTO Payment (invoice_id, amount, payment_method, reference_no) VALUES
(2, 100.00, 'INSURANCE', 'CLM-5001');

-- Insurance Claim
INSERT INTO InsuranceClaim (invoice_id, patient_id, insurance_provider, policy_number, amount_claimed, status) VALUES
(2, 2, 'BlueCross', 'BC-998877', 270.00, 'SUBMITTED');

-- Prescriptions
INSERT INTO Prescription (appointment_id, patient_id, doctor_id, medication_name, dosage, duration_days) VALUES
(1, 1, 1, 'Amoxicillin', '500mg three times daily', 10),
(2, 2, 2, 'Lisinopril',  '10mg once daily',         30);

-- Lab Orders
INSERT INTO LabOrder (appointment_id, patient_id, doctor_id, test_name, status) VALUES
(1, 1, 1, 'Complete Blood Count',   'COMPLETED'),
(2, 2, 2, 'Lipid Panel',            'IN_PROGRESS');

-- Feedback
INSERT INTO Feedback (appointment_id, patient_id, rating, comments) VALUES
(1, 1, 5, 'Dr. Chen was great! Very thorough.'),
(3, 3, 4, 'Telehealth was convenient, but audio lagged a bit.');


-- ============================================================
-- QUICK DEMO: Try to overpay — this will FAIL (business rule 3)
-- ============================================================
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
