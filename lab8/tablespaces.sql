
-- tablespaces.sql -- Lab 8: Part 5 (Tasks 19-21)


USE rlms_perf;

-- Task 19: File-per-table, partition .ibd files & index disk cost

SHOW VARIABLES LIKE 'innodb_file_per_table';

SELECT FILE_NAME
FROM information_schema.FILES
WHERE FILE_NAME LIKE '%rlms_perf%'
ORDER BY FILE_NAME;

SELECT NAME, ROUND(FILE_SIZE / 1048576) AS sizeMB
FROM information_schema.INNODB_TABLESPACES
WHERE NAME LIKE 'rlms_perf/%'
ORDER BY FILE_SIZE DESC;

-- Task 20: General tablespace rlms_arch & partitioned table test

DROP TABLE IF EXISTS ReservationArchive2025Q1;
DROP TABLESPACE IF EXISTS rlms_arch;

CREATE TABLESPACE rlms_arch
    ADD DATAFILE 'rlms_arch.ibd' ENGINE = InnoDB;

CREATE TABLE ReservationArchive2025Q1 (
    resId INT PRIMARY KEY,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL,
    madeByPid INT NOT NULL
) TABLESPACE rlms_arch;

INSERT INTO ReservationArchive2025Q1
SELECT resId, plannedStart, plannedEnd, status, madeByPid
FROM Reservation
WHERE plannedStart < '2025-04-01';

SELECT NAME, SPACE_TYPE
FROM information_schema.INNODB_TABLESPACES
WHERE NAME = 'rlms_arch';

-- Attempt to place partitioned table ReservationP into general tablespace rlms_arch

ALTER TABLE ReservationP TABLESPACE rlms_arch;