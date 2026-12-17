-- Use our database
USE sla_tracker;

-- SLA compliance for each month in which incidents were opened
SELECT
    DATE_FORMAT(opened_at, '%Y-%m')              AS month_opened,        -- turns a date into text like 2016-03
    COUNT(*)                                     AS total_incidents,
    SUM(sla_met)                                 AS sla_met_count,
    COUNT(*) - SUM(sla_met)                      AS sla_missed_count,
    ROUND(100 * SUM(sla_met) / COUNT(*), 1)      AS sla_compliance_pct,
    ROUND(AVG(resolution_hours), 1)              AS avg_resolution_hours
FROM incidents
GROUP BY DATE_FORMAT(opened_at, '%Y-%m')         -- one group per month
ORDER BY month_opened;                           -- oldest month first