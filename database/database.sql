CREATE DATABASE IF NOT EXISTS bus_reservation_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bus_reservation_system;
SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS reviews, cancellations, payments, booking_seats, bookings, seats, schedules, bus_stops, routes, buses, bus_types, users;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE,
  phone VARCHAR(30) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('customer','admin') NOT NULL DEFAULT 'customer',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE bus_types (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  description VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE buses (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  bus_type_id BIGINT UNSIGNED NOT NULL,
  bus_name VARCHAR(120) NOT NULL,
  bus_number VARCHAR(30) NOT NULL UNIQUE,
  capacity SMALLINT UNSIGNED NOT NULL,
  amenities VARCHAR(255) NULL,
  active TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT fk_buses_type FOREIGN KEY (bus_type_id) REFERENCES bus_types(id)
) ENGINE=InnoDB;

CREATE TABLE routes (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  source_city VARCHAR(100) NOT NULL,
  destination_city VARCHAR(100) NOT NULL,
  distance_km DECIMAL(7,1) NOT NULL,
  active TINYINT(1) NOT NULL DEFAULT 1,
  UNIQUE KEY uq_route_cities (source_city,destination_city),
  CHECK (source_city <> destination_city)
) ENGINE=InnoDB;

CREATE TABLE bus_stops (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  route_id BIGINT UNSIGNED NOT NULL,
  stop_name VARCHAR(120) NOT NULL,
  stop_kind ENUM('boarding','dropping','both') NOT NULL DEFAULT 'both',
  stop_order SMALLINT UNSIGNED NOT NULL,
  stop_time TIME NULL,
  UNIQUE KEY uq_route_stop_order (route_id,stop_order),
  CONSTRAINT fk_stops_route FOREIGN KEY (route_id) REFERENCES routes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE schedules (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  bus_id BIGINT UNSIGNED NOT NULL,
  route_id BIGINT UNSIGNED NOT NULL,
  departure_at DATETIME NOT NULL,
  arrival_at DATETIME NOT NULL,
  fare DECIMAL(10,2) NOT NULL,
  status ENUM('scheduled','cancelled','completed') NOT NULL DEFAULT 'scheduled',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_schedule_search (route_id,departure_at,status),
  CONSTRAINT fk_schedules_bus FOREIGN KEY (bus_id) REFERENCES buses(id),
  CONSTRAINT fk_schedules_route FOREIGN KEY (route_id) REFERENCES routes(id),
  CHECK (arrival_at > departure_at), CHECK (fare >= 0),
  UNIQUE KEY uq_schedule_route_departure (bus_id,route_id,departure_at)
) ENGINE=InnoDB;

CREATE TABLE seats (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  bus_id BIGINT UNSIGNED NOT NULL,
  seat_number VARCHAR(8) NOT NULL,
  seat_class ENUM('standard','premium') NOT NULL DEFAULT 'standard',
  UNIQUE KEY uq_bus_seat (bus_id,seat_number),
  CONSTRAINT fk_seats_bus FOREIGN KEY (bus_id) REFERENCES buses(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE bookings (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  booking_code VARCHAR(24) NOT NULL UNIQUE,
  user_id BIGINT UNSIGNED NOT NULL,
  schedule_id BIGINT UNSIGNED NOT NULL,
  passenger_name VARCHAR(120) NOT NULL,
  passenger_email VARCHAR(190) NOT NULL,
  passenger_phone VARCHAR(30) NOT NULL,
  total_amount DECIMAL(10,2) NOT NULL,
  status ENUM('pending','confirmed','cancelled') NOT NULL DEFAULT 'pending',
  booked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_booking_schedule (id,schedule_id),
  KEY idx_bookings_user_date (user_id,booked_at),
  CONSTRAINT fk_bookings_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_bookings_schedule FOREIGN KEY (schedule_id) REFERENCES schedules(id),
  CHECK (total_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE booking_seats (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  booking_id BIGINT UNSIGNED NOT NULL,
  schedule_id BIGINT UNSIGNED NOT NULL,
  seat_id BIGINT UNSIGNED NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  UNIQUE KEY uq_schedule_seat (schedule_id,seat_id),
  UNIQUE KEY uq_booking_seat (booking_id,seat_id),
  CONSTRAINT fk_bs_booking_schedule FOREIGN KEY (booking_id,schedule_id) REFERENCES bookings(id,schedule_id) ON DELETE CASCADE,
  CONSTRAINT fk_bs_schedule FOREIGN KEY (schedule_id) REFERENCES schedules(id),
  CONSTRAINT fk_bs_seat FOREIGN KEY (seat_id) REFERENCES seats(id),
  CHECK (price >= 0)
) ENGINE=InnoDB;

CREATE TABLE payments (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  booking_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  method ENUM('cash','upi','card') NOT NULL,
  status ENUM('success','failed','refunded') NOT NULL,
  transaction_ref VARCHAR(50) NOT NULL UNIQUE,
  paid_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_payment_status_date(status,paid_at),
  CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id) REFERENCES bookings(id),
  CHECK (amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE cancellations (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  booking_id BIGINT UNSIGNED NOT NULL UNIQUE,
  user_id BIGINT UNSIGNED NOT NULL,
  reason VARCHAR(255) NOT NULL,
  refund_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
  status ENUM('processed','rejected') NOT NULL,
  cancelled_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_cancel_booking FOREIGN KEY (booking_id) REFERENCES bookings(id),
  CONSTRAINT fk_cancel_user FOREIGN KEY (user_id) REFERENCES users(id),
  CHECK (refund_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE reviews (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  schedule_id BIGINT UNSIGNED NOT NULL,
  rating TINYINT UNSIGNED NOT NULL,
  comment VARCHAR(1000) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_schedule_review(user_id,schedule_id),
  CONSTRAINT fk_reviews_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_reviews_schedule FOREIGN KEY (schedule_id) REFERENCES schedules(id),
  CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- Demo account password is Demo123! for both users. Replace before any public deployment.
INSERT INTO users(full_name,email,phone,password_hash,role) VALUES
('RouteNest Administrator','admin@routenest.test','9990000001','$2y$10$92IXUNpkjO0rOQ5by7hxjOeR8Wj0eQz0M4E7V2mOVx9oI9wE4eO9K','admin'),
('Aarav Student','student@routenest.test','9990000002','$2y$10$92IXUNpkjO0rOQ5by7hxjOeR8Wj0eQz0M4E7V2mOVx9oI9wE4eO9K','customer');
INSERT INTO bus_types(name,description) VALUES ('AC Sleeper','Air-conditioned sleeper coach'),('Volvo Seater','Premium air-conditioned seater');
INSERT INTO buses(bus_type_id,bus_name,bus_number,capacity,amenities) VALUES (1,'Coastal Nightliner','KA-01-AB-1001',8,'Wi-Fi, USB charging'),(2,'CityLink Express','KA-01-CD-2002',8,'Water, USB charging');
INSERT INTO routes(source_city,destination_city,distance_km) VALUES ('Bengaluru','Mysuru',145),('Bengaluru','Chennai',350),('Mysuru','Bengaluru',145);
INSERT INTO bus_stops(route_id,stop_name,stop_kind,stop_order,stop_time) VALUES (1,'Bengaluru Satellite Bus Stand','boarding',1,'21:00:00'),(1,'Mysuru Suburban Bus Stand','dropping',2,'23:45:00'),(2,'Bengaluru Shantinagar','boarding',1,'20:30:00'),(2,'Chennai CMBT','dropping',2,'05:30:00'),(3,'Mysuru Suburban Bus Stand','boarding',1,'18:00:00'),(3,'Bengaluru Satellite Bus Stand','dropping',2,'20:45:00');
INSERT INTO schedules(bus_id,route_id,departure_at,arrival_at,fare) VALUES
(1,1,DATE_ADD(CURDATE(),INTERVAL 2 DAY)+INTERVAL 21 HOUR,DATE_ADD(CURDATE(),INTERVAL 2 DAY)+INTERVAL 23 HOUR+INTERVAL 45 MINUTE,650.00),
(2,2,DATE_ADD(CURDATE(),INTERVAL 3 DAY)+INTERVAL 20 HOUR+INTERVAL 30 MINUTE,DATE_ADD(CURDATE(),INTERVAL 4 DAY)+INTERVAL 5 HOUR+INTERVAL 30 MINUTE,1199.00),
(1,3,DATE_ADD(CURDATE(),INTERVAL 3 DAY)+INTERVAL 18 HOUR,DATE_ADD(CURDATE(),INTERVAL 3 DAY)+INTERVAL 20 HOUR+INTERVAL 45 MINUTE,650.00);
INSERT INTO seats(bus_id,seat_number,seat_class) VALUES
(1,'L1','premium'),(1,'L2','premium'),(1,'L3','standard'),(1,'L4','standard'),(1,'U1','premium'),(1,'U2','premium'),(1,'U3','standard'),(1,'U4','standard'),
(2,'A1','premium'),(2,'A2','premium'),(2,'A3','standard'),(2,'A4','standard'),(2,'B1','premium'),(2,'B2','premium'),(2,'B3','standard'),(2,'B4','standard');
