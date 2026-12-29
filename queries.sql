--EventHive
-- Query 1
-- Complete Booking History:
-- Retrieve all booking records, including both confirmed and cancelled reservations,
-- along with attendee details, event information, ticket quantity,
-- original booking amount, and booking status.
-- Display the results in ascending order of booking ID.

SELECT 
b.id as booking_id,
u.name as attendee_name,
e.id as event_id,
e.title as event_title,
b.tickets_booked,
b.total_price,
b.status

from bookings as b
INNER JOIN users u ON b.attendee_id = u.id
INNER JOIN events e ON b.event_id = e.id
ORDER BY b.id ASC;


-- Query 2
-- Unbooked Events:
-- Identify all events that have never been associated with any booking,
-- regardless of booking status, and display their ID, title, and category.
-- Sort the results by event ID in ascending order.

SELECT
e.id as event_id,
e.title,
e.category
FROM events e
where NOT EXISTS (
  select 1
  FROM bookings as b
  where b.event_id = e.id
)
ORDER BY e.id ASC;


-- Query 3
-- Upcoming Tech Events:
-- Retrieve technology-related events scheduled from the specified
-- Dhaka date and time onwards, ensuring that at least one seat
-- remains available. Display the event details in chronological order.

SELECT
id AS event_id,
title,
available_seats,
price

FROM events
WHERE category = 'tech'
AND available_seats > 0
AND date >= TIMESTAMPTZ '2027-02-01 09:00:00+06'
ORDER BY date ASC, id ASC;


-- Query 4
-- Confirmed Booking Performance:
-- Summarize ticket sales and total revenue for events with more
-- than two confirmed bookings. Group results by event identity
-- and rank them by revenue, using event ID as the secondary sort.

SELECT
e.id as event_id,
e.title,
COUNT(b.id) AS confirmed_bookings,
    SUM(b.tickets_booked) AS tickets_sold,
    SUM(b.total_price) AS revenue
FROM events e
INNER JOIN bookings b ON e.id = b.event_id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(b.id) > 2
ORDER BY revenue DESC, e.id ASC;









