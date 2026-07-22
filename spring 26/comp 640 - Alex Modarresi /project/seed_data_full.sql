



USE ClinicDB;


-- 1. LOCATIONS
--    1 = Hollywood Clinic
--    2 = Beverly Hills Clinic
--    3 = Santa Monica Clinic
--    4 = Online Virtual Clinic

INSERT INTO ClinicLocation (name, address, city, state, zip_code, phone) VALUES
('Hollywood Clinic',      '100 Sunset Blvd',   'Los Angeles',   'CA', '90028', '323-555-0101'),
('Beverly Hills Clinic',  '200 Rodeo Drive',    'Beverly Hills', 'CA', '90210', '310-555-0202'),
('Santa Monica Clinic',   '300 Ocean Avenue',   'Santa Monica',  'CA', '90401', '310-555-0303'),
('Online Virtual Clinic', '000 Telehealth Ave', 'Los Angeles',   'CA', '00000', '800-555-0000');


-- 2. ROOMS  (physical clinics only — virtual has none)


-- Hollywood  (room_id 1-5)
INSERT INTO Room (location_id, room_number, room_type) VALUES
(1, '101',   'EXAM'),
(1, '102',   'EXAM'),
(1, '103',   'EXAM'),
(1, 'LAB-A', 'LAB'),
(1, 'IMG-A', 'IMAGING');

-- Beverly Hills  (room_id 6-10)
INSERT INTO Room (location_id, room_number, room_type) VALUES
(2, '201',   'EXAM'),
(2, '202',   'EXAM'),
(2, '203',   'EXAM'),
(2, 'LAB-B', 'LAB'),
(2, 'IMG-B', 'IMAGING');

-- Santa Monica  (room_id 11-15)
INSERT INTO Room (location_id, room_number, room_type) VALUES
(3, '301',   'EXAM'),
(3, '302',   'EXAM'),
(3, '303',   'EXAM'),
(3, 'LAB-C', 'LAB'),
(3, 'IMG-C', 'IMAGING');


-- 3. DOCTORS
--    1 = Snow  White    (Neurology)
--    2 = Oprah Winfrey  (Psychiatry)
--    3 = Neil  Tyson    (Internal Medicine)
--    4 = Michelle Obama (Family Medicine)
--    5 = Bill  Gates    (Infectious Disease)

INSERT INTO Doctor (first_name, last_name, specialty, email, phone, license_number) VALUES
('Snow',     'White',   'Neurology',          'snow.white@clinic.com',    '310-900-0001', 'MD-SW001'),
('Oprah',    'Winfrey', 'Psychiatry',          'oprah.w@clinic.com',       '310-900-0002', 'MD-OW002'),
('Neil',     'Tyson',   'Internal Medicine',   'neil.tyson@clinic.com',    '310-900-0003', 'MD-NT003'),
('Michelle', 'Obama',   'Family Medicine',     'michelle.o@clinic.com',    '310-900-0004', 'MD-MO004'),
('Bill',     'Gates',   'Infectious Disease',  'bill.gates@clinic.com',    '310-900-0005', 'MD-BG005');


-- 4. DOCTOR AVAILABILITY
--    Each doctor covers all 4 locations

INSERT INTO DoctorAvailability (doctor_id, location_id, day_of_week, start_time, end_time) VALUES
-- Snow White (Neurology)  doctor_id=1
(1, 1, 1, '08:00', '16:00'),   -- Hollywood,      Monday
(1, 2, 3, '08:00', '16:00'),   -- Beverly Hills,  Wednesday
(1, 3, 5, '08:00', '14:00'),   -- Santa Monica,   Friday
(1, 4, 2, '06:00', '22:00'),   -- Virtual,        Tuesday

-- Oprah Winfrey (Psychiatry)  doctor_id=2
(2, 2, 1, '09:00', '17:00'),   -- Beverly Hills,  Monday
(2, 1, 3, '09:00', '17:00'),   -- Hollywood,      Wednesday
(2, 3, 5, '09:00', '15:00'),   -- Santa Monica,   Friday
(2, 4, 4, '06:00', '22:00'),   -- Virtual,        Thursday

-- Neil Tyson (Internal Medicine)  doctor_id=3
(3, 3, 2, '08:00', '15:00'),   -- Santa Monica,   Tuesday
(3, 1, 4, '08:00', '15:00'),   -- Hollywood,      Thursday
(3, 2, 5, '09:00', '14:00'),   -- Beverly Hills,  Friday
(3, 4, 1, '06:00', '22:00'),   -- Virtual,        Monday

-- Michelle Obama (Family Medicine)  doctor_id=4
(4, 2, 2, '10:00', '18:00'),   -- Beverly Hills,  Tuesday
(4, 3, 3, '10:00', '18:00'),   -- Santa Monica,   Wednesday
(4, 1, 5, '10:00', '16:00'),   -- Hollywood,      Friday
(4, 4, 3, '06:00', '22:00'),   -- Virtual,        Wednesday

-- Bill Gates (Infectious Disease)  doctor_id=5
(5, 1, 2, '07:00', '14:00'),   -- Hollywood,      Tuesday
(5, 3, 4, '07:00', '14:00'),   -- Santa Monica,   Thursday
(5, 2, 1, '07:00', '13:00'),   -- Beverly Hills,  Monday
(5, 4, 5, '06:00', '22:00');   -- Virtual,        Friday


-- 5. SERVICES

INSERT INTO Service (name, base_price) VALUES
('General Consultation',        75.00),   --  1
('Neurology Consultation',     200.00),   --  2
('Psychiatry Session',         180.00),   --  3
('Internal Medicine Consult',  160.00),   --  4
('Family Medicine Consult',    100.00),   --  5
('Infectious Disease Consult', 190.00),   --  6
('Blood Test - CBC',            45.00),   --  7
('Lipid Panel',                 55.00),   --  8
('X-Ray',                      120.00),   --  9
('MRI Scan',                   450.00),   -- 10
('ECG / Heart Tracing',        100.00),   -- 11
('Urine Test',                  35.00),   -- 12
('Allergy Skin Test',           95.00),   -- 13
('Vaccination',                 60.00),   -- 14
('Dermatology Exam',            90.00);   -- 15


-- 6. PATIENTS  (15 famous actors & actresses)
--    patient_id 1-15

INSERT INTO Patient (first_name, last_name, date_of_birth, gender, email, phone, insurance_id) VALUES
('Tom',      'Hanks',      '1956-07-09', 'Male',   'tom.hanks@email.com',      '310-101-0001', 'INS-001'),  --  1
('Meryl',    'Streep',     '1949-06-22', 'Female', 'meryl.streep@email.com',   '310-101-0002', 'INS-002'),  --  2
('Denzel',   'Washington', '1954-12-28', 'Male',   'denzel.w@email.com',       '310-101-0003', 'INS-003'),  --  3
('Jennifer', 'Lawrence',   '1990-08-15', 'Female', 'jen.lawrence@email.com',   '310-101-0004', 'INS-004'),  --  4
('Brad',     'Pitt',       '1963-12-18', 'Male',   'brad.pitt@email.com',      '310-101-0005', NULL),       --  5
('Scarlett', 'Johansson',  '1984-11-22', 'Female', 'scarlett.j@email.com',     '310-101-0006', 'INS-006'),  --  6
('Leonardo', 'DiCaprio',   '1974-11-11', 'Male',   'leo.dicaprio@email.com',   '310-101-0007', 'INS-007'),  --  7
('Cate',     'Blanchett',  '1969-05-14', 'Female', 'cate.blanchett@email.com', '310-101-0008', 'INS-008'),  --  8
('Will',     'Smith',      '1968-09-25', 'Male',   'will.smith@email.com',     '310-101-0009', NULL),       --  9
('Angelina', 'Jolie',      '1975-06-04', 'Female', 'angelina.jolie@email.com', '310-101-0010', 'INS-010'),  -- 10
('Robert',   'Downey',     '1965-04-04', 'Male',   'rdj@email.com',            '310-101-0011', 'INS-011'),  -- 11
('Natalie',  'Portman',    '1981-06-09', 'Female', 'natalie.p@email.com',      '310-101-0012', 'INS-012'),  -- 12
('Chris',    'Evans',      '1981-06-13', 'Male',   'chris.evans@email.com',    '310-101-0013', 'INS-013'),  -- 13
('Viola',    'Davis',      '1965-08-11', 'Female', 'viola.davis@email.com',    '310-101-0014', 'INS-014'),  -- 14
('Ryan',     'Reynolds',   '1976-10-23', 'Male',   'ryan.r@email.com',         '310-101-0015', NULL);       -- 15


-- 7. APPOINTMENTS  (appointment_id 1-99)
--    TELEHEALTH always has room_id = NULL  (Business Rule 1)
--    No doctor is double-booked on same date+time

INSERT INTO Appointment
    (patient_id, doctor_id, location_id, room_id, mode, status,
     appointment_date, start_time, end_time, notes)
VALUES

-- ═══════════════════════════════════════════════════════════
-- MARCH 2026  (appt 1-41)
-- ═══════════════════════════════════════════════════════════

