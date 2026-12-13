-- Thirty read-only SQL exercises. Dates refer to the synthetic 2026 dataset.
-- 01 All room inventory
SELECT * FROM rooms ORDER BY room_id;
-- 02 Rooms below a price threshold
SELECT room_number,room_type,nightly_rate FROM rooms WHERE nightly_rate <= 3000 ORDER BY nightly_rate,room_number;
-- 03 Guest count by city
SELECT city,COUNT(*) AS guest_count FROM guests GROUP BY city ORDER BY guest_count DESC,city;
-- 04 Booking counts by status
SELECT status,COUNT(*) AS booking_count FROM bookings GROUP BY status ORDER BY status;
-- 05 Guest and room booking details (inner joins)
SELECT b.booking_id,g.guest_name,r.room_number,b.check_in,b.check_out,b.status FROM bookings b JOIN guests g ON b.guest_id=g.guest_id JOIN rooms r ON b.room_id=r.room_id ORDER BY b.booking_id;
-- 06 Guests without any booking (left join)
SELECT g.guest_id,g.guest_name FROM guests g LEFT JOIN bookings b ON g.guest_id=b.guest_id WHERE b.booking_id IS NULL ORDER BY g.guest_id;
-- 07 Room availability for [2026-10-29, 2026-11-02)
SELECT r.room_id,r.room_number,r.room_type FROM rooms r WHERE NOT EXISTS (SELECT 1 FROM bookings b WHERE b.room_id=r.room_id AND b.status<>'Cancelled' AND b.check_in<'2026-11-02' AND b.check_out>'2026-10-29') ORDER BY r.room_id;
-- 08 Non-cancelled booking value by room type
SELECT r.room_type,SUM(b.nights*b.booked_rate) AS booked_value FROM bookings b JOIN rooms r ON r.room_id=b.room_id WHERE b.status<>'Cancelled' GROUP BY r.room_type ORDER BY booked_value DESC;
-- 09 Completed stay value (not necessarily cash collected)
SELECT SUM(nights*booked_rate) AS completed_stay_value FROM bookings WHERE status='Completed';
-- 10 Total cash collected in dataset
SELECT SUM(amount) AS collected_amount FROM payments;
-- 11 Collections by payment method
SELECT method,COUNT(*) AS payment_count,SUM(amount) AS collected_amount FROM payments GROUP BY method ORDER BY collected_amount DESC;
-- 12 Average length of completed stays
SELECT ROUND(AVG(nights),2) AS avg_stay_nights FROM bookings WHERE status='Completed';
-- 13 Repeat guests (HAVING)
SELECT g.guest_id,g.guest_name,COUNT(*) AS booking_count FROM guests g JOIN bookings b ON g.guest_id=b.guest_id WHERE b.status<>'Cancelled' GROUP BY g.guest_id,g.guest_name HAVING COUNT(*)>1 ORDER BY booking_count DESC,g.guest_id;
-- 14 Above-average room rates (scalar subquery)
SELECT room_number,nightly_rate FROM rooms WHERE nightly_rate>(SELECT AVG(nightly_rate) FROM rooms) ORDER BY room_number;
-- 15 Booking balance (view)
SELECT * FROM booking_balance ORDER BY booking_id;
-- 16 Outstanding amounts
SELECT booking_id,booking_value,paid_amount,balance_due FROM booking_balance WHERE balance_due>0 ORDER BY balance_due DESC,booking_id;
-- 17 Payment classification (CASE)
SELECT booking_id,CASE WHEN status='Cancelled' THEN 'Cancelled' WHEN balance_due=0 THEN 'Paid' WHEN paid_amount=0 THEN 'Unpaid' WHEN balance_due>0 THEN 'Partial' ELSE 'Overpaid' END AS payment_status FROM booking_balance ORDER BY booking_id;
-- 18 Guests with confirmed bookings (EXISTS)
SELECT g.guest_id,g.guest_name FROM guests g WHERE EXISTS (SELECT 1 FROM bookings b WHERE b.guest_id=g.guest_id AND b.status='Confirmed') ORDER BY g.guest_id;
-- 19 Monthly booking value by check-in month (not cash receipts)
SELECT SUBSTR(check_in,1,7) AS booking_month,SUM(nights*booked_rate) AS booked_value FROM bookings WHERE status<>'Cancelled' GROUP BY SUBSTR(check_in,1,7) ORDER BY booking_month;
-- 20 Monthly cash collected
SELECT SUBSTR(payment_date,1,7) AS payment_month,SUM(amount) AS cash_collected FROM payments GROUP BY SUBSTR(payment_date,1,7) ORDER BY payment_month;
-- 21 Cancellation percentage
SELECT ROUND(100.0*SUM(CASE WHEN status='Cancelled' THEN 1 ELSE 0 END)/COUNT(*),2) AS cancellation_pct FROM bookings;
-- 22 Top 5 guests by completed stay value (CTE)
WITH spend AS (SELECT guest_id,SUM(nights*booked_rate) AS stay_value FROM bookings WHERE status='Completed' GROUP BY guest_id) SELECT g.guest_name,s.stay_value FROM spend s JOIN guests g ON s.guest_id=g.guest_id ORDER BY s.stay_value DESC,s.guest_id LIMIT 5;
-- 23 Room type ranking (DENSE_RANK)
WITH revenue AS (SELECT r.room_type,SUM(b.nights*b.booked_rate) AS stay_value FROM rooms r JOIN bookings b ON r.room_id=b.room_id WHERE b.status='Completed' GROUP BY r.room_type) SELECT room_type,stay_value,DENSE_RANK() OVER(ORDER BY stay_value DESC) AS revenue_rank FROM revenue ORDER BY revenue_rank,room_type;
-- 24 Running monthly cash total (window SUM)
WITH monthly AS (SELECT SUBSTR(payment_date,1,7) AS payment_month,SUM(amount) AS cash_collected FROM payments GROUP BY SUBSTR(payment_date,1,7)) SELECT payment_month,cash_collected,SUM(cash_collected) OVER(ORDER BY payment_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total FROM monthly ORDER BY payment_month;
-- 25 Previous month with collections (LAG; months with no records omitted)
WITH monthly AS (SELECT SUBSTR(payment_date,1,7) AS payment_month,SUM(amount) AS cash_collected FROM payments GROUP BY SUBSTR(payment_date,1,7)) SELECT payment_month,cash_collected,LAG(cash_collected) OVER(ORDER BY payment_month) AS prior_recorded_month FROM monthly ORDER BY payment_month;
-- 26 Latest booking per guest (ROW_NUMBER)
WITH ranked AS (SELECT booking_id,guest_id,check_in,ROW_NUMBER() OVER(PARTITION BY guest_id ORDER BY check_in DESC,booking_id DESC) AS rn FROM bookings) SELECT guest_id,booking_id,check_in FROM ranked WHERE rn=1 ORDER BY guest_id;
-- 27 Completed room-night occupancy for Jan 2026, 20 rooms x 31 nights
-- Seed stays in January are entirely within January; this simplified query assumes that.
SELECT ROUND(100.0*SUM(nights)/((SELECT COUNT(*) FROM rooms)*31),2) AS occupancy_pct FROM bookings WHERE status='Completed' AND check_in>='2026-01-01' AND check_out<='2026-02-01';
-- 28 Detect overlapping non-cancelled reservations (expected zero rows)
SELECT a.booking_id AS first_booking,b.booking_id AS second_booking FROM bookings a JOIN bookings b ON a.room_id=b.room_id AND a.booking_id<b.booking_id AND a.check_in<b.check_out AND a.check_out>b.check_in WHERE a.status<>'Cancelled' AND b.status<>'Cancelled';
-- 29 Completed bookings not fully paid (expected zero rows)
SELECT booking_id,balance_due FROM booking_balance WHERE status='Completed' AND balance_due<>0;
-- 30 Identify overpayments or payments on cancelled bookings (expected zero rows)
SELECT booking_id,status,paid_amount,balance_due FROM booking_balance WHERE balance_due<0 OR (status='Cancelled' AND paid_amount>0);
