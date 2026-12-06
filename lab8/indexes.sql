USE rlms_perf;

CREATE INDEX ix_status ON Reservation(status);

EXPLAIN
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01' AND plannedStart < '2026-10-01';
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation FORCE INDEX (ix_status)
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01' AND plannedStart < '2026-10-01';

SELECT status, COUNT(*) AS n, ROUND(100*COUNT(*)/1200000,1) AS pct
FROM Reservation GROUP BY status;
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation IGNORE INDEX (ix_status)
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01' AND plannedStart < '2026-10-01';
ANALYZE TABLE Reservation;
EXPLAIN
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01' AND plannedStart < '2026-10-01';
DROP INDEX ix_status ON Reservation;

CREATE INDEX ix_status_start ON Reservation(status, plannedStart);
EXPLAIN
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01' AND plannedStart < '2026-10-01';
EXPLAIN ANALYZE
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01' AND plannedStart < '2026-10-01';
DROP INDEX ix_status_start ON Reservation;

CREATE INDEX ix_start_status ON Reservation(plannedStart, status);
EXPLAIN
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01' AND plannedStart < '2026-10-01';
EXPLAIN ANALYZE
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01' AND plannedStart < '2026-10-01';
DROP INDEX ix_start_status ON Reservation;

CREATE INDEX ix_cover ON Reservation(status, plannedStart, plannedEnd);
EXPLAIN
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01' AND plannedStart < '2026-10-01';
