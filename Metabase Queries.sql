-- 1. Total tickets (Number)
SELECT COUNT(*) AS total_tickets FROM support_metrics;

-- 2. Open tickets (Number)
SELECT COUNT(*) AS open_tickets FROM support_metrics WHERE status = 'Open';

-- 3. SLA compliance (%) (Number)
SELECT ROUND(100.0 * SUM(CASE WHEN sla_result = 'Met' THEN 1 ELSE 0 END)
    / NULLIF(COUNT(*), 0), 1) AS sla_met_pct
FROM support_metrics WHERE status = 'Resolved';

-- 4. Average resolution hours (Number)
SELECT ROUND(AVG(resolution_hours), 1) AS avg_hours FROM support_metrics WHERE status = 'Resolved';

-- 5. Monthly ticket volume (Line)
SELECT SUBSTR(created_date, 1, 7) AS month, COUNT(*) AS tickets
FROM support_metrics GROUP BY SUBSTR(created_date, 1, 7) ORDER BY month;

-- 6. SLA by team (Bar)
SELECT team, ROUND(100.0 * SUM(CASE WHEN sla_result = 'Met' THEN 1 ELSE 0 END)
    / NULLIF(COUNT(*), 0), 1) AS sla_met_pct
FROM support_metrics WHERE status = 'Resolved'
GROUP BY team ORDER BY sla_met_pct;

-- 7. Ticket status (Pie)
SELECT status, COUNT(*) AS tickets FROM support_metrics
GROUP BY status ORDER BY tickets DESC;

-- 8. Missed SLA by priority (Bar)
SELECT priority, COUNT(*) AS missed_tickets FROM support_metrics
WHERE sla_result = 'Missed' GROUP BY priority ORDER BY missed_tickets DESC;
