SELECT subscriber_id, full_name, email, status
FROM subscribers;

SELECT tariff_id, tariff_name, monthly_fee, internet_gb, minutes_count, sms_count
FROM tariffs;

SELECT phone_number_id, msisdn, region_name
FROM phone_numbers
WHERE status = 'available';

SELECT sim_card_id, iccid, imsi, status
FROM sim_cards
WHERE status = 'blocked';

SELECT operation_id, operation_type, operation_time, details
FROM operation_history
WHERE operation_time >= '2026-03-01' AND operation_time < '2026-04-01';

SELECT s.full_name, pn.msisdn, sc.iccid, t.tariff_name, na.start_date
FROM number_assignments na
JOIN subscribers s ON s.subscriber_id = na.subscriber_id
JOIN phone_numbers pn ON pn.phone_number_id = na.phone_number_id
JOIN sim_cards sc ON sc.sim_card_id = na.sim_card_id
JOIN tariffs t ON t.tariff_id = na.tariff_id
WHERE na.status = 'active'
ORDER BY s.full_name;

SELECT br.block_id, s.full_name, pn.msisdn, br.reason_text, br.blocked_at, br.unblocked_at, br.status
FROM block_requests br
JOIN number_assignments na ON na.assignment_id = br.assignment_id
JOIN subscribers s ON s.subscriber_id = na.subscriber_id
JOIN phone_numbers pn ON pn.phone_number_id = na.phone_number_id
ORDER BY br.blocked_at DESC;

SELECT status, COUNT(*) AS numbers_count
FROM phone_numbers
GROUP BY status
ORDER BY numbers_count DESC;

SELECT t.tariff_name, COUNT(*) AS active_assignments, SUM(t.monthly_fee) AS expected_monthly_income
FROM number_assignments na
JOIN tariffs t ON t.tariff_id = na.tariff_id
WHERE na.status = 'active'
GROUP BY t.tariff_name
HAVING COUNT(*) > 1
ORDER BY expected_monthly_income DESC;

WITH subscriber_operations AS (
    SELECT s.subscriber_id, s.full_name, COUNT(oh.operation_id) AS operations_count
    FROM subscribers s
    JOIN number_assignments na ON na.subscriber_id = s.subscriber_id
    JOIN operation_history oh ON oh.assignment_id = na.assignment_id
    GROUP BY s.subscriber_id, s.full_name
)
SELECT full_name, operations_count
FROM subscriber_operations
ORDER BY operations_count DESC, full_name
LIMIT 5;
