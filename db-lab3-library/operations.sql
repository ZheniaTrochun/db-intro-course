SELECT loan_id,inventory_number,issued_on,returned_on
FROM loan WHERE reader_id=1 ORDER BY loan_id;
SELECT loan_id,reader_id,inventory_number,due_on
FROM loan WHERE returned_on IS NULL ORDER BY loan_id;

BEGIN;
INSERT INTO reader(reader_id,given_name,family_name,phone)
VALUES(90,'Назар','Навчальний','+380000000090') RETURNING reader_id;
SELECT reader_id,given_name,family_name,phone FROM reader WHERE reader_id=90;
SELECT reader_id,phone FROM reader WHERE reader_id=90;
UPDATE reader SET phone='+380000000091' WHERE reader_id=90 RETURNING reader_id,phone;
SELECT reader_id,phone FROM reader WHERE reader_id=90;
INSERT INTO loan(loan_id,reader_id,inventory_number,issued_on,due_on)
VALUES(90,90,202,'2026-11-01','2026-11-15') RETURNING loan_id,returned_on;
SELECT loan_id,reader_id,inventory_number,issued_on,due_on,returned_on FROM loan WHERE loan_id=90;
SELECT loan_id,returned_on FROM loan WHERE loan_id IN (8,9) ORDER BY loan_id;
UPDATE loan SET returned_on='2026-11-01' WHERE loan_id=8 AND returned_on IS NULL
RETURNING loan_id,returned_on,returned_on>due_on AS late;
SELECT loan_id,returned_on FROM loan WHERE loan_id IN (8,9) ORDER BY loan_id;
INSERT INTO reader(reader_id,given_name,family_name,phone) VALUES(91,'Тест','Дублікат','+380000000091');
SELECT reader_id FROM reader WHERE reader_id=91;
DELETE FROM reader WHERE reader_id=91
RETURNING reader_id;
SELECT count(*) AS remaining FROM reader WHERE reader_id=91;
DO $$ BEGIN
  IF (SELECT phone FROM reader WHERE reader_id=90) <> '+380000000091'
     OR NOT EXISTS(SELECT 1 FROM loan WHERE loan_id=90 AND returned_on IS NULL)
     OR NOT EXISTS(SELECT 1 FROM loan WHERE loan_id=8 AND returned_on='2026-11-01')
     OR NOT EXISTS(SELECT 1 FROM loan WHERE loan_id=9 AND returned_on IS NULL)
     OR EXISTS(SELECT 1 FROM reader WHERE reader_id=91) THEN
    RAISE EXCEPTION 'OLTP verification failed';
  END IF;
END $$;
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
SELECT 'OLTP assertions passed; original seed restored' AS result;
SELECT count(*) AS readers_after_rollback FROM reader;
SELECT count(*) AS loans_after_rollback FROM loan;
