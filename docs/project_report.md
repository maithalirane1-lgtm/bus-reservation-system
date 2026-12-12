# Bus Reservation Management System — Project Report

## 1. Introduction

RouteNest is a college DBMS project that demonstrates searching bus trips, reserving seats, recording simulated payments and administering transport data. It uses PHP with PDO, MySQL, sessions, HTML, CSS, JavaScript and Bootstrap.

## 2. Problem statement

Manual bus reservations can make it difficult to see available seats, maintain booking records and prepare reports. This project models a centralized reservation workflow with related data stored in a relational database.

## 3. Objectives

- Search scheduled trips by cities and date.
- Register and authenticate customers safely.
- Reserve seats without allowing duplicate assignments.
- Maintain booking, payment, cancellation and review records.
- Provide administrators with management pages and summary reports.
- Demonstrate relational constraints and database transactions.

## 4. Scope

The system supports local demonstration data and simulated Cash, UPI and Card payments. It does not connect to real operators or a payment provider. It does not store card numbers.

## 5. Existing and proposed systems

An existing manual process may use calls, paper lists or separate spreadsheets. The proposed system stores buses, routes, schedules, seats and reservations centrally, checks availability during booking and presents customers and administrators with role-specific screens.

## 6. Requirements

### Hardware

- A computer capable of running XAMPP and a modern browser.
- 4 GB RAM recommended for local development.

### Software

- Windows, macOS or Linux; XAMPP with PHP 8+ and MySQL/MariaDB; VS Code; a modern browser; optional Git.

### Functional

Registration/login/logout, profile updates, route/date search, schedule details, seat selection, passenger information, simulated payment, ticket printing, booking/payment history, cancellation, reviews, and admin bus/route/schedule/stop management, record views and reports.

### Non-functional

Responsive layout, prepared SQL statements, server-side validation, escaped output, password hashing, CSRF tokens, session role checks, referential integrity and transaction-safe booking.

## 7. Database design: exactly 12 tables

1. **users** — customer and admin identities, unique email, password hash and role.
2. **buses** — vehicle name, number, capacity, amenities and bus type.
3. **bus_types** — named bus classes such as sleeper or seater.
4. **routes** — source, destination and distance.
5. **bus_stops** — ordered boarding/dropping stops attached to a route.
6. **schedules** — bus and route departure, arrival, fare and status.
7. **seats** — seat labels and class per bus.
8. **bookings** — customer, schedule, passenger contact, total and status.
9. **booking_seats** — seat assignments, price and schedule scope. A unique `(schedule_id, seat_id)` key guards against duplicate bookings.
10. **payments** — simulated payment method, amount, outcome and reference.
11. **cancellations** — cancellation reason, simulated refund and status.
12. **reviews** — one rating/comment per customer and schedule.

Primary and foreign keys keep records connected. Search indexes cover route/date and user booking history. `booking_seats.schedule_id` repeats the booking schedule intentionally to support a composite foreign key and the per-schedule seat uniqueness rule.

## 8. ER diagram

See [er_diagram.md](er_diagram.md) for a Mermaid diagram covering all twelve entities.

## 9. Data flow diagrams

### Level 0

```mermaid
flowchart LR
  Customer -->|search, account, booking, payment choice| System[RouteNest Reservation System]
  System -->|schedules, ticket, history| Customer
  Admin -->|bus, route, schedule administration| System
  System -->|reports and reservation records| Admin
  System <--> DB[(12-table MySQL database)]
```

### Level 1

```mermaid
flowchart LR
  C[Customer] --> P1[1. Account and authentication]
  C --> P2[2. Search trips and select seats]
  P2 --> P3[3. Validate and reserve]
  P3 --> P4[4. Simulate payment and issue ticket]
  C --> P5[5. History, cancellation and review]
  A[Admin] --> P6[6. Manage transport data and reports]
  P1 <--> D1[(users)]
  P2 <--> D2[(routes, buses, bus types, schedules, stops, seats)]
  P3 <--> D3[(bookings, booking seats)]
  P4 <--> D4[(payments)]
  P5 <--> D5[(cancellations, reviews)]
  P6 <--> D2
  P6 <--> D3
  P6 <--> D4
```

## 10. Use case diagram

```mermaid
flowchart LR
  Customer([Customer]) --> U1[Register or sign in]
  Customer --> U2[Search and view schedules]
  Customer --> U3[Select seats and book]
  Customer --> U4[Pay with simulation]
  Customer --> U5[Print ticket and view history]
  Customer --> U6[Cancel or review a trip]
  Admin([Admin]) --> A1[Manage buses, routes, stops and schedules]
  Admin --> A2[Review users, bookings, payments and cancellations]
  Admin --> A3[Read customer reviews and generate reports]
```

## 11. Transaction management

Booking uses PDO `beginTransaction()`, locks the schedule row with `SELECT ... FOR UPDATE`, verifies selected seat IDs belong to that bus, checks current reservations again, inserts the booking and seat assignments, records payment and commits. Any exception rolls the work back. The unique schedule/seat key is a database-level last line of protection.

Cancellation starts a transaction, locks and checks the customer's booking and 24-hour cutoff, records the cancellation/refund, changes booking and payment status, deletes active seat assignments to release seats, then commits. Exceptions roll back all changes.

## 12. Normalization

The schema separates independent entities. User data is stored once in `users`; bus class details live in `bus_types`; route stops are rows in `bus_stops`; a schedule connects a bus and route; bookings connect users and schedules; the many-to-many seat allocation is represented by `booking_seats`; payments and cancellations have their own rows. This removes repeated descriptive data and supports referential integrity. `booking_seats.schedule_id` is a controlled redundant key needed for a unique seat-per-departure constraint.

## 13. Example SQL used

```sql
-- Search an active route schedule on one travel date
SELECT s.id, b.bus_name, s.departure_at, s.arrival_at, s.fare
FROM schedules s JOIN buses b ON b.id=s.bus_id
JOIN routes r ON r.id=s.route_id
WHERE r.source_city=? AND r.destination_city=?
  AND DATE(s.departure_at)=? AND s.status='scheduled';

-- Count seats already assigned to confirmed reservations
SELECT COUNT(*) FROM booking_seats bs
JOIN bookings b ON b.id=bs.booking_id
WHERE bs.schedule_id=? AND b.status='confirmed';
```

## 14. Testing and sample cases

Run these manually after importing the seed in XAMPP:

| Case | Action | Expected result |
|---|---|---|
| Register | Submit valid customer details | Account created; password stored as hash |
| Duplicate email | Register same email again | Friendly validation message |
| Search | Search seeded route/date | Matching schedules shown |
| Invalid search | Use same source and destination | Search rejected |
| Successful booking | Choose free seats and simulated success | Booking, seats and payment commit; ticket shown |
| Payment failure | Choose simulation failure | No booking is written |
| Duplicate seat race | Two sessions attempt same schedule seat | One succeeds; other fails safely |
| Cancellation cutoff | Cancel more than 24 hours before departure | Cancellation and refund simulation recorded; seats released |
| Too-late cancellation | Attempt inside 24 hours | Cancellation rejected |
| Access control | Customer opens admin URL | HTTP 403 / admin access required |
| CSRF | Submit altered or missing token | Request rejected |

## 15. Conclusion

The project demonstrates a complete database-backed bus reservation workflow with role separation, relational constraints and transactional booking behavior.

## 16. Future enhancements

Add a verified payment provider, email notifications, operator APIs, audit logs, multilingual accessibility improvements, stronger account recovery, and automated integration tests after deployment configuration is established.
