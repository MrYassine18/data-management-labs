-- Part 4 (Tasks 15-18)


USE rlms_perf;

DROP TABLE IF EXISTS ReservationP;

-- Attempt (a): Keep PRIMARY KEY (resId) as in the original table

CREATE TABLE ReservationP (
    resId INT PRIMARY KEY,
    submissionTS TIMESTAMP NOT NULL,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    madeByPid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    approverPid INT
)
PARTITION BY RANGE COLUMNS (plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax    VALUES LESS THAN (MAXVALUE)
);

-- Attempt (b): Fix primary key to (resId, plannedStart), but keep the three foreign keys

CREATE TABLE ReservationP (
    resId INT NOT NULL,
    submissionTS TIMESTAMP NOT NULL,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    madeByPid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    approverPid INT,
    PRIMARY KEY (resId, plannedStart),
    FOREIGN KEY (madeByPid) REFERENCES Person(pid),
    FOREIGN KEY (projectCode) REFERENCES ResearchProject(code),
    FOREIGN KEY (approverPid) REFERENCES Person(pid) ON DELETE SET NULL
)
PARTITION BY RANGE COLUMNS (plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax    VALUES LESS THAN (MAXVALUE)
);

-- Attempt (c): Working version (composite PK + no FKs)
CREATE TABLE ReservationP (
    resId INT NOT NULL,
    submissionTS TIMESTAMP NOT NULL,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    madeByPid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    approverPid INT,
    PRIMARY KEY (resId, plannedStart)
)
PARTITION BY RANGE COLUMNS (plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax    VALUES LESS THAN (MAXVALUE)
);


INSERT INTO ReservationP SELECT * FROM Reservation;

-- Task 16: Partition pruning
EXPLAIN
SELECT COUNT(*)
FROM ReservationP
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Run 3 times in isolation for median:
SELECT COUNT(*)
FROM ReservationP
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- 16 . b) Same range on unpartitioned Reservation (secondary indexes disabled)
EXPLAIN
SELECT COUNT(*)
FROM Reservation IGNORE INDEX (ix_cover)
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Run 3 times in isolation for median:
SELECT COUNT(*)
FROM Reservation IGNORE INDEX (ix_cover)
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- 16. c0) Non-prunable predicate
EXPLAIN
SELECT COUNT(*)
FROM ReservationP
WHERE MONTH(plannedStart) = 9;

-- Task 17:

SELECT PARTITION_NAME, PARTITION_ORDINAL_POSITION, TABLE_ROWS,
       ROUND(DATA_LENGTH / 1048576, 2) AS dataMB
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'rlms_perf'
  AND TABLE_NAME = 'ReservationP'
ORDER BY PARTITION_ORDINAL_POSITION;

ANALYZE TABLE ReservationP;

SELECT PARTITION_NAME, PARTITION_ORDINAL_POSITION, TABLE_ROWS,
       ROUND(DATA_LENGTH / 1048576, 2) AS dataMB
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'rlms_perf'
  AND TABLE_NAME = 'ReservationP'
ORDER BY PARTITION_ORDINAL_POSITION;


-- Task 18: DELETE vs DROP PARTITION

DELETE FROM ReservationP WHERE plannedStart < '2025-04-01';

INSERT INTO ReservationP
SELECT * FROM Reservation WHERE plannedStart < '2025-04-01';

-- 18. B).
ALTER TABLE ReservationP DROP PARTITION p2025q1;