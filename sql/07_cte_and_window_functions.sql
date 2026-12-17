-- Use our database
USE sla_tracker;

-- Query 1: month-over-month change in SLA compliance
-- The CTE (WITH ... AS) first builds a small monthly table
-- HAVING keeps only the main months, because the tiny months are not reliable
WITH monthly AS (
    SELECT
        DATE_FORMAT(opened_at, '%Y-%m')          AS month_opened,
        COUNT(*)                                 AS total_incidents,
        ROUND(100 * SUM(sla_met) / COUNT(*), 1)  AS sla_compliance_pct
    FROM incidents
    GROUP BY DATE_FORMAT(opened_at, '%Y-%m')
    HAVING COUNT(*) >= 1000
)
SELECT
    month_opened,
    total_incidents,
    sla_compliance_pct,
    -- LAG looks at the previous row in the order we give it
    LAG(sla_compliance_pct) OVER (ORDER BY month_opened)                        AS previous_month_pct,
    ROUND(sla_compliance_pct - LAG(sla_compliance_pct) OVER (ORDER BY month_opened), 1) AS change_in_points
FROM monthly
ORDER BY month_opened;

-- Query 2: rank the teams two ways: by number of misses and by worst rate
WITH team_stats AS (
    SELECT
        assignment_group,
        COUNT(*)                                 AS total_incidents,
        COUNT(*) - SUM(sla_met)                  AS sla_missed_count,
        ROUND(100 * SUM(sla_met) / COUNT(*), 1)  AS sla_compliance_pct
    FROM incidents
    GROUP BY assignment_group
    HAVING COUNT(*) >= 100
)
SELECT
    assignment_group,
    total_incidents,
    sla_missed_count,
    sla_compliance_pct,
    -- RANK numbers the rows: 1 = the most misses
    RANK() OVER (ORDER BY sla_missed_count DESC)  AS rank_by_misses,
    -- 1 = the lowest compliance
    RANK() OVER (ORDER BY sla_compliance_pct ASC) AS rank_by_worst_rate
FROM team_stats
ORDER BY rank_by_misses
LIMIT 10;