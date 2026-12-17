-- Use our database
USE sla_tracker;

-- Query 1: how many incidents are in the table? (should match the 24,918 from Python)
SELECT COUNT(*) AS total_incidents
FROM incidents;

-- Query 2: how many incidents have no resolved date? (should match the 1,556 from Step 2)
-- IS NULL is how SQL finds empty values; we cannot use = for that
SELECT COUNT(*) AS missing_resolved_at
FROM incidents
WHERE resolved_at IS NULL;

-- Query 3: overall SLA compliance, our first KPI
-- sla_met is 1 or 0, so SUM() counts the incidents that met the SLA
-- Multiplying by 100 and dividing by the total gives a percentage
SELECT
    COUNT(*)                                   AS total_incidents,
    SUM(sla_met)                               AS sla_met_count,
    ROUND(100 * SUM(sla_met) / COUNT(*), 1)    AS sla_compliance_pct
FROM incidents;