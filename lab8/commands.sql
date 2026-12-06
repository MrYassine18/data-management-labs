-- Lab 8 - Tasks 3, 12, 13, 14
-- Windows, MySQL 8.0.46, client started with --local-infile=1

-- setup
SET GLOBAL local_infile = 1;
SOURCE rlms_perf_schema.sql;
SOURCE load_rlms.sql;
USE rlms_perf;

-- Task 3
CREATE TABLE ReservationTest (
    resId        INT PRIMARY KEY,
    submissionTS TIMESTAMP    NOT NULL,
    plannedStart TIMESTAMP    NOT NULL,
    plannedEnd   TIMESTAMP    NOT NULL,
    purpose      VARCHAR(255) NOT NULL,
    status       VARCHAR(20)  NOT NULL,
    madeByPid    INT          NOT NULL,
    projectCode  VARCHAR(50)  NOT NULL,
    approverPid  INT
);

-- (a) 3 runs, truncate between runs
LOAD DATA LOCAL INFILE 'data/Reservation.csv' INTO TABLE ReservationTest
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
TRUNCATE TABLE ReservationTest;

-- (b) 3 runs, drop the indexes between runs
ALTER TABLE ReservationTest
ADD INDEX (madeByPid), ADD INDEX (projectCode),
ADD INDEX (approverPid),
ADD INDEX (status, plannedStart, plannedEnd);
SHOW INDEXES FROM ReservationTest;
ALTER TABLE ReservationTest DROP INDEX madeByPid, DROP INDEX projectCode,
DROP INDEX approverPid, DROP INDEX status;

-- (c) 3 runs with the indexes in place
TRUNCATE TABLE ReservationTest;
LOAD DATA LOCAL INFILE 'data/Reservation.csv' INTO TABLE ReservationTest
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';

DROP TABLE ReservationTest;

-- before ix_cover: table sizes and W3 baseline
SELECT NAME, ROUND(FILE_SIZE/1048576) AS sizeMB
FROM information_schema.INNODB_TABLESPACES
WHERE NAME LIKE 'rlms_perf/%' ORDER BY FILE_SIZE DESC;

EXPLAIN SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves v ON v.resId = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory l ON l.labId = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01' AND r.plannedStart < '2026-10-01'
GROUP BY l.labId, l.name ORDER BY nReservations DESC;
-- then the same query without EXPLAIN, 3 runs

-- Task 12
CREATE INDEX ix_cover ON Reservation (status, plannedStart, plannedEnd);
ANALYZE TABLE Reservation;

SELECT @@innodb_buffer_pool_size/1048576 AS bufferPoolMB;

-- table_name in lowercase (Windows)
SELECT index_name, ROUND(SUM(stat_value)*16384/1048576) AS sizeMB
FROM mysql.innodb_index_stats
WHERE database_name = 'rlms_perf' AND table_name = 'reservation' AND stat_name = 'size'
GROUP BY index_name;

SET GLOBAL innodb_buffer_pool_dump_at_shutdown = OFF;
-- restart: net stop MySQL80 / net start MySQL80 (admin cmd)
USE rlms_perf;

SELECT COUNT(*) FROM information_schema.INNODB_BUFFER_PAGE WHERE INDEX_NAME = 'ix_cover';

SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01' AND plannedStart < '2026-10-01';

SELECT COUNT(*) FROM information_schema.INNODB_BUFFER_PAGE WHERE INDEX_NAME = 'ix_cover';
-- W2 run twice more (warm)

-- Task 13
-- EXPLAIN W3 again (same query as above), then 3 runs

-- Task 14
EXPLAIN SELECT DISTINCT l.name
FROM Laboratory l
WHERE l.labId IN (
    SELECT u.labId FROM EquipmentUnit u
    WHERE u.serialNo IN (
        SELECT v.serialNo FROM Reserves v
        WHERE v.resId IN (
            SELECT r.resId FROM Reservation r
            WHERE r.status = 'Completed'
              AND r.plannedStart >= '2026-09-01'
              AND r.plannedStart < '2026-10-01')));
SHOW WARNINGS;
-- then W4 without EXPLAIN, 3 runs