-- ── Hollywood ───────────────────────────────────────────────
( 1,  1, 1,  1, 'IN_PERSON',  'COMPLETED', '2026-03-02', '08:00', '08:30', 'Chronic headache evaluation'),         --  1 Tom      → Snow
( 3,  3, 1,  2, 'IN_PERSON',  'COMPLETED', '2026-03-06', '08:00', '08:30', 'Annual physical'),                     --  2 Denzel   → Neil
( 5,  5, 1,  3, 'IN_PERSON',  'COMPLETED', '2026-03-11', '07:00', '07:30', 'Travel vaccine consultation'),         --  3 Brad     → Bill
( 9,  4, 1,  1, 'IN_PERSON',  'COMPLETED', '2026-03-12', '10:00', '10:30', 'Routine wellness check'),              --  4 Will     → Michelle
(11,  1, 1,  2, 'IN_PERSON',  'COMPLETED', '2026-03-14', '08:00', '08:45', 'Neurological screening'),              --  5 RDJ      → Snow
(13,  2, 1,  3, 'IN_PERSON',  'COMPLETED', '2026-03-18', '09:00', '09:45', 'Stress and burnout assessment'),       --  6 Chris    → Oprah
(15,  5, 1,  1, 'IN_PERSON',  'COMPLETED', '2026-03-20', '07:00', '07:30', 'Flu vaccine and checkup'),             --  7 Ryan     → Bill
( 7,  1, 1,  2, 'IN_PERSON',  'COMPLETED', '2026-03-24', '08:30', '09:00', 'Migraine follow-up + MRI review'),    --  8 Leo      → Snow
( 5,  3, 1,  3, 'IN_PERSON',  'NO_SHOW',   '2026-03-27', '08:00', '08:30', NULL),                                  --  9 Brad     NO-SHOW
( 9,  1, 1,  1, 'IN_PERSON',  'NO_SHOW',   '2026-03-28', '09:00', '09:30', NULL),                                  -- 10 Will     NO-SHOW
( 1,  3, 1,  2, 'IN_PERSON',  'SCHEDULED', '2026-05-05', '08:00', '08:30', 'Follow-up blood work'),                -- 11 Tom      SCHEDULED
(11,  4, 1,  3, 'IN_PERSON',  'SCHEDULED', '2026-05-09', '10:00', '10:30', 'Post-treatment wellness'),             -- 12 RDJ      SCHEDULED

-- ── Beverly Hills ────────────────────────────────────────────
( 2,  2, 2,  6, 'IN_PERSON',  'COMPLETED', '2026-03-03', '09:00', '09:45', 'Anxiety and mood review'),             -- 13 Meryl    → Oprah
( 4,  4, 2,  7, 'IN_PERSON',  'COMPLETED', '2026-03-05', '10:00', '10:30', 'Flu symptoms treatment'),              -- 14 Jennifer → Michelle
( 6,  2, 2,  6, 'IN_PERSON',  'COMPLETED', '2026-03-10', '09:00', '09:30', 'Depression screening'),                -- 15 Scarlett → Oprah
(10,  5, 2,  7, 'IN_PERSON',  'COMPLETED', '2026-03-13', '07:30', '08:00', 'Vaccination booster'),                 -- 16 Angelina → Bill
(14,  2, 2,  8, 'IN_PERSON',  'COMPLETED', '2026-03-17', '09:00', '09:50', 'Therapy intake session'),              -- 17 Viola    → Oprah
(12,  3, 2,  6, 'IN_PERSON',  'COMPLETED', '2026-03-19', '09:00', '09:30', 'Blood panel review'),                  -- 18 Natalie  → Neil
( 6,  4, 2, NULL,'TELEHEALTH', 'CANCELLED', '2026-03-25', '10:00', '10:20', 'Patient cancelled last minute'),      -- 19 Scarlett CANCELLED
( 2,  1, 2,  7, 'IN_PERSON',  'SCHEDULED', '2026-05-06', '08:00', '08:20', 'Neuro consult follow-up'),             -- 20 Meryl    SCHEDULED
( 4,  2, 2,  6, 'IN_PERSON',  'SCHEDULED', '2026-05-12', '10:00', '10:30', 'Monthly wellness visit'),              -- 21 Jennifer SCHEDULED

-- ── Santa Monica ─────────────────────────────────────────────
( 8,  3, 3, 11, 'IN_PERSON',  'COMPLETED', '2026-03-04', '09:00', '09:30', 'Thyroid and general health check'),   -- 22 Cate     → Neil
( 7,  1, 3, 12, 'IN_PERSON',  'COMPLETED', '2026-03-09', '08:30', '09:15', 'MRI follow-up evaluation'),           -- 23 Leo      → Snow
(10,  4, 3, 11, 'IN_PERSON',  'COMPLETED', '2026-03-16', '10:30', '11:00', 'Family medicine consult'),             -- 24 Angelina → Michelle
(12,  3, 3, 12, 'IN_PERSON',  'COMPLETED', '2026-03-21', '09:00', '09:30', 'CBC blood test follow-up'),            -- 25 Natalie  → Neil
(15,  4, 3, 11, 'IN_PERSON',  'NO_SHOW',   '2026-03-26', '10:00', '10:30', NULL),                                  -- 26 Ryan     NO-SHOW
( 8,  2, 3, 12, 'IN_PERSON',  'SCHEDULED', '2026-05-07', '09:30', '10:00', 'Ongoing therapy sessions'),            -- 27 Cate     SCHEDULED
(13,  5, 3, 13, 'IN_PERSON',  'SCHEDULED', '2026-05-08', '07:00', '07:30', 'Infectious disease follow-up'),        -- 28 Chris    SCHEDULED

