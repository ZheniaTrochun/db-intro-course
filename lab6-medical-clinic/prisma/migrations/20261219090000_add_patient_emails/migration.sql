CREATE TABLE "patient_emails" ("patient_id" INTEGER NOT NULL,"email" VARCHAR(254) NOT NULL,CONSTRAINT "patient_emails_pkey" PRIMARY KEY ("patient_id"));
INSERT INTO "patient_emails" ("patient_id","email") SELECT "patient_id","email" FROM "patients" WHERE "email" IS NOT NULL;
ALTER TABLE "patient_emails" ADD CONSTRAINT "fk_patient_emails_patient" FOREIGN KEY ("patient_id") REFERENCES "patients"("patient_id") ON DELETE CASCADE ON UPDATE NO ACTION;
ALTER TABLE "patient_emails" ADD CONSTRAINT "patient_emails_email_check" CHECK (btrim("email") <> '');
