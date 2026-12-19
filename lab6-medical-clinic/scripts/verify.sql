SET search_path TO medical_clinic, public;
INSERT INTO patient_emails (patient_id,email) VALUES (1,'olena.savchuk@example.com')
ON CONFLICT (patient_id) DO UPDATE SET email=EXCLUDED.email RETURNING patient_id,email;
UPDATE doctors SET is_accepting_new_patients=false WHERE doctor_id=1
RETURNING doctor_id,first_name,last_name,is_accepting_new_patients;
SELECT p.patient_id,p.first_name,p.last_name,pe.email,COUNT(a.appointment_id) AS appointments
FROM patients p LEFT JOIN patient_emails pe USING(patient_id)
LEFT JOIN appointments a USING(patient_id)
GROUP BY p.patient_id,p.first_name,p.last_name,pe.email ORDER BY p.patient_id;
SELECT COUNT(*) AS old_email_column_exists FROM information_schema.columns
WHERE table_schema='medical_clinic' AND table_name='patients' AND column_name='email';
UPDATE doctors SET is_accepting_new_patients=true WHERE doctor_id=1;
