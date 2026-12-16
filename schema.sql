
-- Patients
INSERT INTO patients (full_name, birth_date, gender)
SELECT v.full_name, v.birth_date, v.gender
FROM (
    VALUES
        ('Ali Ahmadi', DATE '1998-05-12', 'Male'),
        ('Sara Karimi', DATE '2000-08-20', 'Female'),
        ('Reza Mohammadi', DATE '1995-03-10', 'Male'),
        ('Maryam Hosseini', DATE '1999-02-15', 'Female')
) AS v(full_name, birth_date, gender)
WHERE NOT EXISTS (
    SELECT 1 FROM patients p
    WHERE p.full_name = v.full_name
      AND p.birth_date = v.birth_date
);

-- Specialties
INSERT INTO specialties (name)
VALUES
    ('Cardiology'),
    ('Neurology'),
    ('Dermatology');

-- Doctors
INSERT INTO doctors
(full_name, license_number, specialty_id)
VALUES
    ('Dr. Ahmadi', 'D001', 2),
    ('Dr. Karimi', 'D002', 1),
    ('Dr. Rezaei', 'D003', 3);

-- Patient contacts
INSERT INTO patient_contacts (patient_id, phone)
VALUES
    (1, '09000000001'),
    (2, '09000000002'),
    (3, '09000000003');

-- Doctor schedules
INSERT INTO doctor_schedules
(doctor_id, schedule_date, start_time)
VALUES
    (1, '2027-01-10', '09:00'),
    (1, '2027-01-10', '09:30'),
    (2, '2027-01-10', '10:00'),
    (2, '2027-01-10', '10:30'),
    (3, '2027-01-10', '11:00'),
    (1, '2027-02-10', '09:00'),
    (3, '2027-02-10', '11:30');

-- Appointments
INSERT INTO appointments
(patient_id, schedule_id, status)
VALUES
    (1, 1, 'completed'),
    (2, 2, 'completed'),
    (3, 3, 'booked'),
    (1, 5, 'cancelled'),
    (2, 6, 'completed');

-- Payments
INSERT INTO payments
(appointment_id, amount, payment_date, status)
VALUES
    (1, 500000, '2027-01-10', 'paid'),
    (2, 600000, '2027-01-10', 'paid'),
    (3, 450000, NULL, 'pending'),
    (5, 550000, '2027-02-10', 'paid');
