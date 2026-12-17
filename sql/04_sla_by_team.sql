-- Use our database
USE sla_tracker;

-- Query 1: teams with the LOWEST SLA compliance
-- Only teams with at least 100 incidents, because percentages from tiny groups are unreliable
SELECT
    assignment_group,
    COUNT(*)                                     AS total_incidents,
    SUM(sla_met)                                 AS sla_met_count,
    COUNT(*) - SUM(sla_met)                      AS sla_missed_count,
    ROUND(100 * SUM(sla_met) / COUNT(*), 1)      AS sla_compliance_pct
FROM incidents
GROUP BY assignment_group
HAVING COUNT(*) >= 100     -- HAVING filters groups AFTER they are formed
ORDER BY sla_compliance_pct ASC;

-- Query 2: the 10 teams with the MOST missed SLAs (biggest volume of misses)
SELECT
    assignment_group,
    COUNT(*)                                     AS total_incidents,
    COUNT(*) - SUM(sla_met)                      AS sla_missed_count,
    ROUND(100 * SUM(sla_met) / COUNT(*), 1)      AS sla_compliance_pct
FROM incidents
GROUP BY assignment_group
ORDER BY sla_missed_count DESC
LIMIT 10;                  -- show only the first 10 rows