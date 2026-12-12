# Entity relationship diagram

```mermaid
erDiagram
  USERS ||--o{ BOOKINGS : places
  USERS ||--o{ REVIEWS : writes
  BUS_TYPES ||--o{ BUSES : classifies
  BUSES ||--o{ SCHEDULES : operates
  BUSES ||--o{ SEATS : contains
  ROUTES ||--o{ SCHEDULES : serves
  ROUTES ||--o{ BUS_STOPS : contains
  SCHEDULES ||--o{ BOOKINGS : receives
  BOOKINGS ||--|{ BOOKING_SEATS : reserves
  SEATS ||--o{ BOOKING_SEATS : assigned
  BOOKINGS ||--o{ PAYMENTS : paid_by
  BOOKINGS ||--o| CANCELLATIONS : may_have
  SCHEDULES ||--o{ BOOKING_SEATS : seat_lock_scope
```

`booking_seats` includes `schedule_id` as a deliberate redundant key: a unique constraint on `(schedule_id, seat_id)` prevents two active bookings from taking the same seat for one departure. Its composite foreign key also ensures the seat assignment belongs to the same schedule as the booking.
