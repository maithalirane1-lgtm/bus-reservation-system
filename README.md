# RouteNest — Bus Reservation Management System

A PHP 8+, MySQL and Bootstrap 5 college DBMS project for searching bus schedules, reserving seats, simulated payments and administration. It runs locally with XAMPP. Payments are demonstrations only; do not enter real card information.

## Project structure

```text
bus-reservation-system/
  admin/                 Admin login and dashboard modules
  assets/css, assets/js  Styles and browser interactions
  config/                PDO connection and app configuration
  customer/              Profile, bookings, tickets and payment pages
  database/database.sql  Exactly 12 relational tables plus demo data
  docs/                   ERD and project report
  includes/               Shared layout, security and domain functions
  index.php               Public home and bus search
```

Pages use shared PDO helpers and server-side validation. Booking and cancellation are transactional. A unique `(schedule_id, seat_id)` key in `booking_seats` is the final concurrency guard against duplicate reservations.

## Requirements and installation

1. Install XAMPP with PHP 8+ and MySQL/MariaDB.
2. Start **Apache** and **MySQL** in the XAMPP Control Panel.
3. Copy this folder into `C:\xampp\htdocs\bus-reservation-system`.
4. Open `http://localhost/phpmyadmin`, choose **Import**, and import `database/database.sql`. It creates `bus_reservation_system` and exactly 12 tables.
5. Review `config/database.php`. The default XAMPP development connection is `localhost`, database `bus_reservation_system`, user `root`, blank password. Change it for your own installation; never commit real credentials.
6. Visit `http://localhost/bus-reservation-system/`.

## Demo accounts

The SQL seed includes `admin@routenest.test` and `student@routenest.test`, both with password `password`. The sample password hash is PHP's commonly used demo hash. Change these accounts before deploying anywhere public. The seeded schedules are dated relative to the SQL import date.

## Features

- Customer registration, login, profile, trip search, seat selection, booking, simulated Cash/UPI/Card payment, printable ticket, history and eligible cancellation.
- Admin overview, bus/route/schedule/stop/seat management, booking/payment/cancellation/user/review lists, and reports.
- Password hashing, PDO prepared statements, HTML escaping, CSRF tokens, role checks and transaction boundaries.

## Database

The database contains exactly these tables: `users`, `buses`, `bus_types`, `routes`, `bus_stops`, `schedules`, `seats`, `bookings`, `booking_seats`, `payments`, `cancellations`, `reviews`. See [ER diagram](docs/er_diagram.md) and [project report](docs/project_report.md).

## Screenshots

Add screenshots of the running site here before your presentation.

## GitHub from VS Code

1. Open this project folder in VS Code and open **Terminal → New Terminal**.
2. Run `git init` once, then `git add .` and `git commit -m "Build bus reservation system"`.
3. Create an empty GitHub repository. Copy its HTTPS URL, then run `git branch -M main`, `git remote add origin YOUR_REPOSITORY_URL`, and `git push -u origin main`.
4. For later edits, run `git add .`, `git commit -m "Describe the change"`, and `git push`.

Never commit private credentials or real customer data. `.gitignore` excludes local config overrides and environment files.

## Design and safety notes

- Cancellation is allowed at least 24 hours before departure and simulates a full refund.
- A failed payment simulation does not create a booking or collect payment information.
- The admin demo account is seeded for local presentation. This is a learning project, not a production payment or transport system.
