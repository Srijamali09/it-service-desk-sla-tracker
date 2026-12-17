-- Use our database
USE sla_tracker;

-- Query 1: the first and last opening dates in the data (gives context for the monthly results)
SELECT
    MIN(opened_at) AS first_opened,
    MAX(opened_at) AS last_opened
FROM incidents;

-- Query 2: SLA compliance by number of reassignments
-- CASE WHEN puts each incident into a group with a readable label
SELECT
    CASE
        WHEN reassignment_count = 0 THEN '0 reassignments'
        WHEN reassignment_count BETWEEN 1 AND 2 THEN '1-2 reassignments'
        WHEN reassignment_count BETWEEN 3 AND 5 THEN '3-5 reassignments'
        ELSE '6 or more reassignments'
    END                                          AS reassignment_group,
    COUNT(*)                                     AS total_incidents,
    SUM(sla_met)                                 AS sla_met_count,
    ROUND(100 * SUM(sla_met) / COUNT(*), 1)      AS sla_compliance_pct
FROM incidents
GROUP BY reassignment_group
ORDER BY MIN(reassignment_count);                -- keeps the groups in a logical order

-- Query 3: SLA compliance for reopened and never-reopened incidents
SELECT
    CASE
        WHEN reopen_count = 0 THEN 'Never reopened'
        ELSE 'Reopened at least once'
    END                                          AS reopen_status,
    COUNT(*)                                     AS total_incidents,
    SUM(sla_met)                                 AS sla_met_count,
    ROUND(100 * SUM(sla_met) / COUNT(*), 1)      AS sla_compliance_pct
FROM incidents
GROUP BY reopen_status;