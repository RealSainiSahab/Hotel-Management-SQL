-- Hotel Management SQL | MySQL 8.0.16+ / SQLite 3.25+ (portable subset)
-- Run on a new, empty database. IDs are assigned explicitly for reproducibility.
CREATE TABLE guests (
  guest_id INTEGER PRIMARY KEY,
  guest_name VARCHAR(100) NOT NULL,
  city VARCHAR(60) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE
);
CREATE TABLE rooms (
  room_id INTEGER PRIMARY KEY,
  room_number VARCHAR(10) NOT NULL UNIQUE,
  room_type VARCHAR(20) NOT NULL CHECK (room_type IN ('Standard','Deluxe','Suite')),
  nightly_rate DECIMAL(10,2) NOT NULL CHECK (nightly_rate > 0)
);
CREATE TABLE bookings (
  booking_id INTEGER PRIMARY KEY,
  guest_id INTEGER NOT NULL,
  room_id INTEGER NOT NULL,
  check_in DATE NOT NULL,
  check_out DATE NOT NULL,
  nights INTEGER NOT NULL CHECK (nights > 0),
  booked_rate DECIMAL(10,2) NOT NULL CHECK (booked_rate > 0),
  status VARCHAR(20) NOT NULL CHECK (status IN ('Confirmed','Completed','Cancelled')),
  CHECK (check_out > check_in),
  FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
  FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);
CREATE TABLE payments (
  payment_id INTEGER PRIMARY KEY,
  booking_id INTEGER NOT NULL,
  payment_date DATE NOT NULL,
  amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
  method VARCHAR(20) NOT NULL CHECK (method IN ('UPI','Card','Cash')),
  FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);
CREATE INDEX idx_booking_room_dates ON bookings(room_id, check_in, check_out);
CREATE INDEX idx_booking_guest ON bookings(guest_id);
CREATE INDEX idx_payment_booking ON payments(booking_id);
CREATE VIEW booking_balance AS
SELECT b.booking_id, b.guest_id, b.room_id, b.status,
       CASE WHEN b.status = 'Cancelled' THEN 0 ELSE b.nights * b.booked_rate END AS booking_value,
       COALESCE(SUM(p.amount),0) AS paid_amount,
       CASE WHEN b.status = 'Cancelled' THEN 0 ELSE b.nights * b.booked_rate END - COALESCE(SUM(p.amount),0) AS balance_due
FROM bookings b LEFT JOIN payments p ON b.booking_id = p.booking_id
GROUP BY b.booking_id,b.guest_id,b.room_id,b.status,b.nights,b.booked_rate;
