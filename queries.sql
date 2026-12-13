SELECT name, monthly_fee, price_per_gb 
FROM tariffs 
WHERE is_active = TRUE;

SELECT device_id, mac_address, device_type, registered_at 
FROM devices;

SELECT full_name, phone_number, balance 
FROM subscribers 
WHERE balance < 100.00;

SELECT session_id, subscriber_id, duration_sec, bytes_downloaded 
FROM sessions 
WHERE duration_sec > 3600;

SELECT s.full_name, s.phone_number, t.name AS tariff_name, s.balance 
FROM subscribers s
JOIN tariffs t ON s.tariff_id = t.tariff_id;

SELECT s.subscriber_id, s.full_name, 
       ROUND(SUM(se.bytes_downloaded + se.bytes_uploaded) / 1073741824.0, 2) AS total_traffic_gb
FROM subscribers s
LEFT JOIN sessions se ON s.subscriber_id = se.subscriber_id
GROUP BY s.subscriber_id, s.full_name;

SELECT s.subscriber_id, s.full_name, 
       SUM(se.bytes_downloaded) AS total_downloaded_bytes
FROM subscribers s
JOIN sessions se ON s.subscriber_id = se.subscriber_id
GROUP BY s.subscriber_id, s.full_name
HAVING SUM(se.bytes_downloaded) > 53687091200;

WITH ap_stats AS (
    SELECT ap.name, ap.location, COUNT(se.session_id) AS session_count
    FROM access_points ap
    JOIN sessions se ON ap.ap_id = se.ap_id
    GROUP BY ap.ap_id, ap.name, ap.location
)
SELECT name, location, session_count 
FROM ap_stats 
ORDER BY session_count DESC 
LIMIT 3;

SELECT s.full_name, s.phone_number, SUM(se.bytes_downloaded) AS downloaded_bytes
FROM subscribers s
JOIN sessions se ON s.subscriber_id = se.subscriber_id
GROUP BY s.subscriber_id, s.full_name, s.phone_number
ORDER BY downloaded_bytes DESC
LIMIT 5;

SELECT s.full_name, d.device_type, ap.name AS ap_name, se.start_time, se.duration_sec
FROM sessions se
JOIN subscribers s ON se.subscriber_id = s.subscriber_id
JOIN devices d ON se.device_id = d.device_id
JOIN access_points ap ON se.ap_id = ap.ap_id
WHERE se.start_time >= '2026-10-01' AND se.start_time < '2026-11-01'
ORDER BY se.start_time DESC;

