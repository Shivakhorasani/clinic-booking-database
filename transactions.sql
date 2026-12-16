BEGIN;

UPDATE appointments
SET status = 'completed'
WHERE id = 3;

SELECT * FROM appointments
WHERE id = 3;

ROLLBACK;

SELECT * FROM appointments
WHERE id = 3;