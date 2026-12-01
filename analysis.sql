-- Customer Support Ticket Analysis
-- Table: support_tickets (loaded from support_tickets.csv)
-- Works in SQLite / MySQL / PostgreSQL with minor changes

-- Q1. Overall KPIs
SELECT
    COUNT(*)                                   AS total_tickets,
    ROUND(AVG(first_response_min), 1)          AS avg_first_response_min,
    ROUND(AVG(resolution_hrs), 1)              AS avg_resolution_hrs,
    ROUND(AVG(csat), 2)                        AS avg_csat,
    ROUND(100.0 * SUM(reopened) / COUNT(*), 1) AS reopen_rate_pct
FROM support_tickets;

-- Q2. Which issue category drives the most tickets and the lowest CSAT?
SELECT
    category,
    COUNT(*)                                   AS tickets,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM support_tickets), 1) AS share_pct,
    ROUND(AVG(resolution_hrs), 1)              AS avg_resolution_hrs,
    ROUND(AVG(csat), 2)                        AS avg_csat,
    ROUND(100.0 * SUM(reopened) / COUNT(*), 1) AS reopen_rate_pct
FROM support_tickets
GROUP BY category
ORDER BY tickets DESC;

-- Q3. Channel performance
SELECT
    channel,
    COUNT(*)                          AS tickets,
    ROUND(AVG(first_response_min), 1) AS avg_first_response_min,
    ROUND(AVG(csat), 2)               AS avg_csat
FROM support_tickets
GROUP BY channel
ORDER BY tickets DESC;

-- Q4. Agent scorecard (rank agents by average resolution time)
SELECT
    agent_id,
    COUNT(*)                                     AS tickets,
    ROUND(AVG(resolution_hrs), 1)                AS avg_resolution_hrs,
    ROUND(AVG(csat), 2)                          AS avg_csat,
    RANK() OVER (ORDER BY AVG(resolution_hrs))   AS speed_rank
FROM support_tickets
GROUP BY agent_id
ORDER BY speed_rank;

-- Q5. Monthly trend
SELECT
    SUBSTR(created_date, 1, 7)    AS month,
    COUNT(*)                      AS tickets,
    ROUND(AVG(csat), 2)           AS avg_csat
FROM support_tickets
GROUP BY month
ORDER BY month;

-- Q6. CSAT by resolution-time bucket (does slow resolution hurt CSAT?)
SELECT
    CASE
        WHEN resolution_hrs <= 4  THEN '1) 0-4 hrs'
        WHEN resolution_hrs <= 24 THEN '2) 4-24 hrs'
        WHEN resolution_hrs <= 48 THEN '3) 24-48 hrs'
        ELSE '4) 48+ hrs'
    END                 AS resolution_bucket,
    COUNT(*)            AS tickets,
    ROUND(AVG(csat), 2) AS avg_csat
FROM support_tickets
GROUP BY resolution_bucket
ORDER BY resolution_bucket;

-- Q7. City x Category hotspots (top 5 combinations by volume)
SELECT city, category, COUNT(*) AS tickets
FROM support_tickets
GROUP BY city, category
ORDER BY tickets DESC
LIMIT 5;
