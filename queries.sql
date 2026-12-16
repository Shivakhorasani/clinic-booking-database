
-- ==========================================
-- Clinic Booking Database
-- 15 SQL Queries
-- ==========================================


-- Query 01: Doctors and their specialties

SELECT doctors.full_name, specialties.name
FROM doctors
JOIN specialties
ON doctors.specialty_id = specialties.id;


-- Query 02: Appointments with patient and doctor names

SELECT p.full_name AS patient,
       d.full_name AS doctor,
       s.schedule_date,
       s.start_time
FROM appointments a
JOIN patients p ON a.patient_id = p.id
JOIN doctor_schedules s ON a.schedule_id = s.id
JOIN doctors d ON s.doctor_id = d.id;


-- Query 03: Doctor schedules

SELECT d.full_name,
       s.schedule_date,
       s.start_time
FROM doctor_schedules s
JOIN doctors d ON s.doctor_id = d.id
ORDER BY s.schedule_date, s.start_time;


-- Query 04: Appointments on a specific date

SELECT a.id, a.patient_id, a.status,
       s.schedule_date, s.start_time
FROM appointments a
JOIN doctor_schedules s ON a.schedule_id = s.id
WHERE s.schedule_date = '2027-01-10';


-- Query 05: Number of appointments per doctor

SELECT d.id,
       d.full_name,
       COUNT(a.id) AS total_appointments
FROM doctors d
LEFT JOIN doctor_schedules s ON d.id = s.doctor_id
LEFT JOIN appointments a
    ON s.id = a.schedule_id
    AND a.status <> 'cancelled'
GROUP BY d.id, d.full_name;


-- Query 06: Revenue per doctor

SELECT d.id,
       d.full_name,
       SUM(p.amount) AS revenue
FROM payments p
JOIN appointments a ON p.appointment_id = a.id
JOIN doctor_schedules s ON a.schedule_id = s.id
JOIN doctors d ON s.doctor_id = d.id
WHERE p.status = 'paid'
GROUP BY d.id, d.full_name;


-- Query 07: Average payment amount

SELECT AVG(amount) AS average_payment
FROM payments
WHERE status = 'paid';


-- Query 08: Doctors with more than one non-cancelled appointment

SELECT d.id,
       d.full_name,
       COUNT(a.id) AS total
FROM doctors d
JOIN doctor_schedules s ON d.id = s.doctor_id
JOIN appointments a ON s.id = a.schedule_id
WHERE a.status <> 'cancelled'
GROUP BY d.id, d.full_name
HAVING COUNT(a.id) > 1;


-- Query 09: Patients without appointments

SELECT p.full_name
FROM patients p
LEFT JOIN appointments a ON p.id = a.patient_id
WHERE a.id IS NULL;


-- Query 10: Unreserved doctor time slots

SELECT d.full_name,
       s.schedule_date,
       s.start_time
FROM doctor_schedules s
JOIN doctors d ON s.doctor_id = d.id
LEFT JOIN appointments a
    ON s.id = a.schedule_id
    AND a.status <> 'cancelled'
WHERE a.id IS NULL
ORDER BY s.schedule_date, s.start_time;


-- Query 11: Monthly appointments using CTE

WITH monthly_appointments AS (
    SELECT
        DATE_TRUNC('month', s.schedule_date) AS month,
        COUNT(a.id) AS total
    FROM appointments a
    JOIN doctor_schedules s ON a.schedule_id = s.id
    WHERE a.status <> 'cancelled'
    GROUP BY DATE_TRUNC('month', s.schedule_date)
)

SELECT *
FROM monthly_appointments
ORDER BY month;


-- Query 12: Top three patients by completed visits

WITH patient_visits AS (
    SELECT p.id,
           p.full_name,
           COUNT(a.id) AS visits
    FROM patients p
    JOIN appointments a ON p.id = a.patient_id
    WHERE a.status = 'completed'
    GROUP BY p.id, p.full_name
)

SELECT *
FROM patient_visits
ORDER BY visits DESC, id
LIMIT 3;


-- Query 13: Ranking doctors by revenue

WITH doctor_revenue AS (
    SELECT d.id,
           d.full_name,
           SUM(p.amount) AS revenue
    FROM doctors d
    JOIN doctor_schedules s ON d.id = s.doctor_id
    JOIN appointments a ON s.id = a.schedule_id
    JOIN payments p ON a.id = p.appointment_id
    WHERE p.status = 'paid'
    GROUP BY d.id, d.full_name
)

SELECT full_name,
       revenue,
       RANK() OVER (
           ORDER BY revenue DESC
       ) AS rank
FROM doctor_revenue
ORDER BY rank;


-- Query 14: Numbering appointments for each doctor

SELECT d.full_name,
       s.schedule_date,
       s.start_time,
       ROW_NUMBER() OVER (
           PARTITION BY d.id
           ORDER BY s.schedule_date, s.start_time
       ) AS appointment_number
FROM doctor_schedules s
JOIN doctors d ON s.doctor_id = d.id
JOIN appointments a ON s.id = a.schedule_id
WHERE a.status <> 'cancelled'
ORDER BY d.id, appointment_number;


-- Query 15: Cumulative monthly revenue

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', payment_date) AS month,
        SUM(amount) AS revenue
    FROM payments
    WHERE status = 'paid'
    GROUP BY DATE_TRUNC('month', payment_date)
)

SELECT month,
       revenue,
       SUM(revenue) OVER (
           ORDER BY month
           ROWS BETWEEN UNBOUNDED PRECEDING
           AND CURRENT ROW
       ) AS cumulative_revenue
FROM monthly_revenue
ORDER BY month;
