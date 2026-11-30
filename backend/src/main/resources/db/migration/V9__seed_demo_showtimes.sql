-- V9: Demo schedule for the next local day.
-- The application stores showtimes in UTC; 03:00 UTC is 10:00 in Vietnam.
-- The guards make this safe for a database that already contains manual data.

SET @demo_date = DATE(DATE_ADD(UTC_TIMESTAMP(), INTERVAL 7 HOUR)) + INTERVAL 1 DAY;

-- Three morning/afternoon/evening options in each of the two demo rooms.
INSERT INTO showtimes
    (movie_id, room_id, starts_at, ends_at, cleanup_minutes, base_price, vip_surcharge, status)
SELECT 1, 1, TIMESTAMP(@demo_date, '03:00:00'), TIMESTAMP(@demo_date, '05:15:00'), 15, 75000, 25000, 'SCHEDULED'
WHERE NOT EXISTS (
    SELECT 1 FROM showtimes
    WHERE movie_id = 1 AND room_id = 1 AND starts_at = TIMESTAMP(@demo_date, '03:00:00')
);

INSERT INTO showtimes
    (movie_id, room_id, starts_at, ends_at, cleanup_minutes, base_price, vip_surcharge, status)
SELECT 2, 1, TIMESTAMP(@demo_date, '07:00:00'), TIMESTAMP(@demo_date, '08:50:00'), 15, 70000, 20000, 'SCHEDULED'
WHERE NOT EXISTS (
    SELECT 1 FROM showtimes
    WHERE movie_id = 2 AND room_id = 1 AND starts_at = TIMESTAMP(@demo_date, '07:00:00')
);

INSERT INTO showtimes
    (movie_id, room_id, starts_at, ends_at, cleanup_minutes, base_price, vip_surcharge, status)
SELECT 5, 1, TIMESTAMP(@demo_date, '12:00:00'), TIMESTAMP(@demo_date, '14:15:00'), 15, 80000, 30000, 'SCHEDULED'
WHERE NOT EXISTS (
    SELECT 1 FROM showtimes
    WHERE movie_id = 5 AND room_id = 1 AND starts_at = TIMESTAMP(@demo_date, '12:00:00')
);

INSERT INTO showtimes
    (movie_id, room_id, starts_at, ends_at, cleanup_minutes, base_price, vip_surcharge, status)
SELECT 1, 2, TIMESTAMP(@demo_date, '03:30:00'), TIMESTAMP(@demo_date, '05:45:00'), 15, 75000, 25000, 'SCHEDULED'
WHERE NOT EXISTS (
    SELECT 1 FROM showtimes
    WHERE movie_id = 1 AND room_id = 2 AND starts_at = TIMESTAMP(@demo_date, '03:30:00')
);

INSERT INTO showtimes
    (movie_id, room_id, starts_at, ends_at, cleanup_minutes, base_price, vip_surcharge, status)
SELECT 5, 2, TIMESTAMP(@demo_date, '07:30:00'), TIMESTAMP(@demo_date, '09:45:00'), 15, 80000, 30000, 'SCHEDULED'
WHERE NOT EXISTS (
    SELECT 1 FROM showtimes
    WHERE movie_id = 5 AND room_id = 2 AND starts_at = TIMESTAMP(@demo_date, '07:30:00')
);

INSERT INTO showtimes
    (movie_id, room_id, starts_at, ends_at, cleanup_minutes, base_price, vip_surcharge, status)
SELECT 2, 2, TIMESTAMP(@demo_date, '12:30:00'), TIMESTAMP(@demo_date, '14:20:00'), 15, 70000, 20000, 'SCHEDULED'
WHERE NOT EXISTS (
    SELECT 1 FROM showtimes
    WHERE movie_id = 2 AND room_id = 2 AND starts_at = TIMESTAMP(@demo_date, '12:30:00')
);

-- Every showtime needs an inventory row for every active physical seat.
INSERT IGNORE INTO showtime_seats (showtime_id, seat_id, status, current_booking_id, hold_expires_at, version)
SELECT s.id, seat.id, 'AVAILABLE', NULL, NULL, 0
FROM showtimes s
JOIN seats seat ON seat.room_id = s.room_id AND seat.status = 'ACTIVE'
WHERE s.starts_at >= TIMESTAMP(@demo_date, '00:00:00')
  AND s.starts_at < TIMESTAMP(@demo_date + INTERVAL 1 DAY, '00:00:00')
  AND s.room_id IN (1, 2);
