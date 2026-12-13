# SQL interview preparation

Use the project to practice, not as a memorized script. Explain what you have personally implemented and tested, and disclose assistance where required.

1. **What problem does this project solve?** It organizes guests, rooms, reservations and payments, and answers questions about availability, outstanding balances and collections.
2. **Why four tables?** Each represents a different entity; separating them avoids repeatedly storing guest and room details in every booking. Payments are separate because one booking can have several payments.
3. **What are primary and foreign keys?** A primary key uniquely identifies a row. A foreign key ensures a referenced parent exists. For example, bookings.room_id references rooms.room_id.
4. **How do you prevent double booking?** Query 7 detects conflicts using date overlap, and query 28 audits existing overlaps. The database does not yet enforce overlap prevention on writes. A production solution would lock the room row and perform the conflict check and insert in one transaction.
5. **Why use NOT EXISTS for availability?** It returns rooms for which no conflicting non-cancelled reservation exists. Back-to-back reservations are allowed because checkout is exclusive.
6. **INNER JOIN vs LEFT JOIN?** Query 5 returns matched bookings, guests and rooms. Query 6 retains all guests and finds those without a booking using a NULL check.
7. **How do split payments work?** Multiple rows reference the same booking ID. The balance view uses SUM and GROUP BY to aggregate payments without double counting the booking amount.
8. **Why COALESCE?** SUM over an unmatched LEFT JOIN is NULL; COALESCE converts it to zero for bookings without payments.
9. **WHERE vs HAVING?** WHERE filters rows before grouping; HAVING filters groups after aggregation. Query 13 finds guests with more than one non-cancelled booking.
10. **What is a CTE?** A named query result scoped to one statement. Query 22 first calculates spend per guest, then joins guest names and selects the top five.
11. **What is a window function?** It computes over a group of rows without collapsing them. Query 26 uses ROW_NUMBER to select each guest's latest booking. A secondary booking-ID sort makes ties deterministic.
12. **DENSE_RANK vs ROW_NUMBER?** DENSE_RANK assigns the same rank to ties without gaps; ROW_NUMBER assigns distinct row numbers. Query 23 ranks room types by completed stay value.
13. **Why indexes?** The room/date index supports room-based conflict checks, while guest and payment booking indexes support joins. They cost storage and write overhead. No speed improvement was benchmarked.
14. **What is a view?** A saved query, not generally a stored snapshot. booking_balance centralizes calculation of charges, payments and outstanding amount.
15. **Why separate booked_rate from nightly_rate?** The price charged at booking time should not change if the room's current price changes later.
16. **How do you calculate occupancy?** Occupied room-nights divided by available room-nights. Query 27 is a simplified example with 20 rooms and 31 January nights; partial-month stays would require date clipping.
17. **What is a transaction?** A group of operations treated as one unit. The CRUD demo rolls back temporary changes. For a real booking operation, commit only after validation succeeds.
18. **What did you test?** The supplied SQLite smoke test checks four row counts, foreign-key consistency, stay duration, all 30 analytical queries, overlap and payment anomalies and CRUD rollback. MySQL server execution must be verified separately.
19. **How would you improve the database?** Add transactional availability enforcement, date consistency constraints, refunds, booking history, roles and audit logging. These are future improvements, not existing features.
20. **Why synthetic data?** It makes demonstrations reproducible without exposing real customer information or claiming real-world business results.

## Hands-on practice before the interview

- Run the schema and seeds; inspect each table and explain each field.
- Write queries 5, 7, 13, 16 and 26 from scratch without copying.
- Change the date range in query 7 and predict the result.
- Add a temporary partial payment in a transaction and check the balance view; roll back.
- Intentionally insert a reservation with a nonexistent guest ID and observe the foreign-key error in a test database.
- Explain why an index is not a guarantee of faster performance and use MySQL EXPLAIN after setting up MySQL.
