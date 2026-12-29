# EventHive --- Event Management & Ticket Booking Database

> **PostgreSQL database project**\
> EventHive models event organizers, events, and ticket bookings. It
> keeps booking history, tracks seat availability, and reports ticket
> sales and revenue.

------------------------------------------------------------------------

## Project Overview

EventHive is a relational database project for an event-management and
ticket-booking platform.

The database contains three main tables:

-   **Users** --- platform accounts with attendee or organizer roles.
-   **Events** --- events created by organizers, with schedules,
    locations, capacity, and ticket prices.
-   **Bookings** --- records connecting users to events, including
    ticket quantities, booking totals, and status.

The project demonstrates relational database design and PostgreSQL
querying through primary keys, foreign keys, constraints, joins,
existence checks, filtering, and aggregation.

## Database Design

### 1. Users

The `users` table stores platform accounts.

  Column         Purpose
  -------------- -----------------------------------
  `id`           Primary key identifying each user
  `name`         User's name
  `email`        Unique email address
  `password`     Hashed password
  `role`         `attendee` or `organizer`
  `created_at`   Account creation timestamp
  `updated_at`   Most recent row update timestamp

**Rules** - Every listed field is required. - Email addresses must be
unique. - The role is either `attendee` or `organizer`; the default is
`attendee`. - Both roles can book tickets. - An organizer can book
tickets only for events organized by someone else.

### 2. Events

The `events` table stores events listed on the platform.

  Column              Purpose
  ------------------- ------------------------------------------------
  `id`                Primary key identifying each event
  `title`             Event title; titles do not need to be unique
  `description`       Description of the event
  `category`          Event category
  `date`              Event date and time
  `location`          Event location
  `total_seats`       Total event capacity
  `available_seats`   Number of seats currently available
  `price`             Price per ticket, stored to two decimal places
  `organizer_id`      Foreign key referencing `users.id`
  `created_at`        Event creation timestamp
  `updated_at`        Most recent row update timestamp

**Rules** - Each event belongs to one organizer. - `total_seats` must be
greater than zero. - `available_seats` must be between zero and
`total_seats`, inclusive. - A new event starts with all seats
available. - Ticket price can be zero but cannot be negative. -
Different events may have the same title.

### 3. Bookings

The `bookings` table stores ticket-booking records and connects users
with events.

  Column             Purpose
  ------------------ --------------------------------------
  `id`               Primary key identifying each booking
  `event_id`         Foreign key referencing `events.id`
  `attendee_id`      Foreign key referencing `users.id`
  `tickets_booked`   Number of tickets in the booking
  `total_price`      Booking total saved at booking time
  `status`           `confirmed` or `cancelled`
  `created_at`       Booking creation timestamp
  `updated_at`       Most recent row update timestamp

**Rules** - Each booking belongs to one user and one event. - A booking
must reserve at least one ticket. - A user may book the same event more
than once. - A booking starts as `confirmed` and may later become
`cancelled`. - These are the only permitted booking statuses. - A
confirmed booking reduces the event's available seats. - A booking must
be rejected when the event does not have enough available seats. -
Cancelling a booking restores its seats but keeps the booking record. -
Cancelled bookings are excluded from ticket-sales and revenue totals. -
`total_price` uses the ticket price at the time of booking. Later
event-price changes do not alter existing booking totals.

## Table Relationships

  -------------------------------------------------------------------------
  Relationship                 Forward              Reverse Meaning
  --------------- -------------------- -------------------- ---------------
  User organizes                   1:N                  N:1 One organizer
  events                                                    can create zero
                                                            or more events.
                                                            Each event has
                                                            one organizer.

  User makes                       1:N                  N:1 One user can
  bookings                                                  make zero or
                                                            more bookings.
                                                            Each booking
                                                            belongs to one
                                                            user.

  Event receives                   1:N                  N:1 One event can
  bookings                                                  receive zero or
                                                            more bookings.
                                                            Each booking is
                                                            for one event.
  -------------------------------------------------------------------------

**Attendance is M:N:** a user can attend multiple events, and an event
can have multiple attendees. The `bookings` table implements this
relationship through `attendee_id` and `event_id`. The
organizer-to-event relationship is separate.

## Entity Relationship Diagram (ERD)

The EventHive ERD shows the three tables, their columns, primary keys,
foreign keys, and relationships.

[View the EventHive ERD in
drawSQL](https://drawsql.app/teams/omor-faruk/diagrams/eventhive)

## SQL Queries

The four required PostgreSQL queries are in `queries.sql`. Their output
column names and ordering follow the assignment requirements.

### Query 1 --- Booking History (`INNER JOIN`)

**Purpose:** Return every booking, including cancelled bookings, with
the attendee's name and event details.

**How it works:** `bookings` is joined to `users` through `attendee_id`
and to `events` through `event_id`. The query returns the booking ID,
attendee name, event ID, event title, ticket quantity, original booking
total, and status. Results are ordered by booking ID ascending.

### Query 2 --- Events with No Booking History (`NOT EXISTS`)

**Purpose:** Find events that have never had a booking.

**How it works:** For each event, the subquery checks whether any
booking references that event. `NOT EXISTS` returns only events with no
matching booking. An event with cancelled bookings still has booking
history.

### Query 3 --- Available Tech Events (`WHERE`, `AND`, `ORDER BY`)

**Purpose:** Find tech events with at least one available seat that
start on or after **1 February 2027 at 09:00 Dhaka time**.

**How it works:** The query filters for the `tech` category, requires
`available_seats` to be greater than zero, and applies the fixed
timestamp cutoff. Results are ordered by event date and then event ID,
both ascending.

### Query 4 --- Ticket Sales and Revenue (`WHERE`, `GROUP BY`, `HAVING`, `COUNT`, `SUM`)

**Purpose:** Report events with more than two confirmed bookings,
including confirmed booking count, tickets sold, and revenue.

**How it works:** `WHERE` includes only confirmed bookings. `GROUP BY`
groups by event ID and title, keeping events with identical titles
separate. `COUNT` calculates confirmed bookings, while `SUM` calculates
tickets sold and revenue. `HAVING` keeps groups with more than two
confirmed bookings. Results are ordered by revenue descending and event
ID ascending.

## Sample Data and Testing

The assignment's sample dataset can be used to test the database and all
four queries.

  Table          Expected sample rows
  ------------ ----------------------
  `users`                           5
  `events`                          7
  `bookings`                       15

The sample data includes confirmed and cancelled bookings, an event with
no booking history, an event with only cancelled booking history, events
sharing the same title, and a historical booking total that differs from
the event's current ticket price.

Run the queries against the sample data and compare the output column
names, values, and row order with the assignment's expected results.

## Project Files

-   `README.md` --- project overview, database design, relationships,
    and query explanations.
-   `queries.sql` --- the four required PostgreSQL queries.
-   `sample_data.sql` --- optional sample records for local testing, if
    included in the submission.

## Viva Video

**Video submission link:** *To be added after recording.*

The viva video link will be added here after the recording has been
completed and uploaded.

## Conclusion

EventHive demonstrates how a ticket-booking platform can be represented
using a relational database. Its three-table design connects users,
events, and bookings while preserving booking history and event-specific
ticket totals. The four SQL queries demonstrate how PostgreSQL can
retrieve booking details, identify events without booking history,
filter available tech events, and summarize confirmed ticket sales and
revenue.
