-- Run after schema and sample data. Transaction rolls back all changes.
BEGIN;
-- CREATE a demo guest, then READ it
INSERT INTO guests (guest_id,guest_name,city,email) VALUES (999,'Temporary Guest','Delhi','temporary@example.invalid');
SELECT * FROM guests WHERE guest_id=999;
-- UPDATE then DELETE the temporary record
UPDATE guests SET city='Noida' WHERE guest_id=999;
SELECT * FROM guests WHERE guest_id=999;
DELETE FROM guests WHERE guest_id=999;
SELECT * FROM guests WHERE guest_id=999;
ROLLBACK;
