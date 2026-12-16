CREATE INDEX idx_patient_name
ON patients(full_name);

CREATE INDEX idx_appointment_patient
ON appointments(patient_id);

CREATE INDEX idx_schedule_date
ON doctor_schedules(schedule_date);