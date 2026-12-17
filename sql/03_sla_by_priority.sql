-- Use our database
USE sla_tracker;

-- SLA compliance and resolution time for each priority
SELECT
    priority,
    COUNT(*)                                     AS total_incidents,        -- incidents in this priority
    SUM(sla_met)                                 AS sla_met_count,          -- how many met the SLA
    COUNT(*) - SUM(sla_met)                      AS sla_missed_count,       -- how many missed it
    ROUND(100 * SUM(sla_met) / COUNT(*), 1)      AS sla_compliance_pct,     -- percentage that met it
    COUNT(resolution_hours)                      AS incidents_with_time,    -- COUNT(column) skips empty values
    ROUND(AVG(resolution_hours), 1)              AS avg_resolution_hours    -- AVG also skips empty values
FROM incidents
GROUP BY priority      -- make one group (one row of results) per priority
ORDER BY priority;     -- sort the results by priority