-- ── Online Virtual ───────────────────────────────────────────
( 2,  1, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-01', '08:00', '08:20', 'Neuro follow-up via telehealth'),     -- 29 Meryl    → Snow
( 5,  3, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-07', '09:00', '09:20', 'Post-travel checkup online'),         -- 30 Brad     → Neil
( 8,  2, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-07', '10:00', '10:30', 'Online therapy session'),             -- 31 Cate     → Oprah
(11,  4, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-10', '11:00', '11:20', 'Family medicine online consult'),     -- 32 RDJ      → Michelle
(13,  5, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-11', '07:00', '07:20', 'Infectious disease online'),          -- 33 Chris    → Bill
( 3,  2, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-14', '09:00', '09:30', 'Mental wellness online'),             -- 34 Denzel   → Oprah
( 7,  3, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-15', '08:00', '08:20', 'Lab results review online'),          -- 35 Leo      → Neil
( 1,  4, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-16', '10:00', '10:20', 'Quick family medicine check'),        -- 36 Tom      → Michelle
(14,  5, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-17', '07:00', '07:20', 'Vaccination advice online'),          -- 37 Viola    → Bill
( 6,  1, 4, NULL,'TELEHEALTH', 'SCHEDULED', '2026-05-13', '08:00', '08:20', 'Online neuro screening'),             -- 38 Scarlett SCHEDULED
( 4,  3, 4, NULL,'TELEHEALTH', 'SCHEDULED', '2026-05-14', '09:00', '09:20', 'Online lab results review'),          -- 39 Jennifer SCHEDULED
(14,  3, 4, NULL,'TELEHEALTH', 'CANCELLED', '2026-04-18', '10:00', '10:20', 'Patient cancelled'),                  -- 40 Viola    CANCELLED
(15,  2, 4, NULL,'TELEHEALTH', 'NO_SHOW',   '2026-04-19', '11:00', '11:20', NULL),                                 -- 41 Ryan     NO-SHOW

-- ═══════════════════════════════════════════════════════════
-- JANUARY 2026  (appt 42-57)
-- ═══════════════════════════════════════════════════════════

-- ── Hollywood ───────────────────────────────────────────────
( 1,  1, 1,  1, 'IN_PERSON',  'COMPLETED', '2026-01-05', '08:00', '08:30', 'Neuro routine checkup'),               -- 42 Tom      → Snow
(11,  1, 1,  2, 'IN_PERSON',  'COMPLETED', '2026-01-05', '09:00', '09:30', 'Neuropathy follow-up'),                -- 43 RDJ      → Snow
( 5,  5, 1,  3, 'IN_PERSON',  'COMPLETED', '2026-01-06', '07:00', '07:30', 'Infection screening'),                 -- 44 Brad     → Bill
( 9,  4, 1,  1, 'IN_PERSON',  'COMPLETED', '2026-01-08', '10:00', '10:30', 'Family checkup'),                      -- 45 Will     → Michelle
(13,  2, 1,  2, 'IN_PERSON',  'NO_SHOW',   '2026-01-09', '09:00', '09:30', NULL),                                  -- 46 Chris    NO-SHOW

-- ── Beverly Hills ────────────────────────────────────────────
( 2,  2, 2,  6, 'IN_PERSON',  'COMPLETED', '2026-01-06', '09:00', '09:45', 'Monthly therapy'),                     -- 47 Meryl    → Oprah
( 4,  4, 2,  7, 'IN_PERSON',  'COMPLETED', '2026-01-07', '10:00', '10:30', 'Family medicine consult'),             -- 48 Jennifer → Michelle
(14,  2, 2,  8, 'IN_PERSON',  'COMPLETED', '2026-01-08', '14:00', '14:50', 'Therapy intake'),                      -- 49 Viola    → Oprah
(10,  5, 2,  6, 'IN_PERSON',  'NO_SHOW',   '2026-01-09', '07:00', '07:30', NULL),                                  -- 50 Angelina NO-SHOW

-- ── Santa Monica ─────────────────────────────────────────────
( 7,  1, 3, 11, 'IN_PERSON',  'COMPLETED', '2026-01-13', '08:30', '09:00', 'Migraine evaluation'),                 -- 51 Leo      → Snow
( 8,  3, 3, 12, 'IN_PERSON',  'COMPLETED', '2026-01-14', '09:00', '09:30', 'Internal medicine check'),             -- 52 Cate     → Neil
(15,  4, 3, 13, 'IN_PERSON',  'COMPLETED', '2026-01-15', '10:00', '10:30', 'General wellness'),                    -- 53 Ryan     → Michelle
( 3,  5, 3, 11, 'IN_PERSON',  'NO_SHOW',   '2026-01-16', '07:00', '07:30', NULL),                                  -- 54 Denzel   NO-SHOW

-- ── Online Virtual ───────────────────────────────────────────
(12,  3, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-01-19', '09:00', '09:20', 'Online internal medicine'),            -- 55 Natalie  → Neil
( 6,  2, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-01-20', '11:00', '11:20', 'Online therapy'),                     -- 56 Scarlett → Oprah
( 1,  4, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-01-21', '10:00', '10:20', 'Online family medicine'),              -- 57 Tom      → Michelle

-- ═══════════════════════════════════════════════════════════
-- FEBRUARY 2026  (appt 58-72)
-- ═══════════════════════════════════════════════════════════

-- ── Hollywood ───────────────────────────────────────────────
( 7,  1, 1,  1, 'IN_PERSON',  'COMPLETED', '2026-02-02', '08:30', '09:00', 'Neuro follow-up'),                     -- 58 Leo      → Snow
(11,  3, 1,  2, 'IN_PERSON',  'COMPLETED', '2026-02-04', '08:00', '08:30', 'Internal medicine'),                   -- 59 RDJ      → Neil
(13,  5, 1,  3, 'IN_PERSON',  'COMPLETED', '2026-02-05', '07:00', '07:30', 'Travel vaccine'),                      -- 60 Chris    → Bill
(15,  2, 1,  1, 'IN_PERSON',  'NO_SHOW',   '2026-02-06', '09:00', '09:30', NULL),                                  -- 61 Ryan     NO-SHOW

-- ── Beverly Hills ────────────────────────────────────────────
( 2,  2, 2,  6, 'IN_PERSON',  'COMPLETED', '2026-02-03', '09:00', '09:45', 'Bi-monthly therapy'),                  -- 62 Meryl    → Oprah
( 4,  4, 2,  7, 'IN_PERSON',  'COMPLETED', '2026-02-04', '10:00', '10:30', 'Wellness check'),                      -- 63 Jennifer → Michelle
( 6,  5, 2,  8, 'IN_PERSON',  'COMPLETED', '2026-02-05', '07:30', '08:00', 'Infectious disease check'),            -- 64 Scarlett → Bill
( 3,  2, 2,  6, 'IN_PERSON',  'NO_SHOW',   '2026-02-09', '14:00', '14:30', NULL),                                  -- 65 Denzel   NO-SHOW

-- ── Santa Monica ─────────────────────────────────────────────
( 1,  3, 3, 11, 'IN_PERSON',  'COMPLETED', '2026-02-10', '08:00', '08:30', 'Internal medicine visit'),             -- 66 Tom      → Neil
(10,  5, 3, 12, 'IN_PERSON',  'COMPLETED', '2026-02-12', '07:00', '07:30', 'Vaccine booster'),                     -- 67 Angelina → Bill
( 8,  4, 3, 13, 'IN_PERSON',  'COMPLETED', '2026-02-13', '10:00', '10:30', 'Family medicine'),                     -- 68 Cate     → Michelle
( 9,  3, 3, 11, 'IN_PERSON',  'CANCELLED', '2026-02-16', '13:00', '13:30', 'Patient request'),                     -- 69 Will     CANCELLED

-- ── Online Virtual ───────────────────────────────────────────
( 7,  2, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-02-17', '11:00', '11:20', 'Online psychiatry'),                  -- 70 Leo      → Oprah
( 5,  4, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-02-18', '10:00', '10:20', 'Online family medicine'),              -- 71 Brad     → Michelle
(14,  1, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-02-19', '08:00', '08:20', 'Online neuro check'),                  -- 72 Viola    → Snow

-- ═══════════════════════════════════════════════════════════
-- MARCH 2026 additional  (appt 73-82)
-- ═══════════════════════════════════════════════════════════

-- ── Hollywood ───────────────────────────────────────────────
( 7,  2, 1,  3, 'IN_PERSON',  'COMPLETED', '2026-03-03', '09:00', '09:45', 'Stress management'),                   -- 73 Leo      → Oprah
( 4,  1, 1,  1, 'IN_PERSON',  'COMPLETED', '2026-03-04', '08:00', '08:20', 'Neuro screening'),                     -- 74 Jennifer → Snow
(15,  3, 1,  2, 'IN_PERSON',  'NO_SHOW',   '2026-03-05', '08:00', '08:30', NULL),                                  -- 75 Ryan     NO-SHOW

-- ── Beverly Hills ────────────────────────────────────────────
( 1,  5, 2,  7, 'IN_PERSON',  'COMPLETED', '2026-03-02', '07:30', '08:00', 'Vaccine consult'),                     -- 76 Tom      → Bill
(12,  2, 2,  8, 'IN_PERSON',  'COMPLETED', '2026-03-09', '09:00', '09:30', 'Psychiatry session'),                  -- 77 Natalie  → Oprah
( 9,  1, 2,  6, 'IN_PERSON',  'NO_SHOW',   '2026-03-23', '08:00', '08:30', NULL),                                  -- 78 Will     NO-SHOW

-- ── Santa Monica ─────────────────────────────────────────────
(11,  5, 3, 12, 'IN_PERSON',  'COMPLETED', '2026-03-12', '07:00', '07:30', 'Post-treatment check'),                -- 79 RDJ      → Bill
( 6,  3, 3, 13, 'IN_PERSON',  'COMPLETED', '2026-03-19', '09:00', '09:30', 'Internal medicine'),                   -- 80 Scarlett → Neil

-- ── Online Virtual ───────────────────────────────────────────
( 3,  1, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-03-11', '08:00', '08:20', 'Online neuro'),                        -- 81 Denzel   → Snow
(10,  3, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-03-18', '09:00', '09:20', 'Online internal med'),                 -- 82 Angelina → Neil

-- ═══════════════════════════════════════════════════════════
-- APRIL 2026 additional  (appt 83-99)
-- ═══════════════════════════════════════════════════════════

-- ── Hollywood ───────────────────────────────────────────────
( 1,  1, 1,  1, 'IN_PERSON',  'COMPLETED', '2026-04-06', '08:00', '08:30', 'Monthly neuro checkup'),               -- 83 Tom      → Snow
( 7,  1, 1,  2, 'IN_PERSON',  'COMPLETED', '2026-04-06', '09:00', '09:30', 'Migraine management'),                 -- 84 Leo      → Snow
(11,  3, 1,  3, 'IN_PERSON',  'COMPLETED', '2026-04-09', '08:00', '08:30', 'Blood work review'),                   -- 85 RDJ      → Neil
( 2,  2, 1,  1, 'IN_PERSON',  'NO_SHOW',   '2026-04-13', '13:00', '13:30', NULL),                                  -- 86 Meryl    NO-SHOW

-- ── Beverly Hills ────────────────────────────────────────────
( 4,  2, 2,  6, 'IN_PERSON',  'COMPLETED', '2026-04-07', '09:00', '09:45', 'Therapy session'),                     -- 87 Jennifer → Oprah
(12,  4, 2,  7, 'IN_PERSON',  'COMPLETED', '2026-04-08', '10:00', '10:30', 'Family medicine'),                     -- 88 Natalie  → Michelle
(14,  5, 2,  8, 'IN_PERSON',  'COMPLETED', '2026-04-09', '07:00', '07:30', 'Vaccine follow-up'),                   -- 89 Viola    → Bill
( 5,  3, 2,  6, 'IN_PERSON',  'NO_SHOW',   '2026-04-14', '13:00', '13:30', NULL),                                  -- 90 Brad     NO-SHOW

-- ── Santa Monica ─────────────────────────────────────────────
( 8,  1, 3, 11, 'IN_PERSON',  'COMPLETED', '2026-04-07', '08:00', '08:30', 'Neuro evaluation'),                    -- 91 Cate     → Snow
(15,  4, 3, 12, 'IN_PERSON',  'COMPLETED', '2026-04-08', '10:30', '11:00', 'Family medicine'),                     -- 92 Ryan     → Michelle
(13,  2, 3, 13, 'IN_PERSON',  'COMPLETED', '2026-04-09', '09:00', '09:45', 'Therapy session'),                     -- 93 Chris    → Oprah
( 3,  5, 3, 11, 'IN_PERSON',  'NO_SHOW',   '2026-04-22', '07:00', '07:30', NULL),                                  -- 94 Denzel   NO-SHOW

-- ── Online Virtual ───────────────────────────────────────────
( 1,  1, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-22', '14:00', '14:20', 'Online neuro check'),                  -- 95 Tom      → Snow
( 7,  3, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-23', '09:00', '09:20', 'Online internal med'),                 -- 96 Leo      → Neil
( 9,  4, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-24', '10:00', '10:20', 'Online family medicine'),              -- 97 Will     → Michelle
( 6,  1, 4, NULL,'TELEHEALTH', 'COMPLETED', '2026-04-28', '15:00', '15:20', 'Online neuro consult'),                -- 98 Scarlett → Snow
(10,  2, 4, NULL,'TELEHEALTH', 'NO_SHOW',   '2026-04-29', '09:00', '09:20', NULL);                                  -- 99 Angelina NO-SHOW


-- 8. APPOINTMENT SERVICES  (completed visits only)

INSERT INTO AppointmentService (appointment_id, service_id, quantity, unit_price) VALUES
-- March Hollywood
( 1,  2, 1, 200.00), ( 1,  7, 1,  45.00),   -- Tom:     Neuro + CBC
( 2,  4, 1, 160.00), ( 2,  8, 1,  55.00),   -- Denzel:  Internal + Lipid
( 3,  6, 1, 190.00), ( 3, 14, 2,  60.00),   -- Brad:    Infect + 2×Vaccine
( 4,  5, 1, 100.00), ( 4, 11, 1, 100.00),   -- Will:    Family + ECG
( 5,  2, 1, 200.00), ( 5,  9, 1, 120.00),   -- RDJ:     Neuro + X-Ray
( 6,  3, 1, 180.00), ( 6, 13, 1,  95.00),   -- Chris:   Psychiatry + Allergy
( 7,  6, 1, 190.00), ( 7, 14, 1,  60.00),   -- Ryan:    Infect + Vaccine
( 8,  2, 1, 200.00), ( 8, 10, 1, 450.00),   -- Leo:     Neuro + MRI
-- March Beverly Hills
(13,  3, 1, 180.00),                          -- Meryl:   Psychiatry
(14,  5, 1, 100.00), (14, 12, 1,  35.00),   -- Jennifer:Family + Urine
(15,  3, 1, 180.00),                          -- Scarlett:Psychiatry
(16,  6, 1, 190.00), (16, 14, 1,  60.00),   -- Angelina:Infect + Vaccine
(17,  3, 1, 180.00), (17, 13, 1,  95.00),   -- Viola:   Psychiatry + Allergy
(18,  4, 1, 160.00), (18,  7, 1,  45.00),   -- Natalie: Internal + CBC
-- March Santa Monica
(22,  4, 1, 160.00), (22,  7, 1,  45.00),   -- Cate:    Internal + CBC
(23,  2, 1, 200.00), (23, 10, 1, 450.00),   -- Leo:     Neuro + MRI
(24,  5, 1, 100.00),                          -- Angelina:Family
(25,  4, 1, 160.00), (25,  8, 1,  55.00),   -- Natalie: Internal + Lipid
-- March Virtual (completed)
(29,  2, 1, 200.00),                          -- Meryl:   Neuro
(30,  4, 1, 160.00),                          -- Brad:    Internal
(31,  3, 1, 180.00),                          -- Cate:    Psychiatry
(32,  5, 1, 100.00),                          -- RDJ:     Family
(33,  6, 1, 190.00),                          -- Chris:   Infect
(34,  3, 1, 180.00),                          -- Denzel:  Psychiatry
(35,  4, 1, 160.00),                          -- Leo:     Internal
(36,  5, 1, 100.00),                          -- Tom:     Family
(37,  6, 1, 190.00), (37, 14, 1,  60.00),   -- Viola:   Infect + Vaccine
-- January Hollywood
(42,  2, 1, 200.00), (42,  7, 1,  45.00),   -- Tom:     Neuro + CBC
(43,  2, 1, 200.00),                          -- RDJ:     Neuro
(44,  6, 1, 190.00), (44, 14, 1,  60.00),   -- Brad:    Infect + Vaccine
(45,  5, 1, 100.00), (45, 11, 1, 100.00),   -- Will:    Family + ECG
-- January Beverly Hills
(47,  3, 1, 180.00),                          -- Meryl:   Psychiatry
(48,  5, 1, 100.00), (48, 12, 1,  35.00),   -- Jennifer:Family + Urine
(49,  3, 1, 180.00),                          -- Viola:   Psychiatry
-- January Santa Monica
(51,  2, 1, 200.00), (51,  7, 1,  45.00),   -- Leo:     Neuro + CBC
(52,  4, 1, 160.00), (52,  8, 1,  55.00),   -- Cate:    Internal + Lipid
(53,  5, 1, 100.00),                          -- Ryan:    Family
-- January Virtual
(55,  4, 1, 160.00),                          -- Natalie: Internal
(56,  3, 1, 180.00),                          -- Scarlett:Psychiatry
(57,  5, 1, 100.00),                          -- Tom:     Family
-- February Hollywood
(58,  2, 1, 200.00), (58, 10, 1, 450.00),   -- Leo:     Neuro + MRI
(59,  4, 1, 160.00), (59,  7, 1,  45.00),   -- RDJ:     Internal + CBC
(60,  6, 1, 190.00), (60, 14, 2,  60.00),   -- Chris:   Infect + 2×Vaccine
-- February Beverly Hills
(62,  3, 1, 180.00),                          -- Meryl:   Psychiatry
(63,  5, 1, 100.00),                          -- Jennifer:Family
(64,  6, 1, 190.00),                          -- Scarlett:Infect
-- February Santa Monica
(66,  4, 1, 160.00), (66,  8, 1,  55.00),   -- Tom:     Internal + Lipid
(67,  6, 1, 190.00), (67, 14, 1,  60.00),   -- Angelina:Infect + Vaccine
(68,  5, 1, 100.00),                          -- Cate:    Family
-- February Virtual
(70,  3, 1, 180.00),                          -- Leo:     Psychiatry
(71,  5, 1, 100.00),                          -- Brad:    Family
(72,  2, 1, 200.00),                          -- Viola:   Neuro
-- March additional Hollywood
(73,  3, 1, 180.00), (73, 13, 1,  95.00),   -- Leo:     Psychiatry + Allergy
(74,  2, 1, 200.00),                          -- Jennifer:Neuro
-- March additional Beverly Hills
(76,  6, 1, 190.00), (76, 14, 1,  60.00),   -- Tom:     Infect + Vaccine
(77,  3, 1, 180.00),                          -- Natalie: Psychiatry
-- March additional Santa Monica
(79,  6, 1, 190.00),                          -- RDJ:     Infect
(80,  4, 1, 160.00), (80,  9, 1, 120.00),   -- Scarlett:Internal + X-Ray
-- March additional Virtual
(81,  2, 1, 200.00),                          -- Denzel:  Neuro
(82,  4, 1, 160.00),                          -- Angelina:Internal
-- April Hollywood
(83,  2, 1, 200.00), (83,  7, 1,  45.00),   -- Tom:     Neuro + CBC
(84,  2, 1, 200.00), (84, 10, 1, 450.00),   -- Leo:     Neuro + MRI
(85,  4, 1, 160.00),                          -- RDJ:     Internal
-- April Beverly Hills
(87,  3, 1, 180.00),                          -- Jennifer:Psychiatry
(88,  5, 1, 100.00), (88, 12, 1,  35.00),   -- Natalie: Family + Urine
(89,  6, 1, 190.00), (89, 14, 1,  60.00),   -- Viola:   Infect + Vaccine
-- April Santa Monica
(91,  2, 1, 200.00),                          -- Cate:    Neuro
(92,  5, 1, 100.00),                          -- Ryan:    Family
(93,  3, 1, 180.00),                          -- Chris:   Psychiatry
-- April Virtual
(95,  2, 1, 200.00),                          -- Tom:     Neuro
(96,  4, 1, 160.00),                          -- Leo:     Internal
(97,  5, 1, 100.00),                          -- Will:    Family
(98,  2, 1, 200.00);                          -- Scarlett:Neuro


-- 9. INVOICES
--    Business Rule 2: total = subtotal - discount + tax_amount

INSERT INTO Invoice
    (appointment_id, patient_id, subtotal, discount, tax_rate, tax_amount, total, status)
VALUES
-- March (inv 1-18)
( 1,  1, 245.00,  0.00, 0.0000,  0.00, 245.00, 'PENDING'),   --  1 Tom    Mar Hollywood
( 2,  3, 215.00,  0.00, 0.0750, 16.13, 231.13, 'PENDING'),   --  2 Denzel
( 3,  5, 310.00,  0.00, 0.0000,  0.00, 310.00, 'PENDING'),   --  3 Brad
( 4,  9, 200.00,  0.00, 0.0750, 15.00, 215.00, 'PENDING'),   --  4 Will
( 5, 11, 320.00, 30.00, 0.0750, 21.75, 311.75, 'PENDING'),   --  5 RDJ
( 6, 13, 275.00,  0.00, 0.0750, 20.63, 295.63, 'PENDING'),   --  6 Chris
( 7, 15, 250.00,  0.00, 0.0000,  0.00, 250.00, 'PENDING'),   --  7 Ryan
( 8,  7, 650.00, 50.00, 0.0750, 45.00, 645.00, 'PENDING'),   --  8 Leo
(13,  2, 180.00, 20.00, 0.0750, 12.00, 172.00, 'PENDING'),   --  9 Meryl  Mar BH
(14,  4, 135.00, 10.00, 0.0000,  0.00, 125.00, 'PENDING'),   -- 10 Jennifer
(15,  6, 180.00,  0.00, 0.0000,  0.00, 180.00, 'PENDING'),   -- 11 Scarlett
(16, 10, 250.00,  0.00, 0.0000,  0.00, 250.00, 'PENDING'),   -- 12 Angelina
(17, 14, 275.00, 25.00, 0.0750, 18.75, 268.75, 'PENDING'),   -- 13 Viola
(18, 12, 205.00,  0.00, 0.0750, 15.38, 220.38, 'PENDING'),   -- 14 Natalie
(22,  8, 205.00,  0.00, 0.0750, 15.38, 220.38, 'PENDING'),   -- 15 Cate   Mar SM
(23,  7, 650.00, 50.00, 0.0750, 45.00, 645.00, 'PENDING'),   -- 16 Leo    Mar SM
(24, 10, 100.00,  0.00, 0.0000,  0.00, 100.00, 'PENDING'),   -- 17 Angelina Mar SM
(25, 12, 215.00,  0.00, 0.0750, 16.13, 231.13, 'PENDING'),   -- 18 Natalie Mar SM
-- March Virtual (inv 19-27)
(29,  2, 200.00,  0.00, 0.0000,  0.00, 200.00, 'PENDING'),   -- 19 Meryl  Mar Virtual
(30,  5, 160.00,  0.00, 0.0000,  0.00, 160.00, 'PENDING'),   -- 20 Brad
(31,  8, 180.00,  0.00, 0.0000,  0.00, 180.00, 'PENDING'),   -- 21 Cate
(32, 11, 100.00,  0.00, 0.0000,  0.00, 100.00, 'PENDING'),   -- 22 RDJ
(33, 13, 190.00,  0.00, 0.0000,  0.00, 190.00, 'PENDING'),   -- 23 Chris
(34,  3, 180.00,  0.00, 0.0000,  0.00, 180.00, 'PENDING'),   -- 24 Denzel
(35,  7, 160.00,  0.00, 0.0000,  0.00, 160.00, 'PENDING'),   -- 25 Leo
(36,  1, 100.00,  0.00, 0.0000,  0.00, 100.00, 'PENDING'),   -- 26 Tom
(37, 14, 250.00,  0.00, 0.0000,  0.00, 250.00, 'PENDING'),   -- 27 Viola
-- January (inv 28-40)
(42,  1, 245.00,  0.00, 0.0000,  0.00, 245.00, 'PENDING'),   -- 28 Tom    Jan Hollywood
(43, 11, 200.00,  0.00, 0.0000,  0.00, 200.00, 'PENDING'),   -- 29 RDJ
(44,  5, 250.00,  0.00, 0.0000,  0.00, 250.00, 'PENDING'),   -- 30 Brad
(45,  9, 200.00,  0.00, 0.0750, 15.00, 215.00, 'PENDING'),   -- 31 Will
(47,  2, 180.00, 15.00, 0.0000,  0.00, 165.00, 'PENDING'),   -- 32 Meryl  Jan BH
(48,  4, 135.00,  0.00, 0.0000,  0.00, 135.00, 'PENDING'),   -- 33 Jennifer
(49, 14, 180.00,  0.00, 0.0750, 13.50, 193.50, 'PENDING'),   -- 34 Viola
(51,  7, 245.00,  0.00, 0.0000,  0.00, 245.00, 'PENDING'),   -- 35 Leo    Jan SM
(52,  8, 215.00,  0.00, 0.0750, 16.13, 231.13, 'PENDING'),   -- 36 Cate
(53, 15, 100.00,  0.00, 0.0000,  0.00, 100.00, 'PENDING'),   -- 37 Ryan
(55, 12, 160.00,  0.00, 0.0000,  0.00, 160.00, 'PENDING'),   -- 38 Natalie Jan Virt
(56,  6, 180.00,  0.00, 0.0000,  0.00, 180.00, 'PENDING'),   -- 39 Scarlett
(57,  1, 100.00,  0.00, 0.0000,  0.00, 100.00, 'PENDING'),   -- 40 Tom
-- February (inv 41-52)
(58,  7, 650.00, 50.00, 0.0750, 45.00, 645.00, 'PENDING'),   -- 41 Leo    Feb Hollywood
(59, 11, 205.00,  0.00, 0.0750, 15.38, 220.38, 'PENDING'),   -- 42 RDJ
(60, 13, 310.00,  0.00, 0.0000,  0.00, 310.00, 'PENDING'),   -- 43 Chris
(62,  2, 180.00, 20.00, 0.0000,  0.00, 160.00, 'PENDING'),   -- 44 Meryl  Feb BH
(63,  4, 100.00,  0.00, 0.0000,  0.00, 100.00, 'PENDING'),   -- 45 Jennifer
(64,  6, 190.00,  0.00, 0.0000,  0.00, 190.00, 'PENDING'),   -- 46 Scarlett
(66,  1, 215.00,  0.00, 0.0750, 16.13, 231.13, 'PENDING'),   -- 47 Tom    Feb SM
(67, 10, 250.00,  0.00, 0.0000,  0.00, 250.00, 'PENDING'),   -- 48 Angelina
(68,  8, 100.00,  0.00, 0.0000,  0.00, 100.00, 'PENDING'),   -- 49 Cate
(70,  7, 180.00,  0.00, 0.0000,  0.00, 180.00, 'PENDING'),   -- 50 Leo    Feb Virtual
(71,  5, 100.00,  0.00, 0.0000,  0.00, 100.00, 'PENDING'),   -- 51 Brad
(72, 14, 200.00,  0.00, 0.0000,  0.00, 200.00, 'PENDING'),   -- 52 Viola
-- March additional (inv 53-60)
(73,  7, 275.00, 25.00, 0.0750, 18.75, 268.75, 'PENDING'),   -- 53 Leo    Mar-extra Hollywood
(74,  4, 200.00,  0.00, 0.0000,  0.00, 200.00, 'PENDING'),   -- 54 Jennifer
(76,  1, 250.00,  0.00, 0.0000,  0.00, 250.00, 'PENDING'),   -- 55 Tom    Mar-extra BH
(77, 12, 180.00,  0.00, 0.0000,  0.00, 180.00, 'PENDING'),   -- 56 Natalie
(79, 11, 190.00,  0.00, 0.0000,  0.00, 190.00, 'PENDING'),   -- 57 RDJ    Mar-extra SM
(80,  6, 280.00,  0.00, 0.0750, 21.00, 301.00, 'PENDING'),   -- 58 Scarlett
(81,  3, 200.00,  0.00, 0.0000,  0.00, 200.00, 'PENDING'),   -- 59 Denzel Mar-extra Virtual
(82, 10, 160.00,  0.00, 0.0000,  0.00, 160.00, 'PENDING'),   -- 60 Angelina
-- April (inv 61-73) — mostly unpaid, feeds Query 6
(83,  1, 245.00,  0.00, 0.0000,  0.00, 245.00, 'PENDING'),   -- 61 Tom    Apr Hollywood
(84,  7, 650.00, 50.00, 0.0750, 45.00, 645.00, 'PENDING'),   -- 62 Leo
(85, 11, 160.00,  0.00, 0.0750, 12.00, 172.00, 'PENDING'),   -- 63 RDJ
(87,  4, 180.00,  0.00, 0.0000,  0.00, 180.00, 'PENDING'),   -- 64 Jennifer Apr BH
(88, 12, 135.00,  0.00, 0.0000,  0.00, 135.00, 'PENDING'),   -- 65 Natalie
(89, 14, 250.00,  0.00, 0.0000,  0.00, 250.00, 'PENDING'),   -- 66 Viola
(91,  8, 200.00,  0.00, 0.0000,  0.00, 200.00, 'PENDING'),   -- 67 Cate   Apr SM
(92, 15, 100.00,  0.00, 0.0000,  0.00, 100.00, 'PENDING'),   -- 68 Ryan
(93, 13, 180.00,  0.00, 0.0000,  0.00, 180.00, 'PENDING'),   -- 69 Chris
(95,  1, 200.00,  0.00, 0.0000,  0.00, 200.00, 'PENDING'),   -- 70 Tom    Apr Virtual
(96,  7, 160.00,  0.00, 0.0000,  0.00, 160.00, 'PENDING'),   -- 71 Leo
(97,  9, 100.00,  0.00, 0.0000,  0.00, 100.00, 'PENDING'),   -- 72 Will
(98,  6, 200.00,  0.00, 0.0000,  0.00, 200.00, 'PENDING');   -- 73 Scarlett


-- 10. PAYMENTS
--     Business Rule 3: no payment exceeds remaining balance
--     Jan/Feb/Mar: mostly paid  |  Apr: mostly unpaid (Query 6)

INSERT INTO Payment (invoice_id, amount, payment_method, reference_no) VALUES
-- March invoices (1-18): fully paid
( 1, 245.00, 'CARD',      'TXN-M001'),
( 2, 100.00, 'INSURANCE', 'CLM-M002'),
( 2, 131.13, 'CARD',      'TXN-M002B'),
( 3, 310.00, 'CARD',      'TXN-M003'),
( 4, 215.00, 'INSURANCE', 'CLM-M004'),
( 5, 150.00, 'INSURANCE', 'CLM-M005'),
( 5, 161.75, 'CARD',      'TXN-M005B'),
( 6, 100.00, 'CASH',      NULL),
( 7, 250.00, 'CARD',      'TXN-M007'),
( 8, 300.00, 'INSURANCE', 'CLM-M008'),
( 8, 345.00, 'CARD',      'TXN-M008B'),
( 9, 172.00, 'INSURANCE', 'CLM-M009'),
(10,  60.00, 'CASH',      NULL),
(11, 180.00, 'CARD',      'TXN-M011'),
(12, 125.00, 'INSURANCE', 'CLM-M012'),
(12, 125.00, 'CARD',      'TXN-M012B'),
(13, 268.75, 'INSURANCE', 'CLM-M013'),
(14, 100.00, 'INSURANCE', 'CLM-M014'),
(14, 120.38, 'CARD',      'TXN-M014B'),
(15, 220.38, 'CARD',      'TXN-M015'),
(16, 300.00, 'INSURANCE', 'CLM-M016'),
(16, 345.00, 'CARD',      'TXN-M016B'),
(17, 100.00, 'ONLINE',    'TXN-M017'),
(18, 231.13, 'CARD',      'TXN-M018'),
-- March Virtual invoices (19-27): fully paid
(19, 200.00, 'ONLINE',    'TXN-MV01'),
(20, 160.00, 'ONLINE',    'TXN-MV02'),
(21, 180.00, 'CARD',      'TXN-MV03'),
(22, 100.00, 'ONLINE',    'TXN-MV04'),
(23, 190.00, 'ONLINE',    'TXN-MV05'),
(24, 180.00, 'ONLINE',    'TXN-MV06'),
(25,  80.00, 'ONLINE',    'TXN-MV07'),   -- Leo partial
(26, 100.00, 'ONLINE',    'TXN-MV08'),
(27, 250.00, 'INSURANCE', 'CLM-MV09'),
-- January invoices (28-40): fully paid
(28, 245.00, 'CARD',      'TXN-J001'),
(29, 200.00, 'INSURANCE', 'CLM-J002'),
(30, 250.00, 'CARD',      'TXN-J003'),
(31, 215.00, 'INSURANCE', 'CLM-J004'),
(32, 165.00, 'INSURANCE', 'CLM-J005'),
(33, 135.00, 'CASH',      NULL),
(34, 193.50, 'CARD',      'TXN-J007'),
(35, 245.00, 'CARD',      'TXN-J008'),
(36, 100.00, 'INSURANCE', 'CLM-J009'),
(36, 131.13, 'CARD',      'TXN-J009B'),
(37, 100.00, 'ONLINE',    'TXN-J010'),
(38, 160.00, 'ONLINE',    'TXN-J011'),
(39, 180.00, 'CARD',      'TXN-J012'),
(40, 100.00, 'ONLINE',    'TXN-J013'),
-- February invoices (41-52): mostly paid
(41, 300.00, 'INSURANCE', 'CLM-F001'),
(41, 345.00, 'CARD',      'TXN-F001B'),
(42, 220.38, 'CARD',      'TXN-F002'),
(43, 310.00, 'ONLINE',    'TXN-F003'),
(44, 160.00, 'INSURANCE', 'CLM-F004'),
(45, 100.00, 'CASH',      NULL),
(46, 190.00, 'CARD',      'TXN-F006'),
(47, 100.00, 'INSURANCE', 'CLM-F007'),   -- Tom Feb SM partial
(48, 250.00, 'CARD',      'TXN-F008'),
(49, 100.00, 'ONLINE',    'TXN-F009'),
(50, 180.00, 'ONLINE',    'TXN-F010'),
(51, 100.00, 'CARD',      'TXN-F011'),
(52, 200.00, 'INSURANCE', 'CLM-F012'),
-- March additional invoices (53-60)
(53, 268.75, 'INSURANCE', 'CLM-X001'),
(54, 200.00, 'CARD',      'TXN-X002'),
(55, 250.00, 'CARD',      'TXN-X003'),
(56, 180.00, 'ONLINE',    'TXN-X004'),
(57, 190.00, 'CARD',      'TXN-X005'),
(58, 150.00, 'INSURANCE', 'CLM-X006'),   -- Scarlett partial (151 outstanding)
(59, 200.00, 'ONLINE',    'TXN-X007'),
(60, 160.00, 'CARD',      'TXN-X008'),
-- April invoices (61-73): mostly unpaid — feeds Query 6
(61,  50.00, 'CASH',      NULL),          -- Tom    partial $50 of $245
(62, 200.00, 'INSURANCE', 'CLM-A001'),   -- Leo    partial $200 of $645
(64,  80.00, 'ONLINE',    'TXN-A002');   -- Jennifer partial $80 of $180
-- inv 63,65,66,67,68,69,70,71,72,73 have NO payment = full outstanding


-- 11. INSURANCE CLAIMS

INSERT INTO InsuranceClaim
    (invoice_id, patient_id, insurance_provider, policy_number,
     amount_claimed, amount_approved, status)
VALUES
( 2,  3, 'Aetna',     'AE-100003', 215.00, 100.00, 'PARTIAL'),
( 4,  9, 'BlueCross', 'BC-100009', 200.00, 215.00, 'APPROVED'),
( 5, 11, 'Cigna',     'CG-100011', 320.00, 150.00, 'PARTIAL'),
( 8,  7, 'United',    'UH-100007', 650.00, 300.00, 'PARTIAL'),
( 9,  2, 'BlueCross', 'BC-100002', 180.00, 172.00, 'APPROVED'),
(12, 10, 'Aetna',     'AE-100010', 250.00, 125.00, 'PARTIAL'),
(13, 14, 'United',    'UH-100014', 275.00, 268.75, 'APPROVED'),
(14, 12, 'Cigna',     'CG-100012', 205.00, 100.00, 'PARTIAL'),
(16,  7, 'United',    'UH-100007', 650.00, 300.00, 'PARTIAL'),
(19,  2, 'BlueCross', 'BC-100002', 200.00,   NULL,  'SUBMITTED'),
(27, 14, 'United',    'UH-100014', 250.00, 250.00, 'APPROVED'),
(31,  9, 'BlueCross', 'BC-100009', 215.00, 215.00, 'APPROVED'),
(34, 14, 'United',    'UH-100014', 193.50, 193.50, 'APPROVED'),
(41,  7, 'United',    'UH-100007', 650.00, 300.00, 'PARTIAL'),
(44,  2, 'BlueCross', 'BC-100002', 180.00, 160.00, 'APPROVED'),
(52, 14, 'United',    'UH-100014', 200.00, 200.00, 'APPROVED'),
(53,  7, 'United',    'UH-100007', 275.00, 268.75, 'APPROVED'),
(62,  7, 'United',    'UH-100007', 650.00, 200.00, 'PARTIAL');


-- 12. PRESCRIPTIONS
--     Spread across all 4 locations — powers Query 10

INSERT INTO Prescription
    (appointment_id, patient_id, doctor_id, medication_name, dosage, duration_days, notes)
VALUES
-- Hollywood
( 1,  1,  1, 'Sumatriptan',      '100mg as needed',          30,  'Acute migraine relief'),
( 2,  3,  3, 'Atorvastatin',     '20mg at bedtime',         180,  'Cholesterol management'),
( 3,  5,  5, 'Doxycycline',      '100mg once daily',         14,  'Pre-travel prophylaxis'),
( 4,  9,  4, 'Amlodipine',       '5mg once daily',           90,  'Blood pressure control'),
( 5, 11,  1, 'Pregabalin',       '75mg twice daily',         60,  'Neuropathic pain'),
( 6, 13,  2, 'Sertraline',       '50mg once daily',          90,  'Monitor first 2 weeks'),
( 7, 15,  5, 'Oseltamivir',      '75mg twice daily',          5,  'Flu antiviral'),
( 8,  7,  1, 'Topiramate',       '25mg twice daily',         90,  'Migraine prevention'),
(42,  1,  1, 'Sumatriptan',      '100mg as needed',          30,  'Refill — continued use'),
(43, 11,  1, 'Gabapentin',       '300mg three times daily',  30,  'Neuropathy pain'),
(44,  5,  5, 'Azithromycin',     '250mg once daily',          5,  'Travel infection course'),
(45,  9,  4, 'Lisinopril',       '10mg once daily',         180,  'Monitor blood pressure'),
(58,  7,  1, 'Topiramate',       '50mg twice daily',        120,  'Dose increase — migraine'),
(59, 11,  3, 'Metoprolol',       '25mg twice daily',         90,  'Cardiac rhythm support'),
(60, 13,  5, 'Ciprofloxacin',    '500mg twice daily',        10,  'Prophylactic course'),
(73,  7,  2, 'Alprazolam',       '0.25mg as needed',         30,  'Anxiety; use sparingly'),
(74,  4,  1, 'Rizatriptan',      '10mg as needed',           30,  'Migraine abortive'),
(83,  1,  1, 'Sumatriptan',      '100mg as needed',          30,  'Monthly refill'),
(84,  7,  1, 'Topiramate',       '100mg twice daily',       120,  'Dose increase approved'),
(85, 11,  3, 'Atorvastatin',     '40mg at bedtime',         180,  'Statin dose increase'),
-- Beverly Hills
(13,  2,  2, 'Escitalopram',     '10mg once daily',          60,  'Anxiety management'),
(14,  4,  4, 'Amoxicillin',      '500mg three times daily',   7,  'Complete full course'),
(15,  6,  2, 'Bupropion',        '150mg once daily',         90,  'Closely monitor mood'),
(16, 10,  5, 'Hepatitis A',      '1 dose administered',       1,  'Vaccine given today'),
(17, 14,  2, 'Venlafaxine',      '75mg once daily',          60,  'Depression + anxiety'),
(18, 12,  3, 'Metformin',        '500mg twice daily',        90,  'Take with meals'),
(47,  2,  2, 'Sertraline',       '100mg once daily',         90,  'Dose increase'),
(48,  4,  4, 'Cetirizine',       '10mg once daily',          30,  'Allergy management'),
(49, 14,  2, 'Fluoxetine',       '20mg once daily',          90,  'Start low, monitor'),
(62,  2,  2, 'Clonazepam',       '0.5mg at bedtime',         30,  'Sleep aid; short-term'),
(63,  4,  4, 'Ibuprofen',        '400mg three times daily',   7,  'Inflammation relief'),
(64,  6,  5, 'Azithromycin',     '500mg once daily',          3,  'Short antibiotic course'),
(76,  1,  5, 'Hepatitis B',      '1 dose administered',       1,  'Booster vaccine'),
(77, 12,  2, 'Buspirone',        '10mg twice daily',         60,  'Anxiety; non-sedating'),
(87,  4,  2, 'Lamotrigine',      '25mg once daily',          90,  'Mood stabilizer'),
(88, 12,  4, 'Metformin',        '1000mg twice daily',       90,  'Dose increase'),
(89, 14,  5, 'Prevnar 20',       '1 dose administered',       1,  'Pneumococcal vaccine'),
-- Santa Monica
(22,  8,  3, 'Levothyroxine',    '50mcg once daily',        180,  'Thyroid support'),
(23,  7,  1, 'Zolmitriptan',     '2.5mg as needed',          30,  'Migraine rescue'),
(24, 10,  4, 'Vitamin D',        '2000 IU once daily',       90,  'Deficiency'),
(25, 12,  3, 'Omeprazole',       '20mg once daily',          60,  'Acid reflux'),
(51,  7,  1, 'Topiramate',       '50mg twice daily',         90,  'Prevention continued'),
(52,  8,  3, 'Levothyroxine',    '75mcg once daily',        180,  'Dose increase'),
(53, 15,  4, 'Vitamin B12',      '1000mcg once daily',       90,  'Deficiency correction'),
(66,  1,  3, 'Rosuvastatin',     '10mg at bedtime',         180,  'Alternative statin'),
(67, 10,  5, 'Tdap',             '1 dose administered',       1,  'Booster vaccine given'),
(68,  8,  4, 'Pantoprazole',     '40mg once daily',          30,  'Acid reflux'),
(79, 11,  5, 'Linezolid',        '600mg twice daily',        14,  'Resistant infection'),
(80,  6,  3, 'Naproxen',         '500mg twice daily',        10,  'Anti-inflammatory'),
(91,  8,  1, 'Gabapentin',       '600mg three times daily',  30,  'Nerve pain'),
(92, 15,  4, 'Amoxicillin',      '875mg twice daily',         7,  'Ear infection'),
(93, 13,  2, 'Quetiapine',       '25mg at bedtime',          30,  'Sleep + mood support'),
-- Virtual
(29,  2,  1, 'Sumatriptan',      '50mg as needed',           30,  'Online neuro refill'),
(30,  5,  3, 'Ferrous Sulfate',  '325mg once daily',         60,  'Iron deficiency'),
(31,  8,  2, 'Hydroxyzine',      '25mg as needed',           30,  'Anxiety / sleep'),
(32, 11,  4, 'Ibuprofen',        '400mg twice daily',         7,  'Pain relief'),
(33, 13,  5, 'Doxycycline',      '200mg loading then 100mg', 10,  'Infection protocol'),
(34,  3,  2, 'Clonazepam',       '0.5mg as needed',          30,  'Anxiety; use sparingly'),
(35,  7,  3, 'Atorvastatin',     '20mg at bedtime',         180,  'Cholesterol maintenance'),
(36,  1,  4, 'Lisinopril',       '5mg once daily',           90,  'Blood pressure'),
(37, 14,  5, 'Influenza Vax',    '1 dose administered',       1,  'Annual flu vaccine'),
(55, 12,  3, 'Omeprazole',       '20mg once daily',          60,  'Acid management'),
(56,  6,  2, 'Escitalopram',     '20mg once daily',          90,  'Dose increased'),
(57,  1,  4, 'Vitamin D',        '2000 IU once daily',       90,  'Daily supplement'),
(70,  7,  2, 'Alprazolam',       '0.25mg as needed',         30,  'Short-term anxiety'),
(71,  5,  4, 'Vitamin D',        '2000 IU once daily',       90,  'Deficiency'),
(72, 14,  1, 'Duloxetine',       '30mg once daily',          60,  'Nerve pain + mood'),
(81,  3,  1, 'Levetiracetam',    '500mg twice daily',        90,  'Seizure prevention'),
(82, 10,  3, 'Ferrous Sulfate',  '325mg once daily',         60,  'Iron deficiency'),
(95,  1,  1, 'Sumatriptan',      '100mg as needed',          30,  'Refill'),
(96,  7,  3, 'Atorvastatin',     '20mg at bedtime',         180,  'Maintenance'),
(97,  9,  4, 'Lisinopril',       '10mg once daily',         180,  'Refill'),
(98,  6,  1, 'Topiramate',       '25mg twice daily',         90,  'New online script');


-- 13. LAB ORDERS

INSERT INTO LabOrder
    (appointment_id, patient_id, doctor_id, test_name,
     status, result_summary, completed_at)
VALUES
-- Completed with results
( 1,  1,  1, 'Complete Blood Count',      'COMPLETED', 'Normal; slight low iron',              '2026-03-02 12:00:00'),
( 2,  3,  3, 'Lipid Panel',               'COMPLETED', 'LDL elevated at 148 mg/dL',            '2026-03-06 11:00:00'),
( 4,  9,  4, 'ECG Tracing',               'COMPLETED', 'Normal sinus rhythm',                  '2026-03-12 11:30:00'),
( 5, 11,  1, 'Nerve Conduction Study',    'COMPLETED', 'Mild peripheral neuropathy',           '2026-03-14 13:00:00'),
( 6, 13,  2, 'Allergy Panel',             'COMPLETED', 'Positive: dust mites, pollen',         '2026-03-18 15:00:00'),
( 8,  7,  1, 'Brain MRI',                 'COMPLETED', 'No lesions; mild tension pattern',     '2026-03-24 14:00:00'),
(13,  2,  2, 'Thyroid Function Test',     'COMPLETED', 'TSH slightly elevated at 4.8',         '2026-03-03 10:30:00'),
(15,  6,  2, 'Hormone Panel',             'COMPLETED', 'All values within normal range',       '2026-03-10 12:00:00'),
(17, 14,  2, 'Complete Blood Count',      'COMPLETED', 'Normal; low Vitamin D flagged',        '2026-03-17 14:00:00'),
(18, 12,  3, 'Blood Glucose (Fasting)',   'COMPLETED', 'Borderline high at 108 mg/dL',         '2026-03-19 10:00:00'),
(22,  8,  3, 'Thyroid Panel (TSH/T3/T4)','COMPLETED', 'Hypothyroidism confirmed',             '2026-03-04 11:30:00'),
(23,  7,  1, 'Brain MRI - Santa Monica',  'COMPLETED', 'Consistent with prior; no change',    '2026-03-09 15:00:00'),
(25, 12,  3, 'Complete Blood Count',      'COMPLETED', 'All within normal range',              '2026-03-21 10:30:00'),
(42,  1,  1, 'Complete Blood Count',      'COMPLETED', 'Normal; iron slightly low',            '2026-01-05 12:00:00'),
(51,  7,  1, 'CBC + Metabolic Panel',     'COMPLETED', 'All within normal limits',             '2026-01-13 13:00:00'),
(52,  8,  3, 'Thyroid Panel',             'COMPLETED', 'TSH 4.9 — borderline high',            '2026-01-14 11:00:00'),
(55, 12,  3, 'H. Pylori Breath Test',     'COMPLETED', 'Negative',                             '2026-01-19 15:00:00'),
(58,  7,  1, 'Brain MRI with Contrast',   'COMPLETED', 'Stable, no new lesions',               '2026-02-02 14:00:00'),
(59, 11,  3, 'Lipid Panel',               'COMPLETED', 'LDL 162 — elevated',                   '2026-02-04 10:00:00'),
(66,  1,  3, 'Comprehensive Metabolic',   'COMPLETED', 'BUN slightly elevated; recheck 3mo',   '2026-02-10 11:00:00'),
(67, 10,  5, 'Hepatitis B Surface Ag',    'COMPLETED', 'Negative — immune',                    '2026-02-12 10:00:00'),
(73,  7,  2, 'Cortisol Level',            'COMPLETED', 'Elevated AM cortisol — stress',        '2026-03-03 15:00:00'),
(79, 11,  5, 'Blood Culture',             'COMPLETED', 'No growth after 5 days',               '2026-03-12 09:00:00'),
(80,  6,  3, 'ESR / CRP',                 'COMPLETED', 'CRP mildly elevated at 8.2',           '2026-03-19 11:00:00'),
(83,  1,  1, 'Vitamin B12 / Folate',      'COMPLETED', 'B12 low at 180 pg/mL',                 '2026-04-06 12:00:00'),
(84,  7,  1, 'Brain MRI',                 'COMPLETED', 'Improvement vs February scan',         '2026-04-06 15:00:00'),
(85, 11,  3, 'Cholesterol Panel',         'COMPLETED', 'LDL improved to 138 on statin',        '2026-04-09 10:30:00'),
-- In Progress
( 3,  5,  5, 'Infectious Disease Screen', 'IN_PROGRESS', NULL, NULL),
(14,  4,  4, 'Urinalysis',                'IN_PROGRESS', NULL, NULL),
(16, 10,  5, 'HIV / Infection Screen',    'IN_PROGRESS', NULL, NULL),
(24, 10,  4, 'Vitamin D Level',           'IN_PROGRESS', NULL, NULL),
(87,  4,  2, 'Cortisol + DHEA',           'IN_PROGRESS', NULL, NULL),
(88, 12,  4, 'HbA1c',                     'IN_PROGRESS', NULL, NULL),
-- Ordered
(30,  5,  3, 'Post-Travel Blood Panel',   'ORDERED', NULL, NULL),
(35,  7,  3, 'Cholesterol Follow-up',     'ORDERED', NULL, NULL),
(91,  8,  1, 'Nerve Conduction Study',    'ORDERED', NULL, NULL),
(93, 13,  2, 'Mood Disorder Panel',       'ORDERED', NULL, NULL);


-- 14. FEEDBACK

INSERT INTO Feedback (appointment_id, patient_id, rating, comments) VALUES
-- March Hollywood
( 1,  1, 5, 'Dr. White was brilliant — caught things others had missed!'),
( 2,  3, 4, 'Dr. Tyson was thorough but slightly rushed. Great overall.'),
( 3,  5, 3, 'Dr. Gates was helpful but felt a bit clinical and detached.'),
( 4,  9, 5, 'Dr. Obama is the most caring doctor I have ever met.'),
( 5, 11, 5, 'Dr. White is exceptional — incredibly detail-oriented.'),
( 6, 13, 4, 'Dr. Winfrey made me feel comfortable straight away.'),
( 7, 15, 4, 'Dr. Gates was quick, efficient, and knowledgeable.'),
( 8,  7, 5, 'Dr. White spotted the root cause. Worth every penny of the MRI!'),
-- March Beverly Hills
(13,  2, 5, 'Dr. Winfrey is a phenomenal listener. I felt truly heard.'),
(14,  4, 5, 'Dr. Obama was warm and extremely professional.'),
(15,  6, 4, 'Very comfortable session with Dr. Winfrey.'),
(16, 10, 4, 'Dr. Gates was straightforward and reassuring.'),
(17, 14, 5, 'Dr. Winfrey changed my life. An incredible session.'),
(18, 12, 4, 'Dr. Tyson explained my results with such clarity.'),
-- March Santa Monica
(22,  8, 5, 'Dr. Tyson diagnosed my thyroid issue immediately. Outstanding.'),
(23,  7, 5, 'Dr. White at Santa Monica is just as amazing as Hollywood!'),
(24, 10, 4, 'Dr. Obama gave very thoughtful and practical advice.'),
(25, 12, 5, 'Dr. Tyson is thorough and incredibly patient.'),
-- March Virtual
(29,  2, 5, 'Online with Dr. White was seamless — no travel needed!'),
(30,  5, 4, 'Dr. Tyson online was great. Crystal clear connection.'),
(31,  8, 5, 'Dr. Winfrey online felt just as personal as in-person.'),
(32, 11, 4, 'Quick and easy online consult with Dr. Obama.'),
(33, 13, 5, 'Dr. Gates online: fast, efficient, and very informative.'),
(34,  3, 4, 'Telehealth with Dr. Winfrey really helped my anxiety.'),
(35,  7, 5, 'Dr. Tyson reviewed my labs perfectly from a remote session.'),
(36,  1, 5, 'Dr. Obama online was just as warm as an in-person visit.'),
(37, 14, 4, 'Dr. Gates gave solid vaccine guidance via telehealth.'),
-- January
(42,  1, 5, 'Dr. White is always so precise. Best neurologist I have seen!'),
(43, 11, 5, 'Second visit — Dr. White diagnosed my nerve issue immediately.'),
(44,  5, 4, 'Dr. Gates helpful with the travel vaccines as always.'),
(45,  9, 5, 'Dr. Obama remembered me from last visit. Very personal touch.'),
(47,  2, 5, 'Dr. Winfrey is truly exceptional. Changed my outlook.'),
(48,  4, 4, 'Dr. Obama answered all my questions with great patience.'),
(49, 14, 5, 'Best therapy session yet with Dr. Winfrey!'),
(51,  7, 5, 'Dr. White at Santa Monica is just as amazing.'),
(52,  8, 4, 'Dr. Tyson was thorough and very clear with results.'),
(53, 15, 4, 'Smooth visit, Dr. Obama was very reassuring.'),
-- February
(58,  7, 5, 'MRI ordered immediately — Dr. White acts fast!'),
(59, 11, 4, 'Dr. Tyson caught my cholesterol problem early.'),
(60, 13, 5, 'Dr. Gates handled my travel health perfectly.'),
(62,  2, 5, 'Dr. Winfrey monthly sessions are a highlight of my month.'),
(63,  4, 4, 'Quick and painless visit with Dr. Obama.'),
(66,  1, 4, 'Dr. Tyson at Santa Monica is very meticulous.'),
(67, 10, 5, 'Dr. Gates was reassuring about my vaccine status.'),
(68,  8, 5, 'Dr. Obama at Santa Monica was warm and knowledgeable.'),
(70,  7, 5, 'Online session with Dr. Winfrey was deeply helpful.'),
(72, 14, 4, 'Dr. White online was sharp even through a screen.'),
-- March additional
(73,  7, 5, 'Dr. Winfrey identified my stress triggers — eye-opening.'),
(74,  4, 5, 'Dr. White found a pattern others had missed. Brilliant.'),
(76,  1, 4, 'Dr. Gates gave clear advice on vaccine timing.'),
(77, 12, 5, 'Dr. Winfrey both online and in-person — equally amazing.'),
(79, 11, 4, 'Dr. Gates handled my infection concern professionally.'),
(80,  6, 4, 'Dr. Tyson was very thorough with the inflammatory markers.'),
-- April
(83,  1, 5, 'Consistent excellence from Dr. White visit after visit.'),
(84,  7, 5, 'MRI improvement confirmed — Dr. White is a genius!'),
(85, 11, 4, 'Dr. Tyson keeps my cholesterol in check perfectly.'),
(87,  4, 5, 'Dr. Winfrey is transforming my mental health journey.'),
(88, 12, 4, 'Dr. Obama very diligent about my diabetes risk.'),
(91,  8, 5, 'Dr. White at Santa Monica on top form as always.'),
(95,  1, 5, 'Online with Dr. White feels just as good as in person.'),
(96,  7, 5, 'Dr. Tyson reviewed my April labs with great clarity.');
