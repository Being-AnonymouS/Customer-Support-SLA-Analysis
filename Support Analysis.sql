USE customer_support;

-- Join: ticket and SLA target
SELECT t.ticket_id, t.priority, t.resolution_hours, s.sla_hours
FROM tickets t JOIN sla_targets s ON t.priority = s.priority
WHERE t.status = 'Resolved' ORDER BY t.ticket_id LIMIT 10;

-- CTE: team performance
WITH team_summary AS (
    SELECT team, COUNT(*) AS resolved_tickets,
        SUM(CASE WHEN sla_result = 'Missed' THEN 1 ELSE 0 END) AS missed_tickets,
        ROUND(AVG(resolution_hours), 1) AS avg_hours
    FROM support_metrics WHERE status = 'Resolved'
    GROUP BY team
)
SELECT *, ROUND(100.0 * missed_tickets / resolved_tickets, 1) AS missed_pct
FROM team_summary ORDER BY missed_pct DESC;

-- Open backlog by team
SELECT team, COUNT(*) AS open_tickets
FROM support_metrics WHERE status = 'Open'
GROUP BY team ORDER BY open_tickets DESC;

-- Total tickets
SELECT COUNT(*) AS total_tickets FROM support_metrics;

-- Open tickets
SELECT COUNT(*) AS open_tickets FROM support_metrics WHERE status = 'Open';

-- SLA compliance (%)
SELECT ROUND(100.0 * SUM(CASE WHEN sla_result = 'Met' THEN 1 ELSE 0 END)
    / NULLIF(COUNT(*), 0), 1) AS sla_met_pct
FROM support_metrics WHERE status = 'Resolved';

-- Average resolution hours
SELECT ROUND(AVG(resolution_hours), 1) AS avg_hours FROM support_metrics WHERE status = 'Resolved';

-- Monthly ticket volume
SELECT SUBSTR(created_date, 1, 7) AS month, COUNT(*) AS tickets
FROM support_metrics GROUP BY SUBSTR(created_date, 1, 7) ORDER BY month;

-- SLA by team
SELECT team, ROUND(100.0 * SUM(CASE WHEN sla_result = 'Met' THEN 1 ELSE 0 END)
    / NULLIF(COUNT(*), 0), 1) AS sla_met_pct
FROM support_metrics WHERE status = 'Resolved'
GROUP BY team ORDER BY sla_met_pct;

-- Ticket status
SELECT status, COUNT(*) AS tickets FROM support_metrics
GROUP BY status ORDER BY tickets DESC;

-- Missed SLA by priority
SELECT priority, COUNT(*) AS missed_tickets FROM support_metrics
WHERE sla_result = 'Missed' GROUP BY priority ORDER BY missed_tickets DESC;