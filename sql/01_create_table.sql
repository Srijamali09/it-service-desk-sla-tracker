-- Create a database, which is a container for our tables
CREATE DATABASE IF NOT EXISTS sla_tracker;

-- Tell MySQL to use that database for the commands below
USE sla_tracker;

-- Create the table. Each line is: column name, then the type of data it holds
CREATE TABLE IF NOT EXISTS incidents (
    incident_id        VARCHAR(20) PRIMARY KEY,  -- unique ID of the ticket; no two rows can share it
    incident_state     VARCHAR(50),              -- text, up to 50 characters
    priority           VARCHAR(50),
    impact             VARCHAR(50),
    urgency            VARCHAR(50),
    category           VARCHAR(50),
    subcategory        VARCHAR(50),
    contact_type       VARCHAR(50),
    assignment_group   VARCHAR(50),
    reassignment_count INT,                      -- whole number
    reopen_count       INT,
    sys_mod_count      INT,
    opened_at          DATETIME,                 -- date and time
    resolved_at        DATETIME NULL,            -- NULL means "may be empty"
    closed_at          DATETIME,
    resolution_hours   DECIMAL(10,2) NULL,       -- number with 2 decimal places, may be empty
    sla_met            TINYINT                   -- small whole number: 1 = met, 0 = missed
);

SELECT table_name, create_time
FROM information_schema.tables
WHERE table_schema = 'sla_tracker';